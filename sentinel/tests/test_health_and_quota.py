"""
Offline tests for Data Health Checks, the AI Fix Assistant (template mode) and the Quota monitor.
The fake database below mirrors real records seen on 30 Nov 2026.
"""

import os
import tempfile
import unittest
from datetime import datetime, timezone

from sentinel.core import ai_fix
from sentinel.core.health_checks import HealthChecker
from sentinel.core.quota import QuotaMonitor
from sentinel.storage.db import LocalAuditDB

NOW = datetime(2026, 11, 30, 15, 30, tzinfo=timezone.utc)  # 18:30 in Bishoftu

FAKE = {
    "station_bays": [
        {"bay_number": 1, "is_occupied": True, "current_booking_id": "b-1234", "active_license_plate": "1234"},
        {"bay_number": 2, "is_occupied": True, "current_booking_id": "b-pickup", "active_license_plate": "PICKUP\tB52547"},
        {"bay_number": 3, "is_occupied": False, "current_booking_id": None, "active_license_plate": None},
    ],
    "wash_bookings?select=id,status,license_plate&id=in.": [
        {"id": "b-1234", "status": "washing", "license_plate": "1234"},
        {"id": "b-pickup", "status": "completed", "license_plate": "PICKUP\tB52547"},
    ],
    "wash_bookings?select=id,license_plate,owner_name,status,is_carpet,created_at&status": [
        {"id": "b-1234", "license_plate": "1234", "owner_name": "test car for service editing", "status": "washing",
         "is_carpet": False, "created_at": "2026-11-30T12:25:50+00:00"},
        {"id": "c-1062", "license_plate": "CPT-1062", "owner_name": "Almaz", "status": "drying",
         "is_carpet": True, "created_at": "2026-11-29T17:35:07+00:00"},
    ],
    "wash_bookings?select=id,license_plate,owner_name,status,is_paid": [
        {"id": "b-1234", "license_plate": "1234", "owner_name": "test car for service editing", "status": "washing",
         "is_paid": False, "total_amount": 500, "created_at": "2026-11-30T12:25:50+00:00"},
        {"id": "x", "license_plate": "PICKUP\tB52547", "owner_name": "Pickup", "status": "completed",
         "is_paid": True, "total_amount": 900, "created_at": "2026-11-29T20:02:34+00:00"},
    ],
    "bank_incoming_transactions": [
        {"id": "s1", "provider": "cbe", "ref_no": "FT1", "amount": 10000, "payer_name": "Nuredin Argib Seid",
         "received_at": "2026-11-30T11:57:13+00:00", "match_status": "unmatched"},
        {"id": "s2", "provider": "telebirr", "ref_no": "DKU9", "amount": 1500, "payer_name": "Mizan Seyifu",
         "received_at": "2026-11-30T15:20:00+00:00", "match_status": "unmatched"},  # only 10 min old
    ],
    "daily_closings": [
        {"id": "closing-2026-11-25-day", "closed_at": "2026-11-25T19:03:50+00:00", "shift_type": "day_shift",
         "cashier_name": "cashier", "cash_revenue": 1200, "petty_cash_expenses": 0, "cash_deposited": 0, "cash_remaining": 1200},
        {"id": "closing-2026-11-25-night", "closed_at": "2026-11-25T19:11:02+00:00", "shift_type": "day_shift",
         "cashier_name": "Operational Manager", "cash_revenue": 1500, "petty_cash_expenses": 0, "cash_deposited": 0, "cash_remaining": 2700},
        {"id": "closing-2026-11-29-day", "closed_at": "2026-11-29T23:43:35+00:00", "shift_type": "day_shift",
         "cashier_name": "Station Gate Cashier", "cash_revenue": 3600, "petty_cash_expenses": 555, "cash_deposited": 0, "cash_remaining": 3504},
    ],
    "staff_members": [
        {"name": "ABREHAM", "role": "leadDetailer", "commission_rate": 0.25},
        {"name": "ANIMUT", "role": "leadDetailer", "commission_rate": 0.25},
        {"name": "MENGISTU", "role": "leadDetailer", "commission_rate": 0.25},
        {"name": "YONAS", "role": "leadDetailer", "commission_rate": 0.25},
        {"name": "BEREKET", "role": "washer", "commission_rate": 0.15},
        {"name": "FITSUM", "role": "washer", "commission_rate": 0.15},
        {"name": "YARED", "role": "washer", "commission_rate": 0.05},
        {"name": "DEGENE (SECURITY)", "role": "washer", "commission_rate": 0},
        {"name": "ALEXANDER", "role": "admin", "commission_rate": 0.02},
    ],
    "app_config_sentinel": [{"battery_level": 38, "last_heartbeat": "2026-11-30T15:14:14+00:00", "sentinel_status": "online"}],
}


