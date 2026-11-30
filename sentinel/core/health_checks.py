"""
BISHE Super AI Sentinel — Data Health Checks
Read-only checks that run every 15 minutes (and on demand) and turn red the moment
the station's data stops adding up. Nothing is ever changed in the database.

Each check returns:
  id, title, status ("ok" | "warn" | "fail" | "error"), summary, items (examples),
  why (why it matters), fix_hint (what to change), code_keywords (for the AI Fix Assistant).

Egress: only small column lists over a 24-hour / 7-day window (~15 KB per run, ~45 MB/month).
"""

from datetime import datetime, timedelta, timezone
from typing import Callable

from sentinel.core.station_time import to_local_str, parse_ts

OPEN_STATUSES = ["pending", "confirmed", "assignedToBay", "washing", "drying", "readyForPickup"]
WASHER_ROLES = {"washer", "leaddetailer", "lead_detailer", "detailer"}
TEST_PLATES = {"1234", "0000", "test", "abc123"}


def _iso(dt: datetime) -> str:
    return dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _plate(value) -> str:
    return str(value or "").replace("\t", " ").replace("\n", " ").strip()


def _money(value) -> str:
    try:
        return f"{float(value):,.0f} ETB"
    except (TypeError, ValueError):
        return "—"


def _result(cid, title, status, summary, items=None, why="", fix_hint="", keywords=None):
    return {
        "id": cid, "title": title, "status": status, "summary": summary, "items": (items or [])[:12],
        "item_count": len(items or []), "why": why, "fix_hint": fix_hint, "code_keywords": keywords or [],
    }


