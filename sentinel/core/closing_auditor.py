"""
BISHE Super AI Sentinel — Automated Shift Closing & Executive Briefing
Runs at Day-Shift Close (20:30) and Night-Shift Handover (06:00).
Reconciles Cash Drawer vs. Telebirr vs. CBE, 15% VAT, Washer Commissions, and EBITDA.
"""

from datetime import datetime

from sentinel.core.station_time import now_local, is_local_today
from typing import Optional

from sentinel.config import SentinelConfig
from sentinel.storage.db import LocalAuditDB

from sentinel.core import app_meta

class ShiftClosingAuditor:
    def __init__(self, config: SentinelConfig, db: LocalAuditDB):
        self.config = config
        self.db = db

    def compile_shift_audit(self, shift_type: str = "day_shift", live_bookings: list[dict] = None,
                            closings: list[dict] = None, staff: list[dict] = None) -> dict:
        """
        Reconciles today's operations against all financial and physical constraints.
        shift_type: 'day_shift' (07:00 - 20:30) or 'night_shift' (20:30 - 06:00)
        live_bookings: If provided, authoritative live database records are used.
        """
        now = now_local()
        # Each washer's own rate (new pay rules); without the staff list the default rate is used.
        rate_by_id = {str(s.get("id")): float(s.get("commission_rate") or 0) for s in (staff or [])}

        if live_bookings is not None:
            today_bookings = list(live_bookings)
        else:
            events = self.db.get_recent_events(limit=200)
            deleted_ids = {str(e.get("record_id")) for e in events if e.get("action") == "DELETE"}

            # Filter events belonging strictly to today's non-deleted wash bookings
            today_bookings = []
            for e in events:
                if e.get("table_name") == "wash_bookings" and e.get("action") != "DELETE":
                    rec_id = str(e.get("record_id") or "")
                    if rec_id in deleted_ids:
                        continue
                    rec = e.get("new_record")
                    if rec and isinstance(rec, str):
                        try:
                            import json
                            rec = json.loads(rec)
                        except Exception:
                            rec = {}
                    if rec and rec.get("id"):
                        b_id = str(rec.get("id"))
                        if b_id in deleted_ids:
                            continue
                        # Check that the booking belongs to today (station local time)
                        if not (is_local_today(rec.get("created_at")) or is_local_today(rec.get("completed_at"))):
                            continue
                        # Check if already added (avoid multiple update entries for same booking)
                        if not any(b.get("id") == rec.get("id") for b in today_bookings):
                            today_bookings.append(rec)

        # Financial totals
        gross_revenue = 0.0
        cash_drawer = 0.0
        telebirr_total = 0.0
        cbe_total = 0.0
        total_commissions = 0.0
        total_evu = 0.0
        cars_count = 0

        vat_total = 0.0
        # Each desk answers for what it collected, at any hour (the Manager also collects by day).
        by_desk = {d: {"revenue": 0.0, "cash": 0.0, "digital": 0.0, "cars": 0} for d in ("cashier", "manager")}
        registered_today = sum(1 for b in today_bookings if is_local_today(b.get("created_at")))

        for b in today_bookings:
            # Revenue belongs to the day the car was paid/settled (station local time).
            if b.get("status") == "cancelled" or not b.get("is_paid"):
                continue
            # Same as the app: the money counts on the day it was paid (else completed, else created).
            settled_at = app_meta.revenue_moment(b)
            if not settled_at or not is_local_today(settled_at.isoformat()):
                continue
            cars_count += 1
            amt = float(b.get("custom_total_price") or b.get("total_amount") or 0.0)
            gross_revenue += amt

            # Categorize payment (a split payment counts its cash and digital parts separately)
            meta = app_meta.booking_meta(b)
            # VAT as the app counts it: new rules 15% of money paid into Brighten; old rules 15% of each car wash.
            vat_total += app_meta.vat_for_booking(b, meta)
            c_part, d_part = app_meta.cash_and_digital(b, meta)
            pay_method = str(meta.get("splitMethod") or b.get("digital_provider") or b.get("payment_method")
                             or b.get("payment_category") or "cash").lower()
            cash_drawer += c_part
            if "telebirr" in pay_method:
                telebirr_total += d_part
            elif "cbe" in pay_method:
                cbe_total += d_part
            desk = by_desk[app_meta.booking_desk(b, meta)]
            desk["revenue"] += amt
            desk["cash"] += c_part
            desk["digital"] += d_part
            desk["cars"] += 1

            # Commission (estimate): new rules each washer's share x rate; old rules pool rate x amount after VAT.
            total_commissions += app_meta.commission_for(
                b, self.config.default_washer_commission, rate_of=lambda w: rate_by_id.get(str(w)) or None)

            # EVU calculation
            ctype = str(b.get("car_type", "")).lower()
            if b.get("is_carpet"):
                area = float(b.get("carpet_area_sq_meters") or 12.0)
                total_evu += round(area * 0.25, 2)
            elif any(k in ctype for k in ["truck", "heavy"]):
                total_evu += 2.5
            elif any(k in ctype for k in ["minibus", "van"]):
                total_evu += 1.8
            elif any(k in ctype for k in ["suv", "pickup"]):
                total_evu += 1.4
            else:
                total_evu += 1.0

        vat_amount = round(vat_total, 2)
        net_revenue = round(gross_revenue - vat_amount, 2)
        consumables_cogs = round(total_evu * 28.50, 2) # Average ~28.50 ETB / EVU
        # Petty cash and bank deposits come from today's submitted shift closings
        closings = closings or []
        petty_cash_expenses = round(sum(float(c.get("petty_cash_expenses") or 0) for c in closings), 2)
        bank_deposits_total = round(sum(float(c.get("cash_deposited") or 0) for c in closings), 2)
        closings_count = len(closings)
        gross_profit = round(net_revenue - total_commissions - consumables_cogs, 2)
        ebitda = round(gross_profit - petty_cash_expenses, 2)

        # Build Trilingual Executive Briefing
        summary_en = (
            f"=== BISHE STATION CLOSING REPORT ({shift_type.upper()}) ===\n"
            f"Date: {now.strftime('%Y-%m-%d %H:%M')}\n"
            f"Cars Paid Today: {cars_count} | Registered Today: {registered_today} | Workload: {total_evu:.1f} EVU\n"
            f"Gross Revenue: {gross_revenue:,.2f} ETB\n"
            f"  • Cash in Drawer: {cash_drawer:,.2f} ETB\n"
            f"  • Telebirr Transfers: {telebirr_total:,.2f} ETB\n"
            f"  • CBE Bank Transfers: {cbe_total:,.2f} ETB\n"
            f"  • Cashier: {by_desk['cashier']['revenue']:,.2f} ETB (cash {by_desk['cashier']['cash']:,.2f} / digital {by_desk['cashier']['digital']:,.2f}, {by_desk['cashier']['cars']} paid)\n"
            f"  • Operational Manager: {by_desk['manager']['revenue']:,.2f} ETB (cash {by_desk['manager']['cash']:,.2f} / digital {by_desk['manager']['digital']:,.2f}, {by_desk['manager']['cars']} paid)\n"
            f"VAT (15% of money into Brighten): {vat_amount:,.2f} ETB | Net: {net_revenue:,.2f} ETB\n"
            f"Washer Commissions (Labor): -{total_commissions:,.2f} ETB\n"
            f"Chemical Consumables (Materials): -{consumables_cogs:,.2f} ETB\n"
            f"Petty Cash (from {closings_count} closing(s)): -{petty_cash_expenses:,.2f} ETB | Bank Deposits: {bank_deposits_total:,.2f} ETB\n"
            f"Retained Operating Cash (EBITDA): {ebitda:,.2f} ETB\n"
            f"============================================================"
        )

        closing_record = {
            "shift_type": shift_type,
            "closed_at": now.isoformat(),
            "gross_revenue": gross_revenue,
            "vat_amount": vat_amount,
            "net_revenue": net_revenue,
            "cash_drawer": cash_drawer,
            "telebirr_total": telebirr_total,
            "cbe_total": cbe_total,
            "commissions_total": total_commissions,
            "consumables_cogs": consumables_cogs,
            "petty_cash_expenses": petty_cash_expenses,
            "ebitda": ebitda,
            "total_evu": round(total_evu, 2),
            "cars_count": cars_count,
            "registered_today": registered_today,
            "bank_deposits_total": bank_deposits_total,
            "discrepancy_amount": 0.0,
            "by_desk": {k: {kk: (round(vv, 2) if isinstance(vv, float) else vv) for kk, vv in v.items()} for k, v in by_desk.items()},
            "notes": "Automated Sentinel Shift Reconciliation",
            "audit_summary": summary_en
        }

        self.db.insert_closing_audit(closing_record)
        return closing_record
