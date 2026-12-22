"""
Offline tests for the Dec 2026 audit fixes: store items from the consumables table,
closing math with the cash count, and each washer's own rate in the closing report.
"""

import json
import os
import tempfile
import unittest
from datetime import datetime, timezone

from sentinel.core.health_checks import HealthChecker

NOW = datetime(2026, 12, 20, 15, 0, tzinfo=timezone.utc)


def _checker():
    return HealthChecker(fetch=lambda e: [], now=lambda: NOW)


class AuditFixTests(unittest.TestCase):
    def test_store_items_read_from_the_consumables_table(self):
        data = {
            "store_table": [
                {"name": "Soap for Shower", "unit": "Bars", "current_stock": 0, "min_threshold": 10, "is_decommissioned": False},
                {"name": "Car Shampoo", "unit": "Liters", "current_stock": 15, "min_threshold": 30, "is_decommissioned": False},
                {"name": "Old spray", "unit": "Cans", "current_stock": 0, "min_threshold": 5, "is_decommissioned": True},
            ],
            "store_items": [],
        }
        r = _checker().check_store_stock(data, NOW)
        self.assertEqual(r["status"], "warn")
        self.assertIn("Out: Soap for Shower", r["items"])
        self.assertTrue(any("Low: Car Shampoo" in i for i in r["items"]))
        self.assertFalse(any("Old spray" in i for i in r["items"]))

    def _closing(self, counted, kept, remaining, method="manager_otp"):
        meta = {"shiftType": "day", "countedCash": counted, "floatKept": kept, "handoverMethod": method}
        return {"id": "2026-12-20-day", "cashier_name": "Chaltu", "cash_revenue": 5000, "petty_cash_expenses": 200,
                "cash_deposited": 0, "cash_remaining": remaining, "notes": "[HANDOVER_META:" + json.dumps(meta) + "]"}

    def test_closing_with_a_cash_count_hands_over_count_minus_float(self):
        # 5,000 cash − 200 petty − 300 tips paid out + 1,000 float = 5,500 counted; 4,500 handed over.
        ok = _checker().check_closing_arithmetic({"closings": [self._closing(5500, 1000, 4500)]}, NOW)
        self.assertEqual(ok["status"], "ok")
        bad = _checker().check_closing_arithmetic({"closings": [self._closing(5500, 1000, 5300)]}, NOW)
        self.assertEqual(bad["status"], "fail")
        dep = _checker().check_closing_arithmetic({"closings": [self._closing(5500, 1000, 0, "bank_deposit")]}, NOW)
        self.assertEqual(dep["status"], "ok")

    def test_closing_report_uses_each_washers_own_rate(self):
        from sentinel.config import SentinelConfig
        from sentinel.core.closing_auditor import ShiftClosingAuditor
        from sentinel.storage.db import LocalAuditDB
        meta = {"washerIds": ["w1"], "collectedByRole": "cashier"}
        today = datetime.now(timezone.utc).isoformat()
        booking = {"id": "b1", "status": "completed", "is_paid": True, "total_amount": 1000, "payment_method": "cash",
                   "created_at": today, "completed_at": today, "paid_at": today, "car_type": "automobile",
                   "delivery_location": "[BOOKING_META:" + json.dumps(meta) + "]"}
        with tempfile.TemporaryDirectory() as tmp:
            cfg = SentinelConfig()
            auditor = ShiftClosingAuditor(cfg, LocalAuditDB(os.path.join(tmp, "t.db")))
            report = auditor.compile_shift_audit("day_shift", live_bookings=[booking], closings=[],
                                                 staff=[{"id": "w1", "commission_rate": 0.25}])
        self.assertEqual(report["commissions_total"], 250.0)  # 1,000 ETB car, one washer at 25%

    def test_kept_overnight_line_is_not_an_alarm_the_next_morning(self):
        # A Cashier line made yesterday evening from items she kept: open until today's closing.
        data = {"desk_cards": [
            {"id": "k1", "desk": "cashier", "item_name": "Cream", "qty_taken": 2, "qty_sold": 0, "qty_returned": 0,
             "status": "signed", "issued_at": "2026-12-19T17:00:00Z", "shortage": 0, "unit_cost": 500,
             "carried_from": "a1", "qty_kept": 0},
        ]}
        r = _checker().check_desk_cards(data, NOW)
        self.assertNotEqual(r["status"], "fail")

    def test_reopened_storekeeper_closing_is_reported(self):
        data = {"sk_closings": [
            {"id": "c1", "day": "2026-12-19", "closed_at": "2026-12-19T15:00:00Z", "issues": [],
             "summary": {"is_reopened": True, "reopen_count": 1}},
            {"id": "c0", "day": "2026-12-18", "closed_at": "2026-12-18T15:00:00Z", "issues": [],
             "summary": {"reopen_count": 2, "cashier_kept": 2}},
        ]}
        r = _checker().check_storekeeper_closing(data, NOW)
        text = " | ".join(r["items"])
        self.assertIn("reopened and never closed again", text)
        self.assertIn("reopened 2 time(s)", text)
        self.assertIn("2 shop item(s) kept", text)


    def _paid_car(self, cid, amount, method, role, paid_at):
        meta = {"paidAt": paid_at, "collectedByRole": role}
        return {"id": cid, "license_plate": cid, "status": "completed", "is_paid": True, "is_carpet": False,
                "payment_method": method, "total_amount": amount, "custom_total_price": amount,
                "created_at": paid_at, "completed_at": paid_at,
                "delivery_location": "[BOOKING_META:" + json.dumps(meta) + "]"}

    def test_closing_is_compared_with_the_days_records(self):
        at = "2026-12-20T09:00:00Z"
        data = {
            "paid": [self._paid_car("A1", 2500, "cash", "cashier", at), self._paid_car("A2", 4100, "telebirr", "cashier", at),
                     self._paid_car("M1", 999, "cash", "operationalManager", at)],
            "showers": [{"total_amount": 500, "payment_method": "cash", "recorded_at": at, "recorded_by_role": "cashier"}],
            "retail": [{"total_amount": 2000, "payment_method": "cash", "recorded_at": at, "recorded_by_role": "cashier"}],
            "closings": [
                {"id": "closing-2026-12-20-day", "cashier_name": "Cashier", "cash_revenue": 5000, "gross_revenue": 9100,
                 "notes": "[HANDOVER_META:" + json.dumps({"closedByRole": "cashier"}) + "]"},
            ],
        }
        r = _checker().check_closing_vs_records(data, NOW)
        self.assertEqual(r["status"], "ok", r)
        # A phone that still held a deleted 500 ETB cash car: saved 5,500 / 9,600.
        data["closings"][0]["cash_revenue"] = 5500
        data["closings"][0]["gross_revenue"] = 9600
        r = _checker().check_closing_vs_records(data, NOW)
        self.assertEqual(r["status"], "fail")
        self.assertIn("cash saved", r["items"][0])

if __name__ == "__main__":
    unittest.main()
