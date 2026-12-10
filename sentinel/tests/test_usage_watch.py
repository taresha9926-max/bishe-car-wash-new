"""
Offline tests for the Usage Watch (how staff use the Dec 2026 features) and the
tool-neutral AI Fix prompt that carries the project rules.
"""

import json
import tempfile
import unittest
from datetime import datetime, timezone

from sentinel.core import ai_fix
from sentinel.core.usage_watch import UsageWatch

NOW = datetime(2026, 12, 10, 15, 0, tzinfo=timezone.utc)


def meta(d):
    return "[BOOKING_META:" + json.dumps(d) + "]"


PAID = [
    # Telebirr, account ticked, confirmed 2 h after payment
    {"id": "1", "status": "completed", "is_paid": True, "payment_method": "telebirr", "total_amount": 800,
     "created_at": "2026-12-10T08:00:00Z",
     "delivery_location": meta({"paidToPhone": "manager", "confStatus": "confirmed",
                                "paidAt": "2026-12-10T08:00:00Z", "confAt": "2026-12-10T10:00:00Z",
                                "stdPrice": 1000, "priceBy": "Cashier • Chaltu",
                                "washStartedAt": "2026-12-10T07:30:00Z", "crewIds": ["w1", "w2"],
                                "orderLog": ["10:30 Cashier: -Engine wash • change -200 ETB • 1000 → 800 ETB"]})},
    # CBE without an account ticked, started with nobody present
    {"id": "2", "status": "completed", "is_paid": True, "payment_method": "cbeBirr", "total_amount": 600,
     "created_at": "2026-12-10T09:00:00Z",
     "delivery_location": meta({"washStartedAt": "2026-12-10T09:00:00Z", "crewIds": []})},
    # Cash at the standard price
    {"id": "3", "status": "completed", "is_paid": True, "payment_method": "cash", "total_amount": 500,
     "created_at": "2026-12-10T10:00:00Z", "delivery_location": meta({"stdPrice": 500})},
]


def fake(endpoint: str):
    if endpoint.startswith("wash_bookings"):
        return PAID
    if endpoint.startswith("daily_closings"):
        return [{"id": "c1", "notes": '[HANDOVER_META:{"digitalCheckWarning":"1 payment not confirmed"}]'},
                {"id": "c2", "notes": "[HANDOVER_META:{}]"}]
    if endpoint.startswith("retail_sales") or endpoint.startswith("shower_records"):
        return []
    if endpoint.startswith("petty_cash_expenses"):
        return [{"id": "p1"}] if "receipt_screenshot=not.is.null" in endpoint else [{"id": "p1"}, {"id": "p2"}]
    return None


class UsageWatchTests(unittest.TestCase):
    def setUp(self):
        self.rep = UsageWatch(fake, now=lambda: NOW).report()
        self.m = {x["id"]: x for x in self.rep["metrics"]}

    def test_digital_checks_count_accounts_and_check_time(self):
        d = self.m["digital_checks"]
        self.assertIn("2 payments", d["value"])
        self.assertIn("50% with an account", d["value"])
        self.assertIn("Median time to check: 2.0 h", d["detail"])
        self.assertEqual(d["level"], "act")  # one payment without an account
        self.assertTrue(d["suggestion"])

    def test_discounts_order_changes_attendance_closings_petty(self):
        self.assertIn("1 of 2 cars below standard", self.m["negotiated"]["value"])
        self.assertIn("1 change(s) · 1 with a removed service", self.m["order_changes"]["value"])
        self.assertEqual(self.m["attendance"]["level"], "act")
        self.assertIn("1 started with nobody present", self.m["attendance"]["detail"])
        self.assertIn("1 of 2 closings", self.m["closing_mismatch"]["value"])
        self.assertIn("1 of 2 expenses", self.m["petty_vouchers"]["value"])
        self.assertEqual(self.rep["missing_sources"], [])

    def test_unreadable_tables_are_listed_not_crashing(self):
        rep = UsageWatch(lambda e: None, now=lambda: NOW).report()
        self.assertIn("wash_bookings", rep["missing_sources"])
        self.assertIn("petty_cash_expenses", rep["missing_sources"])


class AiFixPromptTests(unittest.TestCase):
    def test_prompt_works_for_any_assistant_and_carries_project_rules(self):
        check = {"id": "petty_cash", "title": "Petty cash", "summary": "2 without voucher", "items": ["x"],
                 "why": "proof", "fix_hint": "require photo", "code_keywords": ["recordPettyCashExpense"]}
        with tempfile.TemporaryDirectory() as root:
            out = ai_fix.diagnose(check, gemini_api_key="", root=root)
        self.assertEqual(out["fix_prompt"], out["antigravity_prompt"])
        self.assertTrue(out["fix_prompt"].startswith("Do NOT git push"))
        self.assertIn("state.tr('key')", out["fix_prompt"])
        self.assertIn("Operational Manager desk", out["fix_prompt"])
        self.assertIn("AGENTS.md", out["fix_prompt"])


if __name__ == "__main__":
    unittest.main()
