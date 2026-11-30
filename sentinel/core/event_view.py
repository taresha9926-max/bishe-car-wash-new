"""
Turns raw audit-ledger rows into readable lines for the console and CSV export:
station local time, the record involved (plate / tag / reference), who did it,
and exactly what changed (old → new).
"""

import json

from sentinel.core.station_time import to_local_str

# Fields that change constantly or are too large to show
_IGNORED_FIELDS = {"updated_at", "synced_at", "payment_meta", "selected_services", "features"}
_IMAGE_FIELDS = {"receipt_url", "bank_slip_photo_url", "receipt_photo_url", "receipt_screenshot"}
_MONEY_FIELDS = {
    "total_amount", "custom_total_price", "commission_amount", "vat_amount", "net_base_revenue",
    "amount", "amount_deposited", "gross_revenue", "cash_revenue", "digital_revenue", "commission_pool",
    "net_station_profit", "cash_deposited", "petty_cash_expenses", "cash_remaining", "base_salary",
    "price_automobile", "price_minibus", "price_truck", "cash_in_drawer_current",
}
_FIELD_LABELS = {
    "status": "Status", "is_paid": "Paid", "payment_method": "Payment", "total_amount": "Price",
    "custom_total_price": "Negotiated price", "car_type": "Car type", "license_plate": "Plate",
    "assigned_bay_id": "Bay", "washer_1_name": "Washer 1", "washer_2_name": "Washer 2",
    "transaction_ref": "Transaction ref", "digital_provider": "Digital provider",
    "commission_amount": "Commission", "vat_amount": "VAT", "is_vat_applicable": "VAT applies",
    "owner_name": "Customer", "customer_phone": "Phone", "completed_at": "Completed at",
    "commission_rate": "Commission rate", "base_salary": "Base salary", "is_active": "Active",
    "is_confirmed": "Confirmed", "cashier_name": "Cashier", "match_status": "Match status",
}
# Roles the database trigger fills in when it cannot know the real staff member
_UNKNOWN_ACTOR_ROLES = {"", "station_device", "system", "none"}


def _load(rec):
    if rec is None or rec == "":
        return {}
    if isinstance(rec, dict):
        return rec
    try:
        val = json.loads(rec)
        return val if isinstance(val, dict) else {}
    except Exception:
        return {}


def _fmt(field, value):
    if value is None or value == "":
        return "—"
    if isinstance(value, bool):
        return "yes" if value else "no"
    if field in _MONEY_FIELDS:
        try:
            return f"{float(value):,.0f} ETB"
        except (TypeError, ValueError):
            pass
    if isinstance(value, str) and value.startswith("[BOOKING_META"):
        return "payment details"
    if field.endswith("_at") or field.endswith("_date"):
        return to_local_str(value, "%d %b %H:%M") or str(value)
    text = str(value).replace("\t", " ").replace("\n", " ")
    return text if len(text) <= 40 else text[:37] + "…"


def record_label(table: str, rec: dict) -> str:
    if not rec:
        return ""
    if table == "wash_bookings":
        plate = str(rec.get("license_plate") or "").replace("\t", " ").strip()
        kind = "Carpet" if rec.get("is_carpet") else (rec.get("car_type") or "")
        return " · ".join(x for x in [plate, str(kind)] if x)
    if table == "bank_incoming_transactions":
        return f"{str(rec.get('provider') or '').upper()} {rec.get('ref_no') or ''} {_fmt('amount', rec.get('amount'))}".strip()
    if table == "daily_closings":
        return f"Closing {to_local_str(rec.get('closing_date'), '%d %b')} · {rec.get('shift_type') or ''}".strip(" ·")
    if table == "staff_members":
        return str(rec.get("name") or "")
    if table == "cash_handovers":
        return f"Handover {_fmt('amount', rec.get('net_cash_handed_over'))}"
    return str(rec.get("id") or "")[:12]


def actor_label(event: dict, new: dict, old: dict) -> str:
    table = event.get("table_name") or ""
    role = str(event.get("actor_role") or "").strip().lower()
    name = str(event.get("actor_name") or "").strip()
    if table == "bank_incoming_transactions":
        return "Sentinel phone (bank SMS)"
    if table == "daily_closings":
        cashier = (new or old).get("cashier_name")
        if cashier:
            return f"{cashier} (closing)"
    if table == "wash_bookings" or role in _UNKNOWN_ACTOR_ROLES:
        # The trigger only knows the customer's name here, not which staff member acted.
        return "Staff not identified"
    return f"{name} ({role})" if name and role else (name or "Staff not identified")


def changes_summary(event: dict, new: dict, old: dict) -> str:
    action = str(event.get("action") or "").upper()
    table = event.get("table_name") or ""
    if action == "INSERT":
        if table == "wash_bookings":
            parts = [
                f"New booking ({new.get('booking_origin') or 'desk'})",
                _fmt("total_amount", new.get("custom_total_price") or new.get("total_amount")),
                f"status {new.get('status') or '—'}",
            ]
            return ", ".join(parts)
        if table == "bank_incoming_transactions":
            payer = new.get("payer_name") or new.get("payer_phone") or "unknown payer"
            return f"Bank SMS received: {_fmt('amount', new.get('amount'))} from {payer} (match: {new.get('match_status') or '—'})"
        if table == "daily_closings":
            return (f"Shift closed by {new.get('cashier_name') or '—'}: gross {_fmt('gross_revenue', new.get('gross_revenue'))}, "
                    f"cash {_fmt('cash_revenue', new.get('cash_revenue'))}, petty cash {_fmt('petty_cash_expenses', new.get('petty_cash_expenses'))}")
        return "Created"
    if action == "DELETE":
        return "Deleted"
    changes = []
    for key in sorted(set(old) | set(new)):
        if key in _IGNORED_FIELDS:
            continue
        before, after = old.get(key), new.get(key)
        if before == after:
            continue
        label = _FIELD_LABELS.get(key, key.replace("_", " "))
        if key in _IMAGE_FIELDS:
            changes.append(f"{label}: image {'added' if after else 'removed'}")
            continue
        if key == "delivery_location" and isinstance(after, str) and after.startswith("[BOOKING_META"):
            changes.append("Payment details recorded")
            continue
        changes.append(f"{label}: {_fmt(key, before)} → {_fmt(key, after)}")
    return "; ".join(changes) if changes else "No visible change"


def describe(event: dict) -> dict:
    """Returns the event with readable fields added (raw record copies are dropped to keep responses small)."""
    new = _load(event.get("new_record"))
    old = _load(event.get("old_record"))
    flags = event.get("anomaly_flags")
    if isinstance(flags, str):
        try:
            flags = json.loads(flags)
        except Exception:
            flags = [flags]
    return {
        "id": event.get("id"),
        "local_time": to_local_str(event.get("recorded_at")),
        "table_name": event.get("table_name"),
        "action": event.get("action"),
        "record": record_label(event.get("table_name") or "", new or old),
        "actor": actor_label(event, new, old),
        "changes": changes_summary(event, new, old),
        "risk_score": int(event.get("risk_score") or 0),
        "flags": flags or [],
        "notes": event.get("notes") or "",
    }
