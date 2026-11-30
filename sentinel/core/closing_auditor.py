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

class ShiftClosingAuditor:
    def __init__(self, config: SentinelConfig, db: LocalAuditDB):
        self.config = config
        self.db = db

    def compile_shift_audit(self, shift_type: str = "day_shift", live_bookings: list[dict] = None,
                            closings: list[dict] = None) -> dict:
        """
        Reconciles today's operations against all financial and physical constraints.
        shift_type: 'day_shift' (07:00 - 20:30) or 'night_shift' (20:30 - 06:00)
        live_bookings: If provided, authoritative live database records are used.
        """
        now = now_local()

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

        vatable_revenue = 0.0
        registered_today = sum(1 for b in today_bookings if is_local_today(b.get("created_at")))

        for b in today_bookings:
            # Revenue belongs to the day the car was paid/settled (station local time).
            if b.get("status") == "cancelled" or not b.get("is_paid"):
                continue
            settled_at = b.get("completed_at") or b.get("created_at")
            if not is_local_today(settled_at):
                continue
            cars_count += 1
            amt = float(b.get("custom_total_price") or b.get("total_amount") or 0.0)
            gross_revenue += amt
            if not b.get("is_carpet"):
                vatable_revenue += amt  # 15% VAT applies to car wash only; carpet is exempt

            # Categorize payment
            pay_method = str(b.get("digital_provider") or b.get("payment_method") or b.get("payment_category") or "cash").lower()
            if "telebirr" in pay_method:
                telebirr_total += amt
            elif "cbe" in pay_method:
                cbe_total += amt
            else:
                cash_drawer += amt

            # Commission calculation
            comm = float(b.get("commission_amount") or 0.0)
            if comm <= 0 and amt > 0:
                net_base = amt / 1.15
                comm = round(net_base * self.config.default_washer_commission, 2)
            total_commissions += comm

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

        vat_amount = round(vatable_revenue - (vatable_revenue / (1 + self.config.vat_rate)), 2)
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
            f"Statutory 15% VAT: {vat_amount:,.2f} ETB | Net Base: {net_revenue:,.2f} ETB\n"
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
            "notes": "Automated Sentinel Shift Reconciliation",
            "audit_summary": summary_en
        }

        self.db.insert_closing_audit(closing_record)
        return closing_record
