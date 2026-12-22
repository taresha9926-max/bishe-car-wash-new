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
from sentinel.core import app_meta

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
            # Wash bays follow the app's rule: busy only while a car in it is assigned or washing.
            "inbay": self.fetch(
                "wash_bookings?select=id,license_plate,status,assigned_bay_id,is_carpet,created_at,delivery_location"
                "&status=in.(assignedToBay,washing)&order=created_at.asc&limit=20"),
            "paid": self.fetch(
                "wash_bookings?select=id,license_plate,status,is_paid,is_carpet,payment_method,total_amount,"
                f"custom_total_price,created_at,completed_at,delivery_location&is_paid=eq.true&created_at=gte.{since_3d}"
                "&order=created_at.desc&limit=300"),
            "retail": self.fetch(
                "retail_sales?select=id,item_name,quantity,total_amount,payment_method,recorded_at,recorded_by,"
                f"recorded_by_role,paid_to_phone,confirm_status&recorded_at=gte.{since_3d}&order=recorded_at.desc&limit=200"),
            "showers": self.fetch(
                "shower_records?select=id,user_count,total_amount,payment_method,recorded_at,recorded_by,"
                f"recorded_by_role,paid_to_phone,confirm_status&recorded_at=gte.{since_3d}&order=recorded_at.desc&limit=200"),
            "petty": self.fetch(
                "petty_cash_expenses?select=id,amount,category,reason,logged_by,logged_by_role,logged_at,receipt_screenshot"
                f"&logged_at=gte.{since_7d}&order=logged_at.desc&limit=100"),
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
                f"cash_deposited,cash_remaining,gross_revenue,digital_revenue,notes&closed_at=gte.{since_7d}&order=closed_at.asc&limit=30"),
            "staff": self.fetch("staff_members?select=name,role,commission_rate,is_active&is_active=eq.true"),
            # Store and shop (Dec 2026): desk stock cards, shop stock, purchases, write-offs,
            # the Storekeeper's daily closing, cash kept at a desk, store items.
            "desk_cards": self.fetch(
                "retail_desk_cards?select=id,desk,item_name,qty_taken,qty_sold,qty_returned,status,issued_at,"
                f"signed_at,confirmed_at,shortage,unit_cost,qty_kept,carried_from&or=(status.neq.confirmed,confirmed_at.gte.{since_3d})"
                "&order=issued_at.desc&limit=200"),
            "shop": self.fetch("retail_items?select=id,name,current_stock,min_threshold,is_active&limit=200"),
            "purchases": self.fetch(
                "stock_purchases?select=id,created_at,created_by,supplier,status,lines,received_at,received_by"
                f"&or=(status.eq.pending,created_at.gte.{since_7d})&order=created_at.desc&limit=100"),
            "writeoffs": self.fetch(
                "stock_write_offs?select=id,item_name,qty,unit,unit_cost,take_out_of_use,reason,requested_at,"
                f"requested_by,status&or=(status.eq.pending,requested_at.gte.{since_7d})&order=requested_at.desc&limit=100"),
            "sk_closings": self.fetch(
                f"storekeeper_closings?select=id,day,closed_at,closed_by,issues,has_sheet,summary&closed_at=gte.{since_3d}"
                "&order=closed_at.desc&limit=10"),
            "held": self.fetch(
                "held_cash?select=id,held_by,held_by_role,amount,held_since,status&status=eq.open&order=held_since.asc&limit=50"),
            # Store items: their own table since 20261230; the old settings row is the fallback.
            "store_table": self.fetch(
                "consumables?select=name,unit,current_stock,min_threshold,is_decommissioned&order=name.asc&limit=1000"),
            "store_items": self.fetch("staff_credentials?select=full_name&username=eq.app_config_consumables&limit=1"),
            "phone": self.fetch("app_config_sentinel?select=battery_level,last_heartbeat,sentinel_status&limit=1"),
        }

        checks = [
            self.check_stuck_bays, self.check_cars_stuck, self.check_duplicate_open_plates,
            self.check_closing_arithmetic, self.check_closing_shift_labels, self.check_washer_shares,
            self.check_unmatched_bank_sms, self.check_paid_without_amount, self.check_test_data,
            self.check_plate_hygiene, self.check_sentinel_phone,
            # Dec 2026 release: manual payment checks, desk-own money, locked price, order changes,
            # attendance at booking, petty cash in its own table.
            self.check_digital_payments, self.check_closing_digital_warnings, self.check_negotiated_discounts,
            self.check_order_changes, self.check_wash_without_crew, self.check_petty_cash,
            # Store accountability (Dec 2026).
            self.check_desk_cards, self.check_shop_stock, self.check_store_stock, self.check_purchases,
            self.check_write_offs, self.check_storekeeper_closing, self.check_held_cash,
            # Every closing against the day's own records (the phone computes the closing).
            self.check_closing_vs_records,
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
        cid, title = "stuck_bays", "Wash bays: one car at a time"
        if self._missing(data, "inbay"):
            return _result(cid, title, "error", "Could not read cars in the bays.")
        by_bay, problems = {}, []
        for b in data["inbay"]:
            if b.get("is_carpet") or not app_meta.wash_bay_busy(b.get("status")):
                continue
            n = app_meta.bay_number(b)
            if n in (1, 2):
                by_bay.setdefault(n, []).append(b)
        for n, cars in sorted(by_bay.items()):
            if len(cars) > 1:
                problems.append(f"Bay {n} holds {len(cars)} cars: " + ", ".join(_plate(c.get("license_plate")) for c in cars))
            for c in cars:
                started = parse_ts(app_meta.booking_meta(c).get("washStartedAt")) or parse_ts(c.get("created_at"))
                if started and (now - started).total_seconds() > 3 * 3600:
                    problems.append(f"Bay {n}: {_plate(c.get('license_plate'))} {c.get('status')} for "
                                    f"{(now - started).total_seconds() / 3600:.0f} h — move it to Drying or finish it")
        shown = " · ".join(f"Bay {n}: " + (", ".join(_plate(c.get("license_plate")) for c in by_bay[n]) if n in by_bay else "free")
                           for n in (1, 2))
        return _result(
            cid, title, "fail" if problems else "ok",
            f"{len(problems)} bay problem(s) · {shown}" if problems else shown,
            problems,
            why="The app frees a bay when its car moves to Drying. Two cars in one bay, or a car 'washing' for hours, means a step was skipped and the customer waiting time is wrong.",
            fix_hint="Check the queue: move finished cars to Drying/Ready, or fix the bay of the second car (Edit booking).",
            keywords=["occupiesWashBay", "assignBayAndWasher", "updateWashStatus", "get bays"])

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
            meta = app_meta.closing_meta(c)
            if meta.get("countedCash") is not None:
                # Closings with a cash count (Dec 2026): the app saves what the desk counted
                # (drawer + float + cash brought back) and what it handed over = counted − float
                # kept (tips paid out, held cash and the 1,000 ETB float are inside the count).
                counted = float(meta.get("countedCash") or 0)
                kept = float(meta.get("floatKept") or 0)
                deposit_method = str(meta.get("handoverMethod") or "") == "bank_deposit"
                expected = 0.0 if deposit_method and counted - kept > 0 else round(counted - kept, 2)
                shown = round(float(c.get("cash_remaining") or 0), 2)
                if abs(expected - shown) > 1:
                    bad.append(f"{c.get('id')} ({c.get('cashier_name')}): counted {_money(counted)} − float {_money(kept)} "
                               f"= {_money(expected)} to hand over, but saved {_money(shown)} (difference {_money(shown - expected)})")
                continue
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
        wrong = []
        for c in data["closings"]:
            if not str(c.get("id") or "").endswith("-night"):
                continue
            meta_shift = str(app_meta.closing_meta(c).get("shiftType") or "")
            shift = meta_shift or str(c.get("shift_type") or "")
            if shift not in ("night", "night_shift"):
                wrong.append(f"{c.get('id')} saved as {shift or 'no shift'}")
        return _result(
            cid, title, "warn" if wrong else "ok",
            f"{len(wrong)} night closing(s) labelled as day shift" if wrong else "Shift labels are consistent.",
            wrong,
            why="The Manager's closing must be recognised as his (night) closing, or his money is checked against the Cashier's.",
            fix_hint="Save shiftType = 'night' in the closing details when the Operational Manager closes.",
            keywords=["shiftType", "saveDailyFinancialClosing", "encodeClosingNotesWithMeta"])

    def check_washer_shares(self, data, now):
        cid, title = "washer_shares", "Washer rates are set (new pay rules)"
        if self._missing(data, "staff"):
            return _result(cid, title, "error", "Could not read staff_members.")
        washers = [s for s in data["staff"] if str(s.get("role") or "").lower().replace(" ", "") in WASHER_ROLES]
        items = []
        for w in washers:
            rate = float(w.get("commission_rate") or 0)
            if rate <= 0:
                items.append(f"No rate: {w.get('name')} ({w.get('role')}) — earns nothing on payroll")
            elif rate > 0.5:
                items.append(f"Rate looks too high: {w.get('name')} {rate * 100:.0f}%")
        non_washers = [s for s in data["staff"] if s not in washers and float(s.get("commission_rate") or 0) > 0]
        items += [f"Not a washer but has a rate: {s.get('name')} ({s.get('role')}) {float(s.get('commission_rate') or 0) * 100:.0f}%"
                  for s in non_washers]
        rates = sorted({f"{float(w.get('commission_rate') or 0) * 100:.0f}%" for w in washers})
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(washers)} active washer(s), rates {', '.join(rates) or '—'}",
            items,
            why=("Since 15 Dec 2026 each car's price is shared by its washers and the monthly commission is "
                 "(shares − their part of 25% of the month's expenses) × the washer's own rate (20% / 25%). "
                 "A washer without a rate is paid nothing."),
            fix_hint="Set every washer's own rate in Team & payroll; give non-washers no rate.",
            keywords=["commission_rate", "washerPayrollCommission", "shareByWasherV2"])

    def check_unmatched_bank_sms(self, data, now):
        cid, title = "unmatched_sms", "Bank SMS payments not linked to a booking"
        if self._missing(data, "sms"):
            return _result(cid, title, "error", "Could not read bank_incoming_transactions.")
        old = [s for s in data["sms"] if (parse_ts(s.get("received_at")) or now) < now - timedelta(minutes=30)]
        total = sum(float(s.get("amount") or 0) for s in old)
        items = [f"{str(s.get('provider') or '').upper()} {_money(s.get('amount'))} from {s.get('payer_name') or 'unknown'} "
                 f"at {to_local_str(s.get('received_at'), '%d %b %H:%M')} (ref {s.get('ref_no')})" for s in old]
        if app_meta.PAYGUARD_ON_HOLD:
            return _result(
                cid, title, "ok",
                f"PayGuard on hold — staff confirm payments by hand. {len(old)} bank SMS ({_money(total)}) not linked (information only)."
                if old else "PayGuard on hold — staff confirm payments by hand.",
                items,
                why="While PayGuard is on hold, an unlinked SMS is only a hint for the account owner's manual check.",
                fix_hint="Nothing to fix while PayGuard is on hold.",
                keywords=["bank_incoming_transactions", "payGuardOnHold"])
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
        if app_meta.PAYGUARD_ON_HOLD:
            return _result(
                cid, title, "ok",
                f"PayGuard on hold · battery {battery}% · last signal {to_local_str(p.get('last_heartbeat'), '%d %b %H:%M')} ({minutes:.0f} min ago)",
                why="Payments are confirmed by hand while PayGuard is on hold; the phone is kept ready for later.",
                fix_hint="Nothing to fix while PayGuard is on hold.",
                keywords=["app_config_sentinel", "payGuardOnHold"])
        return _result(
            cid, title, status,
            f"Battery {battery}% · last signal {to_local_str(p.get('last_heartbeat'), '%d %b %H:%M')} ({minutes:.0f} min ago)",
            [] if status == "ok" else [f"Battery {battery}%", f"Last heartbeat {minutes:.0f} min ago"],
            why="If the phone dies, Telebirr/CBE payments stop being verified automatically.",
            fix_hint="Keep the phone on a charger; show this card on the admin Station Health panel.",
            keywords=["app_config_sentinel", "update_sentinel_heartbeat"])

    # ------------------------------------------------------------ Dec 2026 checks
    def _digital_rows(self, data):
        """Every digital payment of the last 3 days: (kind, label, amount, method, paid_to, status, at, by)."""
        rows = []
        for b in data["paid"] or []:
            if b.get("status") == "cancelled":
                continue
            meta = app_meta.booking_meta(b)
            _, digital = app_meta.cash_and_digital(b, meta)
            if digital <= 0:
                continue
            at = meta.get("paidAt") or b.get("completed_at") or b.get("created_at")
            rows.append(("car" if not b.get("is_carpet") else "carpet", _plate(b.get("license_plate")), digital,
                         meta.get("splitMethod") or b.get("payment_method"), meta.get("paidToPhone"),
                         meta.get("confStatus"), at, meta.get("collectedByName") or app_meta.booking_desk(b, meta)))
        for r in data.get("retail") or []:
            if app_meta.is_digital_method(r.get("payment_method")):
                rows.append(("retail", r.get("item_name"), float(r.get("total_amount") or 0), r.get("payment_method"),
                             r.get("paid_to_phone"), r.get("confirm_status"), r.get("recorded_at"), r.get("recorded_by")))
        for r in data.get("showers") or []:
            if app_meta.is_digital_method(r.get("payment_method")):
                rows.append(("shower", f"Shower ×{r.get('user_count')}", float(r.get("total_amount") or 0), r.get("payment_method"),
                             r.get("paid_to_phone"), r.get("confirm_status"), r.get("recorded_at"), r.get("recorded_by")))
        return rows

    def check_digital_payments(self, data, now):
        cid, title = "digital_checks", "Digital payments checked by the account owner"
        if self._missing(data, "paid"):
            return _result(cid, title, "error", "Could not read paid bookings.")
        not_received, no_account, waiting = [], [], []
        for kind, label, amount, method, paid_to, status, at, by in self._digital_rows(data):
            when = to_local_str(at, "%d %b %H:%M")
            line = f"{label} ({kind}) {_money(amount)} {str(method or '').upper()} → {paid_to or 'no account'} · {when} · {by}"
            if status == "notReceived":
                not_received.append("NOT RECEIVED: " + line)
            elif not paid_to or paid_to == "none":
                no_account.append("No account ticked: " + line)
            elif status in (None, "", "pending"):
                ts = parse_ts(at)
                if ts and (now - ts).total_seconds() > 3 * 3600:
                    waiting.append(f"Waiting {(now - ts).total_seconds() / 3600:.0f} h: " + line)
        items = not_received + no_account + waiting
        status = "fail" if not_received else ("warn" if items else "ok")
        sources = "" if data.get("retail") is not None and data.get("showers") is not None else \
            " (retail/shower tables not readable yet — run the 20261210 migration)"
        summary = (f"{len(not_received)} not received · {len(no_account)} without account · {len(waiting)} waiting > 3 h"
                   if items else "Every digital payment of the last 3 days has an account and is checked or recent.") + sources
        return _result(
            cid, title, status, summary, items,
            why="PayGuard is on hold: the only protection against fake transfers is the account owner's manual check. "
                "'Not received' is the scam signal.",
            fix_hint="Make sure the Manager and the Owner check their lists daily; a payment without an account cannot be checked by anyone.",
            keywords=["setDigitalPaymentStatus", "digitalPaymentEntries", "paidToPhone", "confirmStatus"])

    def check_closing_digital_warnings(self, data, now):
        cid, title = "closing_digital", "Closings saved with a digital mismatch"
        if self._missing(data, "closings"):
            return _result(cid, title, "error", "Could not read daily_closings.")
        items = []
        for c in data["closings"]:
            warn = app_meta.closing_meta(c).get("digitalCheckWarning")
            if warn:
                items.append(f"{to_local_str(c.get('closed_at'), '%d %b %H:%M')} {c.get('cashier_name')}: {warn}")
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(items)} closing(s) in 7 days closed with a digital mismatch" if items else "No closing had a digital mismatch.",
            items,
            why="The desk's digital total did not match the payments checked by the account owners; the stated reason must be followed up.",
            fix_hint="Compare the closing's digital list with the Manager's and Owner's confirmations; settle with the desk.",
            keywords=["digitalCheckWarning", "digitalCheckForDesk", "confirmDailyClosing"])

    def check_negotiated_discounts(self, data, now):
        cid, title = "discounts", "Negotiated prices far below the standard price"
        if self._missing(data, "paid"):
            return _result(cid, title, "error", "Could not read paid bookings.")
        by_person, items = {}, []
        for b in data["paid"]:
            meta = app_meta.booking_meta(b)
            std = float(meta.get("stdPrice") or 0)
            price = app_meta.booking_amount(b)
            if std <= 0 or price >= std:
                continue
            who = meta.get("priceBy") or "unknown"
            by_person.setdefault(who, []).append(std - price)
            if price < std * 0.8:
                items.append(f"{_plate(b.get('license_plate'))}: {_money(price)} instead of {_money(std)} "
                             f"(−{(1 - price / std) * 100:.0f}%) by {who}")
        totals = [f"{who}: {len(v)} discount(s), {_money(sum(v))} below standard" for who, v in by_person.items()]
        busy = [who for who, v in by_person.items() if len(v) >= 5]
        status = "warn" if items or busy else "ok"
        return _result(
            cid, title, status,
            ("; ".join(totals)) if totals else "No negotiated discounts in the last 3 days.",
            items + [f"{who} gave 5+ discounts in 3 days" for who in busy],
            why="Since the price is locked after Start Wash, a discount can only be given at booking — a pattern of big discounts by one person is worth a look.",
            fix_hint="Ask the owner whether a maximum discount (e.g. 20%) or an Admin approval should be required.",
            keywords=["standardPrice", "priceSetBy", "hasNegotiatedPrice"])

    def check_order_changes(self, data, now):
        cid, title = "order_changes", "Services removed during a wash"
        if self._missing(data, "paid"):
            return _result(cid, title, "error", "Could not read paid bookings.")
        items = []
        for b in data["paid"]:
            for line in app_meta.booking_meta(b).get("orderLog") or []:
                text = str(line)
                if "change -" in text or ", -" in text or ": -" in text:
                    items.append(f"{_plate(b.get('license_plate'))}: {text}")
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(items)} order change(s) removed services or lowered the price during a wash" if items else "No services removed during a wash in the last 3 days.",
            items,
            why="With the price locked after Start Wash, removing services during the wash is the only way to lower it — fine when the customer asked, worth checking when frequent.",
            fix_hint="Review with the desk; consider requiring a reason or Admin approval for removals near the end of a wash.",
            keywords=["changeOrderDuringWash", "orderChanges", "quoteOrderChange"])

    def check_wash_without_crew(self, data, now):
        cid, title = "crew_missing", "Cars started with no washer present"
        if self._missing(data, "paid"):
            return _result(cid, title, "error", "Could not read paid bookings.")
        items = []
        for b in data["paid"]:
            meta = app_meta.booking_meta(b)
            if meta.get("washStartedAt") and "crewIds" in meta and not meta.get("crewIds"):
                items.append(f"{_plate(b.get('license_plate'))} started {to_local_str(meta.get('washStartedAt'), '%d %b %H:%M')} with nobody present")
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(items)} paid car(s) whose commission belongs to no washer" if items else "Every started car had washers present.",
            items,
            why="Each car's commission goes to the washers present at Start Wash; with nobody marked present the commission is lost or wrong.",
            fix_hint="Remind the desk to 'Mark all present' at the start of the shift; consider blocking Start Wash when nobody is present.",
            keywords=["crewIds", "setWasherAttendance", "presentWashersToday", "startWash"])

    def check_petty_cash(self, data, now):
        cid, title = "petty_cash", "Petty cash: large or without a voucher photo"
        rows = data.get("petty")
        if rows is None:
            return _result(cid, title, "error",
                           "Could not read petty_cash_expenses (run the 20261210 migration on this project).")
        items, total = [], 0.0
        for e in rows:
            amount = float(e.get("amount") or 0)
            total += amount
            who = f"{e.get('logged_by')} ({app_meta.desk_of(e.get('logged_by_role'))})"
            when = to_local_str(e.get("logged_at"), "%d %b %H:%M")
            if not e.get("receipt_screenshot"):
                items.append(f"No voucher: {_money(amount)} {e.get('category')} — {e.get('reason') or '—'} · {who} · {when}")
            elif amount >= 1000:
                items.append(f"Large: {_money(amount)} {e.get('category')} — {e.get('reason') or '—'} · {who} · {when}")
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(rows)} expense(s), {_money(total)} in 7 days · {len(items)} to look at" if rows else "No petty cash in the last 7 days.",
            items,
            why="Petty cash leaves the drawer with no customer behind it; a voucher photo is the only proof.",
            fix_hint="Ask for a voucher photo on every expense; consider requiring one above a set amount.",
            keywords=["recordPettyCashExpense", "PettyCashDialog", "petty_cash_expenses"])

    # ------------------------------------------------------------ store (Dec 2026)
    def check_desk_cards(self, data, now):
        cid, title = "desk_cards", "Retail desk cards: signed, confirmed, no shortages"
        rows = data.get("desk_cards")
        if rows is None:
            return _result(cid, title, "error", "Could not read retail_desk_cards (run the 20261221 migration on this project).")
        today = now.astimezone(app_meta.STATION_TZ).date()
        items, fail = [], False
        for r in rows:
            issued = parse_ts(r.get("issued_at"))
            desk = "Manager" if r.get("desk") == "manager" else "Cashier"
            what = f"{desk} · {r.get('item_name')} x{r.get('qty_taken')}"
            if r.get("status") == "issued" and issued and now - issued > timedelta(hours=4):
                items.append(f"Not signed for {int((now - issued).total_seconds() // 3600)} h: {what}")
            elif r.get("status") == "signed" and issued:
                days = (today - issued.astimezone(app_meta.STATION_TZ).date()).days
                # The Cashier confirms the same evening; the Manager (night) the next morning.
                # Items a desk kept overnight (carried_from) are confirmed at the next closing.
                allowed = (1 if r.get("desk") == "manager" else 0) + (1 if r.get("carried_from") else 0)
                if days > allowed:
                    fail = True
                    items.append(f"Not confirmed at closing ({days} day(s) open): {what}, sold {r.get('qty_sold')}")
            if int(r.get("shortage") or 0) > 0:
                fail = True
                cost = int(r.get("shortage") or 0) * float(r.get("unit_cost") or 0)
                items.append(f"Shortage {r.get('shortage')} ({_money(cost)}): {what} · {to_local_str(r.get('confirmed_at'), '%d %b')}")
        status = "fail" if fail else ("warn" if items else "ok")
        return _result(
            cid, title, status,
            f"{len(rows)} card line(s) · {len(items)} to look at" if rows else "No desk card lines.",
            items,
            why="Shop items leave the store when handed to a desk; only a signed, confirmed card proves where each one went.",
            fix_hint="Desks sign as soon as items are handed over, and confirm the list with the Storekeeper's code at closing.",
            keywords=["issueRetailToDesk", "signRetailLine", "confirmRetailCard", "retail_desk_cards"])

    def check_shop_stock(self, data, now):
        cid, title = "shop_stock", "Shop items in stock"
        rows = data.get("shop")
        if rows is None:
            return _result(cid, title, "error", "Could not read retail_items (run the 20261224 migration on this project).")
        active = [r for r in rows if r.get("is_active", True)]
        out = [r for r in active if int(r.get("current_stock") or 0) <= 0]
        low = [r for r in active if 0 < int(r.get("current_stock") or 0) <= int(r.get("min_threshold") or 0)]
        items = [f"Out of stock: {r.get('name')}" for r in out] + \
                [f"Low: {r.get('name')} — {r.get('current_stock')} left (min {r.get('min_threshold')})" for r in low]
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(active)} shop item(s) · {len(out)} out · {len(low)} low",
            items,
            why="A desk cannot sell what the Storekeeper cannot hand out.",
            fix_hint="The Admin records a purchase; the Storekeeper counts it and signs.",
            keywords=["retail_items", "recordStockPurchase"])

    def check_store_stock(self, data, now):
        cid, title = "store_stock", "Store items (chemicals, towels, soap) above their minimum"
        table = data.get("store_table")
        raw = data.get("store_items")
        if table:
            # The consumables table (what the app uses once it holds items).
            items_all = [{
                "name": r.get("name"),
                "unit": r.get("unit"),
                "currentStock": r.get("current_stock"),
                "minThreshold": r.get("min_threshold"),
                "isDecommissioned": r.get("is_decommissioned"),
            } for r in table]
        else:
            if raw is None:
                return _result(cid, title, "error", "Could not read the store items.")
            try:
                import json as _json
                items_all = _json.loads((raw[0] or {}).get("full_name") or "[]") if raw else []
            except Exception:
                items_all = []
        if not items_all:
            return _result(cid, title, "ok", "No store items saved on the server yet.")
        live = [c for c in items_all if not c.get("isDecommissioned")]
        out = [c for c in live if float(c.get("currentStock") or 0) <= 0]
        low = [c for c in live if 0 < float(c.get("currentStock") or 0) <= float(c.get("minThreshold") or 0)]
        items = [f"Out: {c.get('name')}" for c in out] + \
                [f"Low: {c.get('name')} — {float(c.get('currentStock') or 0):g} {c.get('unit') or ''} (min {float(c.get('minThreshold') or 0):g})"
                 for c in low]
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(live)} store item(s) · {len(out)} out · {len(low)} low",
            items,
            why="An empty chemical or soap stops washing or showers; the shower soap drops by one per person.",
            fix_hint="The Admin records a purchase before the minimum is reached.",
            keywords=["consumables", "app_config_consumables", "lowStoreItems"])

    def check_purchases(self, data, now):
        cid, title = "purchases", "Purchases signed for on time and as bought"
        rows = data.get("purchases")
        if rows is None:
            return _result(cid, title, "error", "Could not read stock_purchases (run the 20261222 migration on this project).")
        items, fail = [], False
        for p in rows:
            when = parse_ts(p.get("created_at"))
            who = p.get("supplier") or "—"
            if p.get("status") == "pending":
                if when and now - when > timedelta(hours=24):
                    items.append(f"Waiting {int((now - when).total_seconds() // 3600)} h for the Storekeeper: {who} ({to_local_str(p.get('created_at'), '%d %b')})")
                continue
            diffs = []
            for l in (p.get("lines") or []):
                got = l.get("qty_received")
                if got is not None and abs(float(got) - float(l.get("qty_ordered") or 0)) > 0.0001:
                    diffs.append(f"{l.get('item_name')} bought {float(l.get('qty_ordered') or 0):g}, counted {float(got):g}")
            if diffs:
                fail = True
                items.append(f"Difference at delivery ({who}, signed by {p.get('received_by') or '—'}): " + "; ".join(diffs))
        return _result(
            cid, title, "fail" if fail else ("warn" if items else "ok"),
            f"{len(rows)} purchase(s) in 7 days · {len(items)} to look at" if rows else "No purchases in the last 7 days.",
            items,
            why="Stock rises only when the Storekeeper counts and signs; a count below the purchase is money paid for goods that did not arrive.",
            fix_hint="Check the difference with the supplier and the Storekeeper the same day.",
            keywords=["recordStockPurchase", "receivePurchase", "stock_purchases"])

    def check_write_offs(self, data, now):
        cid, title = "write_offs", "Write-off requests decided by the Super Admin"
        rows = data.get("writeoffs")
        if rows is None:
            return _result(cid, title, "error", "Could not read stock_write_offs (run the 20261222 migration on this project).")
        items, total = [], 0.0
        for w in rows:
            cost = float(w.get("qty") or 0) * float(w.get("unit_cost") or 0)
            total += cost if w.get("status") == "approved" else 0
            when = parse_ts(w.get("requested_at"))
            if w.get("status") == "pending" and when and now - when > timedelta(hours=24):
                items.append(f"Waiting {int((now - when).total_seconds() // 3600)} h: {w.get('item_name')} "
                             f"{float(w.get('qty') or 0):g} {w.get('unit') or ''} — {w.get('reason') or '—'} ({w.get('requested_by') or '—'})")
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(rows)} request(s) in 7 days · {_money(total)} written off" if rows else "No write-off requests in the last 7 days.",
            items,
            why="Stock leaves the books only with the Super Admin's yes; requests left waiting hide real losses.",
            fix_hint="The Super Admin decides on the 'Write-off requests' card (Prices & stock).",
            keywords=["requestWriteOff", "decideWriteOff", "stock_write_offs"])

    def check_storekeeper_closing(self, data, now):
        cid, title = "storekeeper_closing", "Storekeeper closes every day, nothing left open"
        rows = data.get("sk_closings")
        if rows is None:
            return _result(cid, title, "error", "Could not read storekeeper_closings (run the 20261223 migration on this project).")
        local_now = now.astimezone(app_meta.STATION_TZ)
        yesterday = (local_now.date() - timedelta(days=1)).isoformat()
        days = {str(r.get("day")) for r in rows}
        items = []
        if yesterday not in days and local_now.date() > app_meta.date(2026, 12, 18):
            items.append(f"No Storekeeper closing for {yesterday}")
        names = {
            "cashier_card_open": "Cashier's desk card not confirmed",
            "washer_sheet_missing": "No photo of the head washer's signed stock card",
            "delivery_difference": "A delivery signed with a difference",
            "delivery_not_signed": "A purchase still waiting for her count",
        }
        for r in rows:
            for code in (r.get("issues") or []):
                items.append(f"{r.get('day')}: {names.get(code, code)}")
            summary = r.get("summary") or {}
            # She reopened her closing (with her PIN) and has not closed again.
            if summary.get("is_reopened") and str(r.get("day")) != local_now.date().isoformat():
                items.append(f"{r.get('day')}: closing reopened and never closed again")
            elif int(summary.get("reopen_count") or 0) > 0:
                items.append(f"{r.get('day')}: closing reopened {summary.get('reopen_count')} time(s), closed again")
            kept = int(summary.get("cashier_kept") or 0) + int(summary.get("manager_kept") or 0)
            if kept:
                items.append(f"{r.get('day')}: {kept} shop item(s) kept by the desks for the next day")
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(rows)} closing(s) in 3 days · {len(items)} to look at",
            items,
            why="Her closing is where the desk cards, the head washer's stock card and the store are checked each day.",
            fix_hint="The Storekeeper uses the 'Daily closing' tile every evening; the signed card photo can be added later.",
            keywords=["closeStorekeeperDay", "storekeeper_closings"])

    def check_held_cash(self, data, now):
        cid, title = "held_cash", "Cash kept at a desk is settled within 2 days"
        rows = data.get("held")
        if rows is None:
            return _result(cid, title, "error", "Could not read held_cash.")
        items, total = [], 0.0
        for h in rows:
            total += float(h.get("amount") or 0)
            since = parse_ts(h.get("held_since"))
            if since and now - since > timedelta(days=2):
                items.append(f"{_money(h.get('amount'))} kept by {h.get('held_by')} ({app_meta.desk_of(h.get('held_by_role'))}) "
                             f"since {to_local_str(h.get('held_since'), '%d %b')}")
        return _result(
            cid, title, "warn" if items else "ok",
            f"{len(rows)} open · {_money(total)} kept" if rows else "No cash kept at a desk.",
            items,
            why="Cash kept after closing is out of the bank and out of the drawer count until it is settled.",
            fix_hint="Settle it with a deposit slip photo or a transfer the next working day.",
            keywords=["keepCashWithMe", "settleHeldCash", "held_cash"])


    # ------------------------------------------------------------------ closing vs records
    def check_closing_vs_records(self, data, now):
        """A closing is worked out on the desk's phone. Compare its cash and sales with the
        day's records on the server (cars and carpets paid that day by that desk, showers,
        shop sales). A phone that missed a change, or held deleted records, shows here."""
        cid, title = "closing_vs_records", "Shift closing matches the day's records"
        if self._missing(data, "closings", "paid"):
            return _result(cid, title, "error", "Could not read closings or paid cars.")
        import re
        from sentinel.core.station_time import STATION_TZ
        oldest = (now - timedelta(days=2)).astimezone(STATION_TZ).date()
        bad, checked = [], 0
        for c in data["closings"] or []:
            m = re.search(r"(\d{4})-(\d{2})-(\d{2})-(day|night)$", str(c.get("id") or ""))
            if not m:
                continue
            day = datetime(int(m.group(1)), int(m.group(2)), int(m.group(3))).date()
            if day < oldest:
                continue  # older than the records read (3 days)
            meta = app_meta.closing_meta(c)
            desk = app_meta.desk_of(meta.get("closedByRole") or ("manager" if m.group(4) == "night" else "cashier"))
            cash = gross = 0.0
            for b in data["paid"] or []:
                if b.get("status") == "cancelled":
                    continue
                bm = app_meta.booking_meta(b)
                at = app_meta.revenue_moment(b, bm)
                if at is None or at.astimezone(STATION_TZ).date() != day or app_meta.booking_desk(b, bm) != desk:
                    continue
                c_part, _ = app_meta.cash_and_digital(b, bm)
                cash += c_part
                gross += app_meta.booking_amount(b)
            for key in ("showers", "retail"):
                for r in data.get(key) or []:
                    at = parse_ts(r.get("recorded_at"))
                    if at is None or at.astimezone(STATION_TZ).date() != day or app_meta.desk_of(r.get("recorded_by_role")) != desk:
                        continue
                    amt = float(r.get("total_amount") or 0)
                    gross += amt
                    if not app_meta.is_digital_method(r.get("payment_method")):
                        cash += amt
            checked += 1
            saved_cash = float(c.get("cash_revenue") or 0)
            saved_gross = float(c.get("gross_revenue") or 0)
            diffs = []
            if abs(saved_cash - cash) > 1:
                diffs.append(f"cash saved {_money(saved_cash)}, records {_money(cash)}")
            if saved_gross and abs(saved_gross - gross) > 1:
                diffs.append(f"sales saved {_money(saved_gross)}, records {_money(gross)}")
            if diffs:
                bad.append(f"{c.get('id')} ({c.get('cashier_name')}): " + "; ".join(diffs))
        return _result(
            cid, title, "fail" if bad else "ok",
            f"{len(bad)} closing(s) differ from the day's records" if bad
            else f"{checked} recent closing(s) match the day's records.",
            bad,
            why="The closing is computed on the desk's phone; the Admin and the Accountant rely on its figures.",
            fix_hint="Check the phone that closed was reloaded; correct the closing figures if the records are right.",
            keywords=["confirmDailyClosing", "refreshBeforeClosing", "cash_revenue", "gross_revenue"])
