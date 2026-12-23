"""
BISHE Super AI Sentinel — reading the app's extra booking / closing details
The app keeps details that have no own column inside text fields:
  wash_bookings.delivery_location  ... [BOOKING_META:{json}]
  daily_closings.notes             ... [HANDOVER_META:{json}]
These helpers read them exactly like the app does (SupabaseWashRepositoryImpl.decodeBookingMeta),
and hold the app's money rules so the Sentinel's numbers match the desks.
Nothing here touches the network or the database.
"""

import json
from datetime import date

from sentinel.core.station_time import parse_ts, STATION_TZ

BOOKING_META_PREFIX = "[BOOKING_META:"
CLOSING_META_PREFIX = "[HANDOVER_META:"

# PayGuard automation is on hold (Dec 2026): staff confirm digital payments by hand.
# While True, bank-SMS matching and the SMS phone are shown as information, not alarms.
PAYGUARD_ON_HOLD = True

# App defaults (Admin can change the pool rate in the app).
VAT_RATE = 0.15
DEFAULT_POOL_RATE = 0.15

# New pay rules (app: FinancialTotalsService.payRulesV2From), for money paid from this
# station day on:
#  - each car / carpet's price is shared equally by the washers assigned to it ("share");
#  - monthly commission = (shares - the washer's part of the washers' 25% of the month's
#    expenses) x the washer's own rate (20% / 25%), worked out on the payroll;
#  - VAT is 15% of the station money paid into Brighten's accounts (no per-car VAT);
#  - a tip goes to the washers ticked for it and is paid in cash from the drawer at closing.
PAY_RULES_V2_FROM = date(2026, 12, 15)
WASHERS_EXPENSE_PART = 0.25


def _tagged_json(raw, prefix: str) -> dict:
    if not raw:
        return {}
    s = str(raw)
    start = s.find(prefix)
    if start == -1:
        return {}
    begin = start + len(prefix)
    end = s.rfind("]")
    if end <= begin:
        return {}
    try:
        data = json.loads(s[begin:end])
        return data if isinstance(data, dict) else {}
    except Exception:
        return {}


def booking_meta(booking: dict) -> dict:
    """Extra details of a wash booking (paid-to account, manual check, standard price, order log...)."""
    return _tagged_json((booking or {}).get("delivery_location"), BOOKING_META_PREFIX)


def closing_meta(closing: dict) -> dict:
    """Extra details of a shift closing (shift, handover, digital check warning...)."""
    return _tagged_json((closing or {}).get("notes"), CLOSING_META_PREFIX)


def desk_of(role) -> str:
    """'manager' for the Operational Manager, otherwise 'cashier' (same rule as the app)."""
    r = str(role or "").lower()
    return "manager" if r in ("operationalmanager", "manager") else "cashier"


def booking_desk(booking: dict, meta: dict = None) -> str:
    meta = booking_meta(booking) if meta is None else meta
    return desk_of(meta.get("collectedByRole"))


def booking_amount(booking: dict) -> float:
    """Amount charged: the negotiated price when set, else the booking total."""
    try:
        return float(booking.get("custom_total_price") or booking.get("total_amount") or 0.0)
    except (TypeError, ValueError):
        return 0.0


def is_digital_method(method) -> bool:
    m = str(method or "cash").lower()
    return m not in ("", "cash", "none")


def cash_and_digital(booking: dict, meta: dict = None) -> tuple[float, float]:
    """(cash part, digital part) of a paid booking; split payments use the saved split.
    A credit car settled on account (signed coupon, "onAcct") brought in no money: (0, 0)."""
    meta = booking_meta(booking) if meta is None else meta
    if meta.get("onAcct") is True:
        return 0.0, 0.0
    split_cash = float(meta.get("splitCash") or 0.0)
    split_digital = float(meta.get("splitDigital") or 0.0)
    if split_cash > 0 or split_digital > 0:
        return split_cash, split_digital
    amt = booking_amount(booking)
    return (0.0, amt) if is_digital_method(booking.get("payment_method")) else (amt, 0.0)


def revenue_moment(booking: dict, meta: dict = None):
    """When the money counts (app rule): paid time, else completed, else created."""
    meta = booking_meta(booking) if meta is None else meta
    return parse_ts(meta.get("paidAt")) or parse_ts(booking.get("completed_at")) or parse_ts(booking.get("created_at"))


