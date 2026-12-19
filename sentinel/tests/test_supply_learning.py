"""
Offline tests for the supply learner (real use from empty-for-full exchanges).
No network: a fake fetch stands in for Supabase.
"""

import json
import os
import tempfile
import unittest
from datetime import datetime, timedelta, timezone

from sentinel.core.supply_learning import (
    REAL_USE_KEY, RecipeBook, SupplyLearner, package_key, services_from_location,
)

NOW = datetime(2026, 12, 4, 15, 0, tzinfo=timezone.utc)


def iso(days_ago, hour=9):
    return (NOW - timedelta(days=days_ago)).replace(hour=hour).strftime("%Y-%m-%dT%H:%M:%SZ")


class FakeSupabase:
    def __init__(self):
        self.stock = []
        self.showers = []
        self.bookings = []
        self.consumables = [{"id": "CS-009", "name": "Car Shampoo (Active Snow Foam)"}]
        self.recipes = None

    def fetch(self, endpoint):
        def setting(value):
            return [{"full_name": json.dumps(value)}] if value is not None else []
        if endpoint.startswith("staff_credentials?username=eq.app_config_stock_transactions"):
            return setting(self.stock)
        if endpoint.startswith("staff_credentials?username=eq.app_config_shower_records"):
            return setting(self.showers)
        if endpoint.startswith("staff_credentials?username=eq.app_config_consumables"):
            return setting(self.consumables)
        if endpoint.startswith("staff_credentials?username=eq.app_config_supply_recipes"):
            return setting(self.recipes)
        if endpoint.startswith("wash_bookings?"):
            return list(self.bookings)
        return None


class SupplyLearningTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.sb = FakeSupabase()
        self.saved = {}

        def write(key, payload):
            self.saved[key] = json.loads(payload)
            return True

        self.learner = SupplyLearner(
            fetch=self.sb.fetch, write=write, write_back=True,
            db_path=os.path.join(self.tmp.name, "supply.db"), now=lambda: NOW,
        )
        # Pretend history started 30 days ago.
        self.learner._meta("first_collected", (NOW - timedelta(days=30)).isoformat())

    def tearDown(self):
        self.tmp.cleanup()

    def _basic_cars(self, n, days=28):
        for i in range(n):
            self.sb.bookings.append({
                "id": f"b{i}", "car_type": "automobile", "package_id": "a0000000-0000-0000-0000-000000000101",
                "is_carpet": False, "carpet_type": None, "carpet_area_sq_meters": None,
                "delivery_location": None, "completed_at": iso(i % days),
            })

    def test_separate_history_per_project(self):
        # Only works out the file names, inside a temporary folder. It must never open or
        # delete the real history files in sentinel/data (an earlier version deleted them).
        d = self.tmp.name
        test_p = SupplyLearner.history_path("https://zqruekctbxsbqqfijfbv.supabase.co", d)
        live_p = SupplyLearner.history_path("https://siioobajphmwzwwarlrr.supabase.co", d)
        self.assertNotEqual(test_p, live_p)
        self.assertIn("zqruekctbxsbqqfijfbv", test_p)
        self.assertTrue(test_p.startswith(d))

    def test_helpers(self):
        self.assertEqual(package_key("a0000000-0000-0000-0000-000000000109"), "pkg_diamond_full")
        self.assertIsNone(package_key(None))
        self.assertEqual(
            services_from_location('Services: Machine Body Polish, Headlight Restoration [BOOKING_META:{"a":1}]'),
            ["Machine Body Polish", "Headlight Restoration"])
        self.assertEqual(len(RecipeBook().package("pkg_diamond_full")), 17)

    def test_learns_more_shampoo_than_expected(self):
        # 100 Basic washes expect 5 L of shampoo; the head washer returned 6 empty 1 L containers.
        self._basic_cars(100)
        for i in range(6):
            self.sb.stock.append({"id": f"EXCH-{i}", "date": iso(i * 4, 10), "itemId": "CS-009",
                                  "type": "emptyExchangeConsumption", "quantity": 1, "unit": "Liters"})
        res = self.learner.run_daily(force=True)
        item = res["items"]["CS-009"]
        self.assertAlmostEqual(item["expected"], 5.0)
        self.assertAlmostEqual(item["used"], 6.0)
        self.assertTrue(item["ready"])
        self.assertAlmostEqual(res["suggestions"]["srv_body_wash"]["CS-009"], 0.06)
        self.assertEqual(res["cars"], 100)
        self.assertTrue(res["savedToApp"])
        self.assertIn(REAL_USE_KEY, self.saved)
        self.assertEqual(res["history"]["emptiesReturned"], 6)
        self.assertEqual(res["history"]["finishedJobs"], 100)

    def test_not_ready_with_few_exchanges_or_days(self):
        self._basic_cars(20)
        self.sb.stock.append({"id": "EXCH-1", "date": iso(2), "itemId": "CS-009",
                              "type": "emptyExchangeConsumption", "quantity": 1})
        res = self.learner.run_daily(force=True)
        self.assertFalse(res["items"]["CS-009"]["ready"])
        self.assertNotIn("srv_body_wash", res["suggestions"])

    def test_history_kept_past_app_limit_and_undo_removed(self):
        self.sb.stock = [{"id": "EXCH-old", "date": iso(20), "itemId": "CS-009",
                          "type": "emptyExchangeConsumption", "quantity": 1}]
        self.learner.collect_once()
        # The app's list moved on (old record dropped by the 120 limit); a newer one was undone.
        self.sb.stock = [{"id": "EXCH-new", "date": iso(5), "itemId": "CS-009",
                          "type": "emptyExchangeConsumption", "quantity": 1}]
        self.learner.collect_once()
        self.sb.stock = [{"id": "EXCH-newer", "date": iso(3), "itemId": "CS-009",
                          "type": "emptyExchangeConsumption", "quantity": 1},
                         {"id": "EXCH-mid", "date": iso(8), "itemId": "CS-004",
                          "type": "emptyExchangeConsumption", "quantity": 1}]
        self.learner.collect_once()
        with self.learner._conn() as c:
            ids = {r["id"] for r in c.execute("SELECT id FROM stock_tx")}
        self.assertIn("EXCH-old", ids)       # kept beyond the app's limit
        self.assertNotIn("EXCH-new", ids)    # undone in the app (newer than the oldest in its list)
        self.assertIn("EXCH-newer", ids)

    def test_store_movements_table_and_undo_rows(self):
        # The app now saves each movement as its own row; an undo is a row pointing at it.
        rows = [
            {"id": "EX-1", "moved_at": iso(3), "item_id": "CS-009", "item_name": "Shampoo", "type": "emptyExchangeConsumption",
             "quantity": 1, "unit": "Liters", "reverses_id": None, "created_at": "2026-12-19T10:00:00+00:00"},
            {"id": "EX-2", "moved_at": iso(2), "item_id": "CS-009", "item_name": "Shampoo", "type": "emptyExchangeConsumption",
             "quantity": 1, "unit": "Liters", "reverses_id": None, "created_at": "2026-12-19T10:01:00+00:00"},
            {"id": "UNDO-1", "moved_at": iso(2), "item_id": "CS-009", "item_name": "Shampoo", "type": "undo",
             "quantity": 1, "unit": "Liters", "reverses_id": "EX-2", "created_at": "2026-12-19T10:02:00+00:00"},
        ]
        asked = []
        base = self.sb.fetch

        def fetch(endpoint):
            asked.append(endpoint)
            if endpoint.startswith("stock_movements?"):
                return [r for r in rows if "created_at=gt." not in endpoint]
            if endpoint.startswith("shower_records?"):
                return [{"id": "SHW-1", "recorded_at": iso(1), "user_count": 3}]
            return base(endpoint)

        self.learner.fetch = fetch
        added = self.learner.collect_once()
        self.assertEqual(added["stock"], 2)
        self.assertEqual(added["undone"], 1)
        self.assertEqual(added["showers"], 1)
        with self.learner._conn() as c:
            ids = {r["id"] for r in c.execute("SELECT id FROM stock_tx")}
        self.assertEqual(ids, {"EX-1"})
        # The next read asks only for rows added since the last one.
        self.learner.collect_once()
        self.assertTrue(any("created_at=gt." in e for e in asked if e.startswith("stock_movements?")))

    def test_no_write_when_write_back_off(self):
        self.learner.write_back = False
        self._basic_cars(5)
        res = self.learner.run_daily(force=True)
        self.assertFalse(res["savedToApp"])
        self.assertEqual(self.saved, {})

    def test_shower_and_carpet_expected(self):
        self.sb.showers = [{"id": "S1", "recordedAt": iso(1), "userCount": 4}]
        self.sb.bookings = [{"id": "c1", "car_type": "automobile", "package_id": None, "is_carpet": True,
                             "carpet_type": "type_b", "carpet_area_sq_meters": 10, "delivery_location": None,
                             "completed_at": iso(1)}]
        res = self.learner.run_daily(force=True)
        self.assertAlmostEqual(res["items"]["CS-018"]["expected"], 4.0)
        self.assertAlmostEqual(res["items"]["NEW-CARPET"]["expected"], 0.3)
        self.assertEqual(res["showerUsers"], 4)


if __name__ == "__main__":
    unittest.main()
