"""
Offline tests for the store checks (Dec 2026) and the new pay rules in app_meta.
"""

import json
import unittest
from datetime import datetime, timezone

from sentinel.core import app_meta
from sentinel.core.health_checks import HealthChecker

NOW = datetime(2026, 12, 20, 15, 0, tzinfo=timezone.utc)  # 18:00 in Bishoftu, 20 Dec

STORE = {
    "retail_desk_cards": [
        {"id": "1", "desk": "cashier", "item_name": "Perfume", "qty_taken": 3, "qty_sold": 1, "qty_returned": 0,
         "status": "signed", "issued_at": "2026-12-19T06:00:00Z", "shortage": 0, "unit_cost": 600},
        {"id": "2", "desk": "manager", "item_name": "Towel", "qty_taken": 2, "qty_sold": 0, "qty_returned": 0,
         "status": "signed", "issued_at": "2026-12-19T17:00:00Z", "shortage": 0, "unit_cost": 300},
        {"id": "3", "desk": "cashier", "item_name": "Cream", "qty_taken": 1, "qty_sold": 0, "qty_returned": 0,
         "status": "issued", "issued_at": "2026-12-20T06:00:00Z", "shortage": 0, "unit_cost": 900},
        {"id": "4", "desk": "cashier", "item_name": "Dog skin", "qty_taken": 2, "qty_sold": 1, "qty_returned": 0,
         "status": "confirmed", "issued_at": "2026-12-18T06:00:00Z", "confirmed_at": "2026-12-18T17:00:00Z",
         "shortage": 1, "unit_cost": 500},
    ],
    "retail_items": [
        {"id": "RTL-1", "name": "Perfume", "current_stock": 0, "min_threshold": 3, "is_active": True},
        {"id": "RTL-2", "name": "Towel", "current_stock": 2, "min_threshold": 3, "is_active": True},
        {"id": "RTL-3", "name": "Cream", "current_stock": 9, "min_threshold": 3, "is_active": True},
    ],
    "stock_purchases": [
        {"id": "p1", "created_at": "2026-12-18T08:00:00Z", "supplier": "Oromia Chem", "status": "pending", "lines": []},
        {"id": "p2", "created_at": "2026-12-19T08:00:00Z", "supplier": "Addis Supply", "status": "received",
         "received_by": "Almaz", "lines": [{"item_name": "Shampoo", "qty_ordered": 20, "qty_received": 18}]},
    ],
    "stock_write_offs": [
        {"id": "w1", "item_name": "Shampoo", "qty": 2, "unit": "Liters", "unit_cost": 220, "reason": "Leaked",
         "requested_at": "2026-12-18T09:00:00Z", "requested_by": "Almaz", "status": "pending"},
    ],
    "storekeeper_closings": [
        {"id": "c1", "day": "2026-12-18", "closed_at": "2026-12-18T16:00:00Z", "closed_by": "Almaz",
         "issues": ["washer_sheet_missing"], "has_sheet": False},
    ],
    "held_cash": [
        {"id": "h1", "held_by": "Chaltu", "held_by_role": "cashier", "amount": 4500, "held_since": "2026-12-17T17:00:00Z",
         "status": "open"},
    ],
    "staff_credentials?select=full_name&username=eq.app_config_consumables": [
        {"full_name": json.dumps([
            {"name": "Soap for Shower", "currentStock": 0, "minThreshold": 10, "unit": "Bars"},
            {"name": "Car Shampoo", "currentStock": 12, "minThreshold": 15, "unit": "Liters"},
            {"name": "Old spray", "currentStock": 0, "minThreshold": 5, "isDecommissioned": True},
        ])},
    ],
}


def fake_fetch(endpoint):
    for key, rows in STORE.items():
        if endpoint.startswith(key):
            return rows
    return []


class StoreCheckTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        hc = HealthChecker(fetch=fake_fetch, now=lambda: NOW)
        cls.results = {r["id"]: r for r in hc.run_all()}

    def test_every_check_runs(self):
        for cid in ("desk_cards", "shop_stock", "store_stock", "purchases", "write_offs", "storekeeper_closing", "held_cash"):
            self.assertNotEqual(self.results[cid]["status"], "error", cid)

    def test_desk_cards(self):
        r = self.results["desk_cards"]
        self.assertEqual(r["status"], "fail")
        text = " | ".join(r["items"])
        self.assertIn("Not confirmed at closing", text)      # Cashier line from yesterday
        self.assertNotIn("Towel", text)                       # Manager confirms next morning: fine
        self.assertIn("Not signed for 9 h", text)             # handed out 09:00, now 18:00 (Bishoftu)
        self.assertIn("Shortage 1", text)

    def test_shop_and_store_stock(self):
        self.assertIn("Out of stock: Perfume", self.results["shop_stock"]["items"])
        self.assertTrue(any("Low: Towel" in i for i in self.results["shop_stock"]["items"]))
        store = self.results["store_stock"]["items"]
        self.assertIn("Out: Soap for Shower", store)
        self.assertFalse(any("Old spray" in i for i in store))  # out of use: not counted

    def test_purchases_write_offs_closing_and_held_cash(self):
        p = self.results["purchases"]
        self.assertEqual(p["status"], "fail")
        self.assertTrue(any("bought 20, counted 18" in i for i in p["items"]))
        self.assertTrue(any("Waiting" in i and "Oromia Chem" in i for i in p["items"]))
        self.assertTrue(any("Leaked" in i for i in self.results["write_offs"]["items"]))
        c = self.results["storekeeper_closing"]["items"]
        self.assertIn("No Storekeeper closing for 2026-12-19", c)
        self.assertTrue(any("signed stock card" in i for i in c))
        self.assertTrue(any("4,500" in i for i in self.results["held_cash"]["items"]))


class PayRulesTests(unittest.TestCase):
    def _b(self, meta, **kw):
        b = {"total_amount": 1000, "payment_method": "telebirr", **kw}
        b["delivery_location"] = "[BOOKING_META:" + json.dumps(meta) + "]"
        return b

    def test_new_rules_vat_only_on_money_into_brighten(self):
        b = self._b({"paidAt": "2026-12-18T08:00:00Z", "paidToPhone": "brighten", "tip": 100})
        self.assertAlmostEqual(app_meta.vat_for_booking(b), 150.0)   # tip not in the 1,000
        self.assertAlmostEqual(app_meta.vat_for_booking(self._b({"paidAt": "2026-12-18T08:00:00Z", "paidToPhone": "owner"})), 0.0)
        cash = self._b({"paidAt": "2026-12-18T08:00:00Z"}, payment_method="cash")
        self.assertAlmostEqual(app_meta.vat_for_booking(cash), 0.0)

    def test_old_rules_vat_on_each_car_wash(self):
        old = self._b({}, payment_method="cash", created_at="2026-12-10T08:00:00Z")
        self.assertAlmostEqual(app_meta.vat_for_booking(old), 150.0)
        self.assertAlmostEqual(app_meta.commission_for(old), 127.5)  # 15% of 850

    def test_new_rules_shares_and_commission(self):
        b = self._b({"paidAt": "2026-12-18T08:00:00Z", "washerIds": ["a", "b"]})
        self.assertEqual(app_meta.shares_v2(b), {"a": 500.0, "b": 500.0})
        self.assertAlmostEqual(app_meta.commission_for(b, rate_of=lambda w: 0.25 if w == "a" else 0.20), 225.0)

    def test_shop_and_shower_vat(self):
        row = {"recorded_at": "2026-12-18T08:00:00Z", "payment_method": "cbeBirr", "paid_to_phone": "brighten", "total_amount": 900}
        self.assertAlmostEqual(app_meta.vat_for_record(row), 135.0)
        self.assertAlmostEqual(app_meta.vat_for_record({**row, "paid_to_phone": "manager"}), 0.0)


if __name__ == "__main__":
    unittest.main()