def uses_pay_rules_v2(booking: dict, meta: dict = None) -> bool:
    t = revenue_moment(booking, meta)
    return t is not None and t.astimezone(STATION_TZ).date() >= PAY_RULES_V2_FROM


def record_uses_pay_rules_v2(recorded_at) -> bool:
    t = parse_ts(recorded_at)
    return t is not None and t.astimezone(STATION_TZ).date() >= PAY_RULES_V2_FROM


def tip_of(meta: dict) -> float:
    try:
        return float((meta or {}).get("tip") or 0.0)
    except (TypeError, ValueError):
        return 0.0


def paid_to(meta_or_row: dict, key: str = "paidToPhone") -> str:
    return str((meta_or_row or {}).get(key) or "").strip().lower()


def washer_ids(booking: dict, meta: dict = None) -> list:
    """The washers assigned to a car (several are kept in the meta; one in assigned_washer_id)."""
    meta = booking_meta(booking) if meta is None else meta
    ids = [str(x) for x in (meta.get("washerIds") or []) if str(x)]
    if not ids and booking.get("assigned_washer_id"):
        ids = [str(booking.get("assigned_washer_id"))]
    return ids


def shares_v2(booking: dict, meta: dict = None) -> dict:
    """New rules: each assigned washer's share of one car / carpet (full price / washers)."""
    ids = washer_ids(booking, meta)
    if not ids:
        return {}
    each = booking_amount(booking) / len(ids)
    return {w: round(each, 2) for w in ids}


def vat_for_booking(booking: dict, meta: dict = None) -> float:
    """VAT of one paid booking, as the app counts it.
    Old rules: 15% of each car wash (carpet none). New rules: 15% of the digital part paid
    into Brighten's account, tip excluded."""
    meta = booking_meta(booking) if meta is None else meta
    if not uses_pay_rules_v2(booking, meta):
        return 0.0 if booking.get("is_carpet") else vat_of(booking_amount(booking))
    if paid_to(meta) != "brighten":
        return 0.0
    # The app's digital part holds the tip, then takes it off again; this one never holds it.
    _, digital = cash_and_digital(booking, meta)
    return vat_of(max(0.0, digital))


def vat_for_record(row: dict) -> float:
    """VAT of a shower or shop sale: new rules only, digital money paid into Brighten."""
    if not record_uses_pay_rules_v2(row.get("recorded_at")):
        return 0.0
    if not is_digital_method(row.get("payment_method")) or paid_to(row, "paid_to_phone") != "brighten":
        return 0.0
    return vat_of(float(row.get("total_amount") or 0.0))


def vat_of(amount: float) -> float:
    """Station rule: VAT is 15% of the price paid (1,000 ETB paid -> 150 ETB VAT)."""
    return round(float(amount or 0.0) * VAT_RATE, 2)


def commission_for(booking: dict, rate: float = DEFAULT_POOL_RATE, rate_of=None) -> float:
    """Washers' commission for one paid car.
    New rules: each washer's share x that washer's own rate (rate_of(washer_id); an estimate
    before the month's expenses, which the payroll takes off the shares first).
    Old rules: pool rate x (car wash price - 15% VAT); carpet has no VAT. Tips are never in it.
    Example (old): 1,000 ETB paid -> 150 VAT -> commission worked out from 850."""
    meta = booking_meta(booking)
    if uses_pay_rules_v2(booking, meta):
        shares = shares_v2(booking, meta)
        if not shares:
            return 0.0
        return round(sum(v * float((rate_of(w) if rate_of else None) or rate) for w, v in shares.items()), 2)
    amt = booking_amount(booking)
    net = amt if booking.get("is_carpet") else amt - vat_of(amt)
    return round(net * rate, 2)


def wash_bay_busy(status) -> bool:
    """App rule: a wash bay is busy only while its car is assigned or washing (drying frees it)."""
    return str(status or "") in ("assignedToBay", "washing")


BAY_IDS = {
    "b0000000-0000-0000-0000-000000000001": 1,
    "b0000000-0000-0000-0000-000000000002": 2,
    "b0000000-0000-0000-0000-000000000003": 3,
}


def bay_number(booking: dict):
    return BAY_IDS.get(str(booking.get("assigned_bay_id") or ""))
