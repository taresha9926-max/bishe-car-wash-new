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

BOOKING_META_PREFIX = "[BOOKING_META:"
CLOSING_META_PREFIX = "[HANDOVER_META:"

# PayGuard automation is on hold (Dec 2026): staff confirm digital payments by hand.
# While True, bank-SMS matching and the SMS phone are shown as information, not alarms.
PAYGUARD_ON_HOLD = True

# App defaults (Admin can change the pool rate in the app).
VAT_RATE = 0.15
DEFAULT_POOL_RATE = 0.15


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
    """(cash part, digital part) of a paid booking; split payments use the saved split."""
    meta = booking_meta(booking) if meta is None else meta
    split_cash = float(meta.get("splitCash") or 0.0)
    split_digital = float(meta.get("splitDigital") or 0.0)
    if split_cash > 0 or split_digital > 0:
        return split_cash, split_digital
    amt = booking_amount(booking)
    return (0.0, amt) if is_digital_method(booking.get("payment_method")) else (amt, 0.0)


def vat_of(amount: float) -> float:
    """Station rule: VAT is 15% of the price paid (1,000 ETB paid -> 150 ETB VAT)."""
    return round(float(amount or 0.0) * VAT_RATE, 2)


def commission_for(booking: dict, rate: float = DEFAULT_POOL_RATE) -> float:
    """App rule: pool rate x (car wash price - 15% VAT); carpet has no VAT. Tips are not in the pool.
    Example: 1,000 ETB paid -> 150 VAT -> commission worked out from 850."""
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