class HealthChecker:
    def __init__(self, fetch: Callable[[str], list | dict | None], now: Callable[[], datetime] = None):
        """fetch(endpoint) -> parsed JSON from Supabase REST, or None on error."""
        self.fetch = fetch
        self.now = now or (lambda: datetime.now(timezone.utc))
        self.last_run_at = None
        self.last_results: list[dict] = []

    # ------------------------------------------------------------------ runner
    def run_all(self) -> list[dict]:
        now = self.now()
        since_24h = _iso(now - timedelta(hours=24))
        since_3d = _iso(now - timedelta(days=3))
        since_7d = _iso(now - timedelta(days=7))

        data = {
            "bays": self.fetch("station_bays?select=bay_number,bay_type,is_occupied,current_booking_id,active_license_plate&order=bay_number"),
            "open": self.fetch(
                "wash_bookings?select=id,license_plate,owner_name,status,is_carpet,created_at"
                f"&status=in.({','.join(OPEN_STATUSES)})&order=created_at.asc&limit=100"),
            "recent": self.fetch(
                "wash_bookings?select=id,license_plate,owner_name,status,is_paid,total_amount,custom_total_price,"
                f"created_at,completed_at&created_at=gte.{since_24h}&order=created_at.desc&limit=300"),
            "sms": self.fetch(
                "bank_incoming_transactions?select=id,provider,ref_no,amount,payer_name,received_at,match_status"
                f"&match_status=eq.unmatched&received_at=gte.{since_3d}&order=received_at.desc&limit=50"),
            "closings": self.fetch(
                "daily_closings?select=id,closed_at,shift_type,cashier_name,cash_revenue,petty_cash_expenses,"
                f"cash_deposited,cash_remaining&closed_at=gte.{since_7d}&order=closed_at.asc&limit=30"),
            "staff": self.fetch("staff_members?select=name,role,commission_rate,is_active&is_active=eq.true"),
            "phone": self.fetch("app_config_sentinel?select=battery_level,last_heartbeat,sentinel_status&limit=1"),
        }

        checks = [
            self.check_stuck_bays, self.check_cars_stuck, self.check_duplicate_open_plates,
            self.check_closing_arithmetic, self.check_closing_shift_labels, self.check_washer_shares,
            self.check_unmatched_bank_sms, self.check_paid_without_amount, self.check_test_data,
            self.check_plate_hygiene, self.check_sentinel_phone,
        ]
        results = []
        for check in checks:
            try:
                results.append(check(data, now))
            except Exception as e:  # one broken check must never stop the others
                results.append(_result(check.__name__.replace("check_", ""), check.__name__, "error",
                                       f"Check could not run: {e}"))
        self.last_results = results
        self.last_run_at = now
        return results

    @staticmethod
    def _missing(data, *keys):
        return [k for k in keys if data.get(k) is None]

    # ------------------------------------------------------------------ checks
    def check_stuck_bays(self, data, now):
        cid, title = "stuck_bays", "Bays marked busy without an active car"
        if self._missing(data, "bays"):
            return _result(cid, title, "error", "Could not read station_bays.")
        occupied = [b for b in data["bays"] if b.get("is_occupied")]
        ids = [b["current_booking_id"] for b in occupied if b.get("current_booking_id")]
        statuses = {}
        if ids:
            rows = self.fetch(f"wash_bookings?select=id,status,license_plate&id=in.({','.join(ids)})") or []
            statuses = {r["id"]: r for r in rows}
        stuck = []
        for b in occupied:
            bk = statuses.get(b.get("current_booking_id"))
            if not bk or bk.get("status") not in OPEN_STATUSES:
                state = bk.get("status") if bk else "no booking"
                stuck.append(f"Bay {b.get('bay_number')} busy with {_plate(b.get('active_license_plate')) or '—'} (booking is {state})")
        return _result(
            cid, title, "fail" if stuck else "ok",
            f"{len(stuck)} bay(s) blocked by finished bookings" if stuck else "All busy bays have an active car.",
            stuck,
            why="A blocked bay can't be assigned, so cars wait or get put in the wrong bay on every device.",
            fix_hint="Free the bay in the same server-side step that completes, cancels or postpones a booking (finish_booking function); add an admin 'Release stuck bay' action.",
            keywords=["station_bays", "is_occupied", "updateWashStatus", "assignBayAndWasher"])

    def check_cars_stuck(self, data, now):
        cid, title = "cars_stuck", "Cars stuck in one step for too long"
        if self._missing(data, "open"):
            return _result(cid, title, "error", "Could not read open bookings.")
        stuck = []
        for b in data["open"]:
            created = parse_ts(b.get("created_at"))
            if not created:
                continue
            limit_h = 72 if b.get("is_carpet") else 3
            age_h = (now - created).total_seconds() / 3600
            if age_h > limit_h:
                stuck.append(f"{_plate(b.get('license_plate'))} — {b.get('status')} for {age_h:.0f} h (since {to_local_str(b.get('created_at'), '%d %b %H:%M')})")
        return _result(
            cid, title, "warn" if stuck else "ok",
            f"{len(stuck)} open booking(s) older than 3 h (carpets 72 h)" if stuck else "No car is stuck.",
            stuck,
            why="Forgotten bookings inflate the queue, hold bays and hide unpaid washes.",
            fix_hint="Show an 'overdue' badge in the queue and require Postpone (with reason) or Complete for bookings older than the limit.",
            keywords=["postponeBooking", "getBookings", "WashStatus"])

    def check_duplicate_open_plates(self, data, now):
        cid, title = "duplicate_plates", "Same plate open twice"
        if self._missing(data, "open"):
            return _result(cid, title, "error", "Could not read open bookings.")
        seen = {}
        for b in data["open"]:
            key = _plate(b.get("license_plate")).upper().replace(" ", "").replace("-", "")
            if key and not b.get("is_carpet"):
                seen.setdefault(key, []).append(b)
        dups = [f"{_plate(v[0].get('license_plate'))} open {len(v)} times ({', '.join(x.get('status') for x in v)})"
                for v in seen.values() if len(v) > 1]
        return _result(
            cid, title, "warn" if dups else "ok",
            f"{len(dups)} plate(s) registered twice" if dups else "No duplicate open plates.",
            dups,
            why="Double registration can mean double charging, or a payment recorded on the wrong booking.",
            fix_hint="On walk-in/phone registration, warn when the plate already has an open booking and offer to open it instead.",
            keywords=["createBooking", "walk_in_registration", "license_plate"])

    def check_closing_arithmetic(self, data, now):
        cid, title = "closing_math", "Shift closing: drawer = cash − petty cash − deposits"
        if self._missing(data, "closings"):
            return _result(cid, title, "error", "Could not read daily_closings.")
        closings = data["closings"]
        by_id = {c.get("id"): c for c in closings}
        bad = []
        for c in closings:
            cash = float(c.get("cash_revenue") or 0)
            petty = float(c.get("petty_cash_expenses") or 0)
            dep = float(c.get("cash_deposited") or 0)
            carried = 0.0
            cid_str = str(c.get("id") or "")
            if cid_str.endswith("-night"):
                day = by_id.get(cid_str[:-len("-night")] + "-day")
                if day and not float(day.get("cash_deposited") or 0):
                    carried = float(day.get("cash_remaining") or 0)
            expected = round(cash + carried - petty - dep, 2)
            shown = round(float(c.get("cash_remaining") or 0), 2)
            if abs(expected - shown) > 1:
                carried_txt = f" + {_money(carried)} received" if carried else ""
                bad.append(f"{cid_str} ({c.get('cashier_name')}): {_money(cash)}{carried_txt} − {_money(petty)} petty − {_money(dep)} deposit "
                           f"= {_money(expected)}, but saved {_money(shown)} (difference {_money(shown - expected)})")
        return _result(
            cid, title, "fail" if bad else "ok",
            f"{len(bad)} closing(s) in the last 7 days don't add up" if bad else "All closings in the last 7 days add up.",
            bad,
            why="The manager takes custody of and deposits the saved figure; a wrong figure means real cash goes missing unnoticed.",
            fix_hint="Calculate drawer remaining in one shared function (cash + custody received − petty cash − deposits − handed over) and use it for closing, custody and deposit screens.",
            keywords=["cash_remaining", "pettyCash", "daily_closing_dialog", "saveDailyFinancialClosing"])

    def check_closing_shift_labels(self, data, now):
        cid, title = "closing_labels", "Night closings saved as night shift"
        if self._missing(data, "closings"):
            return _result(cid, title, "error", "Could not read daily_closings.")
        wrong = [f"{c.get('id')} saved with shift_type = {c.get('shift_type')}"
                 for c in data["closings"]
                 if str(c.get("id") or "").endswith("-night") and c.get("shift_type") != "night_shift"]
        return _result(
            cid, title, "warn" if wrong else "ok",
            f"{len(wrong)} night closing(s) labelled as day shift" if wrong else "Shift labels are consistent.",
            wrong,
            why="Reports split by shift (and the accountant's audit) count night money as day money.",
            fix_hint="Save shift_type = 'night_shift' when the Operational Manager closes; fix the label in reports.",
            keywords=["shift_type", "night_shift", "saveDailyFinancialClosing"])

    def check_washer_shares(self, data, now):
        cid, title = "washer_shares", "Washer pool shares add up to 100%"
        if self._missing(data, "staff"):
            return _result(cid, title, "error", "Could not read staff_members.")
        washers = [s for s in data["staff"] if str(s.get("role") or "").lower().replace(" ", "") in WASHER_ROLES]
        total = sum(float(s.get("commission_rate") or 0) for s in washers)
        items = [f"{s.get('name')} ({s.get('role')}): {float(s.get('commission_rate') or 0) * 100:.0f}%" for s in washers]
        non_washers = [s for s in data["staff"] if s not in washers and float(s.get("commission_rate") or 0) > 0]
        items += [f"Not a washer but has a share: {s.get('name')} ({s.get('role')}) {float(s.get('commission_rate') or 0) * 100:.0f}%"
                  for s in non_washers]
        ok = abs(total - 1.0) <= 0.01
        return _result(
            cid, title, "ok" if ok else "fail",
            f"Active washers' shares total {total * 100:.0f}% (should be 100%)",
            items if not ok else [],
            why="If shares total more than 100% the station pays out more than the pool; less than 100% under-pays washers.",
            fix_hint="Warn the admin when on-duty shares ≠ 100% and split the pool proportionally until fixed; exclude non-washer roles from the pool.",
            keywords=["commission_rate", "shared_washer_commission_hub", "commissionPool"])

    def check_unmatched_bank_sms(self, data, now):
        cid, title = "unmatched_sms", "Bank SMS payments not linked to a booking"
        if self._missing(data, "sms"):
            return _result(cid, title, "error", "Could not read bank_incoming_transactions.")
        old = [s for s in data["sms"] if (parse_ts(s.get("received_at")) or now) < now - timedelta(minutes=30)]
        total = sum(float(s.get("amount") or 0) for s in old)
        items = [f"{str(s.get('provider') or '').upper()} {_money(s.get('amount'))} from {s.get('payer_name') or 'unknown'} "
                 f"at {to_local_str(s.get('received_at'), '%d %b %H:%M')} (ref {s.get('ref_no')})" for s in old]
        return _result(
            cid, title, "warn" if old else "ok",
            f"{len(old)} payment(s) worth {_money(total)} unmatched for over 30 min" if old else "All recent bank SMS are matched.",
            items,
            why="Money arrived in the bank but no booking claims it — either a payment wasn't recorded, or it isn't station income.",
            fix_hint="Show unmatched SMS on the cashier Money tab with a 'Link to booking' action; alert after 30 minutes.",
            keywords=["bank_incoming_transactions", "match_status", "sentinel_cross_ref_card"])

    def check_paid_without_amount(self, data, now):
        cid, title = "paid_zero", "Paid bookings with no amount"
        if self._missing(data, "recent"):
            return _result(cid, title, "error", "Could not read recent bookings.")
        bad = [f"{_plate(b.get('license_plate'))} paid at {to_local_str(b.get('completed_at') or b.get('created_at'), '%d %b %H:%M')}"
               for b in data["recent"]
               if b.get("is_paid") and float(b.get("custom_total_price") or b.get("total_amount") or 0) <= 0]
        return _result(
            cid, title, "fail" if bad else "ok",
            f"{len(bad)} paid booking(s) with 0 ETB in the last 24 h" if bad else "Every paid booking has an amount.",
            bad,
            why="A paid wash with 0 ETB is missing revenue — or a free wash nobody approved.",
            fix_hint="Block 'Collect payment' when the amount is 0 unless an admin approves a free wash with a reason.",
            keywords=["processPayment", "payment_process_dialog", "total_amount"])

    def check_test_data(self, data, now):
        cid, title = "test_data", "Test records in the live database"
        if self._missing(data, "recent", "open"):
            return _result(cid, title, "error", "Could not read bookings.")
        rows = {b["id"]: b for b in (data["recent"] or []) + (data["open"] or [])}.values()
        bad = [f"{_plate(b.get('license_plate'))} — \"{b.get('owner_name')}\" ({b.get('status')})" for b in rows
               if _plate(b.get("license_plate")).lower() in TEST_PLATES or "test" in str(b.get("owner_name") or "").lower()]
        return _result(
            cid, title, "warn" if bad else "ok",
            f"{len(bad)} test-looking record(s)" if bad else "No test records found.",
            bad,
            why="Test cars inflate revenue, block bays and confuse staff; your own rules forbid test data in production.",
            fix_hint="Develop against the TEST Supabase project only; cancel the test booking and release its bay.",
            keywords=["supabaseUrl", "AppConstants"])

    def check_plate_hygiene(self, data, now):
        cid, title = "plate_format", "License plates saved cleanly"
        if self._missing(data, "recent"):
            return _result(cid, title, "error", "Could not read recent bookings.")
        bad = []
        for b in data["recent"]:
            raw = str(b.get("license_plate") or "")
            if raw and (raw != raw.strip() or "\t" in raw or "\n" in raw or "  " in raw):
                bad.append(f"{raw!r}")
        return _result(
            cid, title, "warn" if bad else "ok",
            f"{len(bad)} plate(s) with hidden spaces/tabs" if bad else "All plates are clean.",
            bad,
            why="Hidden characters break plate search, tracking and duplicate detection.",
            fix_hint="Trim and remove tabs/newlines/double spaces from plates before saving; upper-case them.",
            keywords=["license_plate", "walk_in_registration_screen", "createBooking"])

    def check_sentinel_phone(self, data, now):
        cid, title = "sms_phone", "Bank SMS phone (Sentinel APK) online"
        rows = data.get("phone")
        if not rows:
            return _result(cid, title, "error", "Could not read app_config_sentinel.")
        p = rows[0]
        beat = parse_ts(p.get("last_heartbeat"))
        minutes = (now - beat).total_seconds() / 60 if beat else 9999
        battery = int(p.get("battery_level") or 0)
        status = "ok"
        if minutes > 30 or battery < 15:
            status = "fail"
        elif minutes > 10 or battery < 30:
            status = "warn"
        return _result(
            cid, title, status,
            f"Battery {battery}% · last signal {to_local_str(p.get('last_heartbeat'), '%d %b %H:%M')} ({minutes:.0f} min ago)",
            [] if status == "ok" else [f"Battery {battery}%", f"Last heartbeat {minutes:.0f} min ago"],
            why="If the phone dies, Telebirr/CBE payments stop being verified automatically.",
            fix_hint="Keep the phone on a charger; show this card on the admin Station Health panel.",
            keywords=["app_config_sentinel", "update_sentinel_heartbeat"])
