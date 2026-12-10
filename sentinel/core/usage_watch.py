"""
BISHE Super AI Sentinel — Usage Watch (for the developer)
How staff actually use the features of the December 2026 release, over the last 7 days,
so the developer sees where people struggle and what to simplify, fix or remove next.
Read-only: a handful of small queries (no photos are downloaded), run on demand from the console.
"""

from datetime import datetime, timedelta, timezone
from statistics import median
from typing import Callable

from sentinel.core import app_meta
from sentinel.core.station_time import parse_ts

WINDOW_DAYS = 7


def _iso(dt: datetime) -> str:
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _pct(part: int, whole: int) -> str:
    return f"{(part / whole * 100):.0f}%" if whole else "—"


def _metric(mid, title, value, detail, level="ok", suggestion=""):
    """level: ok (working as intended) / watch (worth a look) / act (staff struggle here)."""
    return {"id": mid, "title": title, "value": value, "detail": detail, "level": level, "suggestion": suggestion}


class UsageWatch:
    def __init__(self, fetch: Callable[[str], list | dict | None], now: Callable[[], datetime] = None):
        self.fetch = fetch
        self.now = now or (lambda: datetime.now(timezone.utc))

    def _rows(self, endpoint):
        data = self.fetch(endpoint)
        return data if isinstance(data, list) else None

    def report(self) -> dict:
        now = self.now()
        since = _iso(now - timedelta(days=WINDOW_DAYS))
        paid = self._rows(
            "wash_bookings?select=id,status,is_paid,is_carpet,payment_method,total_amount,custom_total_price,"
            f"created_at,completed_at,delivery_location&is_paid=eq.true&created_at=gte.{since}&limit=800")
        closings = self._rows(f"daily_closings?select=id,closed_at,notes&closed_at=gte.{since}&limit=40")
        retail = self._rows(
            "retail_sales?select=id,payment_method,paid_to_phone,confirm_status,confirmed_at,recorded_at"
            f"&recorded_at=gte.{since}&limit=400")
        showers = self._rows(
            "shower_records?select=id,payment_method,paid_to_phone,confirm_status,confirmed_at,recorded_at"
            f"&recorded_at=gte.{since}&limit=400")
        petty_all = self._rows(f"petty_cash_expenses?select=id&logged_at=gte.{since}&limit=400")
        petty_photo = self._rows(
            f"petty_cash_expenses?select=id&logged_at=gte.{since}&receipt_screenshot=not.is.null&limit=400")

        metrics, missing = [], []
        if paid is None:
            missing.append("wash_bookings")
            paid = []
        for name, rows in (("daily_closings", closings), ("retail_sales", retail), ("shower_records", showers),
                           ("petty_cash_expenses", petty_all)):
            if rows is None:
                missing.append(name)

        metas = [(b, app_meta.booking_meta(b)) for b in paid if b.get("status") != "cancelled"]

        # 1. Digital payments: account ticked, checked by hand, and how fast.
        digital = []  # (paid_to, status, paid_at, confirmed_at)
        for b, m in metas:
            _, d = app_meta.cash_and_digital(b, m)
            if d > 0:
                digital.append((m.get("paidToPhone"), m.get("confStatus"), m.get("paidAt") or b.get("created_at"), m.get("confAt")))
        for r in (retail or []) + (showers or []):
            if app_meta.is_digital_method(r.get("payment_method")):
                digital.append((r.get("paid_to_phone"), r.get("confirm_status"), r.get("recorded_at"), r.get("confirmed_at")))
        n = len(digital)
        ticked = sum(1 for p, *_ in digital if p and p != "none")
        checked = [(s, pa, ca) for _, s, pa, ca in digital if s in ("confirmed", "notReceived")]
        not_received = sum(1 for s, *_ in checked if s == "notReceived")
        delays = []
        for _, pa, ca in checked:
            a, c = parse_ts(pa), parse_ts(ca)
            if a and c and c >= a:
                delays.append((c - a).total_seconds() / 3600)
        waiting = n - len(checked)
        med = median(delays) if delays else None
        level = "act" if (n and ticked < n) or (med is not None and med > 12) else ("watch" if waiting > 10 else "ok")
        metrics.append(_metric(
            "digital_checks", "Digital payments: account ticked and checked by hand",
            f"{n} payments · {_pct(ticked, n)} with an account · {_pct(len(checked), n)} checked",
            (f"Median time to check: {med:.1f} h. " if med is not None else "")
            + f"{waiting} still waiting · {not_received} marked not received.",
            level,
            "If checks take more than half a day, the account owners may not open their lists: consider a daily "
            "reminder or a badge on their home screen. Payments without an account mean the tick box is being skipped."
            if level != "ok" else ""))

        # 2. Negotiated prices.
        with_std = [(b, m) for b, m in metas if float(m.get("stdPrice") or 0) > 0]
        discounted = [(b, m) for b, m in with_std if app_meta.booking_amount(b) < float(m["stdPrice"]) - 0.5]
        avg_off = (sum(1 - app_meta.booking_amount(b) / float(m["stdPrice"]) for b, m in discounted) / len(discounted)
                   if discounted else 0)
        share = len(discounted) / len(with_std) if with_std else 0
        metrics.append(_metric(
            "negotiated", "Negotiated prices at booking",
            f"{len(discounted)} of {len(with_std)} cars below standard ({_pct(len(discounted), len(with_std))})",
            f"Average discount {avg_off * 100:.0f}%." if discounted else "No discounts given.",
            "watch" if share > 0.3 else "ok",
            "Many discounts: the standard prices may be too high for walk-ins, or a discount limit is needed — ask the owner."
            if share > 0.3 else ""))

        # 3. Order changes during a wash.
        changes = [line for _, m in metas for line in (m.get("orderLog") or [])]
        removals = [str(x) for x in changes if ", -" in str(x) or ": -" in str(x)]
        metrics.append(_metric(
            "order_changes", "Order changes during a wash (Edit booking)",
            f"{len(changes)} change(s) · {len(removals)} with a removed service",
            f"{len(changes) / WINDOW_DAYS:.1f} per day.",
            "watch" if removals and len(removals) >= max(3, len(changes) // 2) else "ok",
            "Removals are frequent: check whether customers change their minds or staff use it to lower prices."
            if removals and len(removals) >= max(3, len(changes) // 2) else ""))

        # 4. Attendance at Start Wash (commission goes to the washers present).
        started = [m for _, m in metas if m.get("washStartedAt")]
        crew_known = [m for m in started if "crewIds" in m]
        empty = sum(1 for m in crew_known if not m.get("crewIds"))
        metrics.append(_metric(
            "attendance", "Washers marked present at Start Wash",
            f"{len(crew_known)} of {len(started)} started cars have a crew list",
            f"{empty} started with nobody present.",
            "act" if empty else "ok",
            "Staff start washes without marking attendance: consider blocking Start Wash until 'Mark all present' "
            "is pressed once per shift." if empty else ""))

        # 5. Closings with a digital mismatch reason.
        cl = closings or []
        mism = sum(1 for c in cl if app_meta.closing_meta(c).get("digitalCheckWarning"))
        metrics.append(_metric(
            "closing_mismatch", "Closings that needed a mismatch reason",
            f"{mism} of {len(cl)} closings", "Each one was saved with a typed reason and flagged to the Admin.",
            "act" if cl and mism / len(cl) > 0.3 else ("watch" if mism else "ok"),
            "Frequent mismatches: the digital check list may be confusing at closing, or payments are confirmed too late."
            if mism else ""))

        # 6. Petty cash vouchers.
        pa, pp = len(petty_all or []), len(petty_photo or [])
        metrics.append(_metric(
            "petty_vouchers", "Petty cash with a voucher photo",
            f"{pp} of {pa} expenses ({_pct(pp, pa)})", "Expenses are saved in their own table since 10 Dec 2026.",
            "watch" if pa and pp < pa else "ok",
            "Vouchers are often skipped: consider making the photo required above a set amount." if pa and pp < pa else ""))

        # 7. Split payments (cash + digital in one payment).
        splits = sum(1 for _, m in metas if float(m.get("splitCash") or 0) > 0 and float(m.get("splitDigital") or 0) > 0)
        metrics.append(_metric(
            "split_payments", "Split payments (part cash, part digital)",
            f"{splits} of {len(metas)} paid cars", "Shown here so the feature can be kept or removed on evidence.",
            "ok"))

        return {
            "generated_at": now.isoformat(),
            "window_days": WINDOW_DAYS,
            "metrics": metrics,
            "missing_sources": missing,
            "not_measured": [
                "How often the locked price stops a desk (the app does not record the refusal yet).",
            ],
        }