def fake_fetch(endpoint: str):
    for key in sorted(FAKE, key=len, reverse=True):
        if endpoint.startswith(key):
            return FAKE[key]
    return None


class HealthCheckTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.results = {r["id"]: r for r in HealthChecker(fake_fetch, now=lambda: NOW).run_all()}

    def test_bay_blocked_by_completed_booking(self):
        r = self.results["stuck_bays"]
        self.assertEqual(r["status"], "fail")
        self.assertEqual(r["item_count"], 1)
        self.assertIn("Bay 2", r["items"][0])

    def test_closing_math_finds_3504_instead_of_3045_and_accepts_night_custody(self):
        r = self.results["closing_math"]
        self.assertEqual(r["status"], "fail")
        self.assertEqual(r["item_count"], 1)  # 25 Nov night = 1,500 + 1,200 received = 2,700 is correct
        self.assertIn("3,045 ETB", r["items"][0])
        self.assertIn("3,504 ETB", r["items"][0])

    def test_night_closing_saved_as_day_shift(self):
        self.assertEqual(self.results["closing_labels"]["status"], "warn")

    def test_washer_shares_over_100_percent(self):
        r = self.results["washer_shares"]
        self.assertEqual(r["status"], "fail")
        self.assertIn("135%", r["summary"])
        self.assertTrue(any("Not a washer" in i for i in r["items"]))

    def test_only_sms_older_than_30_minutes_flagged(self):
        r = self.results["unmatched_sms"]
        self.assertEqual(r["item_count"], 1)
        self.assertIn("10,000 ETB", r["items"][0])

    def test_test_data_and_plate_hygiene(self):
        self.assertEqual(self.results["test_data"]["status"], "warn")
        self.assertEqual(self.results["plate_format"]["status"], "warn")

    def test_car_over_3h_is_stuck_but_carpet_drying_one_day_is_not(self):
        r = self.results["cars_stuck"]
        self.assertEqual(r["status"], "warn")
        self.assertEqual(r["item_count"], 1)
        self.assertIn("1234", r["items"][0])

    def test_phone_signal_16_minutes_old_is_a_warning(self):
        r = self.results["sms_phone"]
        self.assertEqual(r["status"], "warn")
        self.assertIn("Battery 38%", r["summary"])

    def test_a_broken_source_marks_only_that_check(self):
        res = {r["id"]: r for r in HealthChecker(lambda e: None, now=lambda: NOW).run_all()}
        self.assertTrue(all(r["status"] == "error" for r in res.values()))


class AiFixTests(unittest.TestCase):
    def test_template_prompt_uses_matching_code_and_safety_rules(self):
        with tempfile.TemporaryDirectory() as root:
            os.makedirs(os.path.join(root, "lib", "cashier"))
            with open(os.path.join(root, "lib", "cashier", "closing.dart"), "w") as f:
                f.write("void close() {\n  final cash_remaining = cash - 96;\n}\n")
            check = HealthChecker(fake_fetch, now=lambda: NOW).run_all()
            closing = next(r for r in check if r["id"] == "closing_math")
            out = ai_fix.diagnose(closing, gemini_api_key="", root=root)
            self.assertEqual(out["source"], "template")
            self.assertIn("lib/cashier/closing.dart:2", out["files"])
            self.assertTrue(out["antigravity_prompt"].startswith("Do NOT git push"))
            self.assertIn("hermetic test", out["antigravity_prompt"])


class QuotaTests(unittest.TestCase):
    def test_report_with_stats_and_manual_egress(self):
        with tempfile.TemporaryDirectory() as tmp:
            db = LocalAuditDB(os.path.join(tmp, "t.db"))
            stats = {"database_bytes": 60 * 1048576,
                     "tables": [{"table": "sentinel_audit_ledger", "total_bytes": 33554432, "approx_rows": 855}]}
            q = QuotaMonitor(lambda e: stats if e == "rpc/sentinel_db_stats" else None, db)
            rep = q.refresh()
            self.assertTrue(rep["stats_available"])
            self.assertEqual(rep["db_mb"], 60.0)
            rep = q.record_egress(1.2)
            self.assertEqual(rep["egress_gb"], 1.2)
            self.assertIn("egress_forecast_gb", rep)

    def test_missing_setup_shows_hint(self):
        with tempfile.TemporaryDirectory() as tmp:
            rep = QuotaMonitor(lambda e: None, LocalAuditDB(os.path.join(tmp, "t.db"))).refresh()
            self.assertFalse(rep["stats_available"])
            self.assertIn("sentinel_db_stats", rep["setup_hint"])


if __name__ == "__main__":
    unittest.main()
