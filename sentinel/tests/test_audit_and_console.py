"""
Offline tests for the Sentinel (no network, no Supabase).
Run from the project folder:  python -m unittest discover -s sentinel/tests -t .
"""

import http.client
import json
import os
import tempfile
import unittest
import urllib.parse
from datetime import datetime

from sentinel.config import SentinelConfig
from sentinel.core.closing_auditor import ShiftClosingAuditor
from sentinel.core.event_view import describe
from sentinel.core.station_time import STATION_TZ, today_bounds_utc, to_local_str
from sentinel.storage.db import LocalAuditDB


def _event(**kw):
    base = {
        "id": 1, "recorded_at": "2026-11-30T12:26:56+00:00", "table_name": "wash_bookings",
        "action": "UPDATE", "actor_name": "Vitz A11614", "actor_role": "station_device", "risk_score": 0,
        "old_record": {"license_plate": "A11614", "car_type": "automobile", "status": "drying",
                       "total_amount": 500, "is_paid": False, "receipt_url": None},
        "new_record": {"license_plate": "A11614", "car_type": "automobile", "status": "readyForPickup",
                       "total_amount": 350, "is_paid": True, "receipt_url": "data:image/png;base64,AAA"},
    }
    base.update(kw)
    return base


class StationTimeTests(unittest.TestCase):
    def test_local_day_bounds_are_utc_plus_3(self):
        now = datetime(2026, 11, 30, 15, 0, tzinfo=STATION_TZ)
        start, end = today_bounds_utc(now)
        self.assertEqual(start, "2026-11-29T21:00:00Z")
        self.assertEqual(end, "2026-11-30T21:00:00Z")

    def test_utc_shown_in_bishoftu_time(self):
        self.assertEqual(to_local_str("2026-11-30T12:26:56+00:00"), "2026-11-30 15:26:56")


class EventViewTests(unittest.TestCase):
    def test_shows_what_changed_with_old_and_new_values(self):
        d = describe(_event())
        self.assertIn("Status: drying → readyForPickup", d["changes"])
        self.assertIn("Price: 500 ETB → 350 ETB", d["changes"])
        self.assertIn("Paid: no → yes", d["changes"])
        self.assertIn("image added", d["changes"])
        self.assertNotIn("base64", d["changes"])

    def test_customer_name_is_not_shown_as_the_staff_member(self):
        d = describe(_event())
        self.assertEqual(d["actor"], "Staff not identified")
        self.assertEqual(d["record"], "A11614 · automobile")
        self.assertEqual(d["local_time"], "2026-11-30 15:26:56")


class LocalDbTests(unittest.TestCase):
    def test_audit_store_has_no_delete_operations(self):
        for name in ["delete_audit_event", "clear_all_audit_events", "prune_events",
                     "delete_anomaly", "clear_all_anomalies"]:
            self.assertFalse(hasattr(LocalAuditDB, name), name)

    def test_duplicate_events_are_ignored(self):
        with tempfile.TemporaryDirectory() as tmp:
            db = LocalAuditDB(os.path.join(tmp, "t.db"))
            self.assertTrue(db.insert_audit_event(_event(id=7)))
            self.assertFalse(db.insert_audit_event(_event(id=7)))
            self.assertEqual(db.get_all_event_ids(), {7})


class ClosingTotalsTests(unittest.TestCase):
    def test_paid_today_vat_on_money_into_brighten_and_petty_cash_from_closings(self):
        with tempfile.TemporaryDirectory() as tmp:
            cfg = SentinelConfig(os.path.join(tmp, "config.json"))
            auditor = ShiftClosingAuditor(cfg, LocalAuditDB(os.path.join(tmp, "t.db")))
            start, _ = today_bounds_utc()
            now_utc = datetime.now().astimezone().isoformat()
            bookings = [
                {"id": "a", "is_paid": True, "status": "completed", "total_amount": 1150, "payment_method": "cash",
                 "created_at": now_utc, "completed_at": now_utc, "car_type": "automobile"},
                {"id": "b", "is_paid": True, "status": "completed", "total_amount": 600, "is_carpet": True,
                 "payment_method": "telebirr", "created_at": now_utc, "completed_at": now_utc,
                 "delivery_location": '[BOOKING_META:{"paidToPhone":"brighten"}]'},
                {"id": "c", "is_paid": False, "status": "washing", "total_amount": 500, "created_at": now_utc},
                {"id": "d", "is_paid": True, "status": "completed", "total_amount": 900,
                 "created_at": "2020-01-01T08:00:00Z", "completed_at": "2020-01-01T09:00:00Z"},
            ]
            r = auditor.compile_shift_audit(live_bookings=bookings,
                                            closings=[{"petty_cash_expenses": 555, "cash_deposited": 0}])
            self.assertEqual(r["cars_count"], 2)              # unpaid and old bookings excluded
            self.assertEqual(r["registered_today"], 3)
            self.assertAlmostEqual(r["gross_revenue"], 1750)
            # New pay rules (from 15 Dec 2026): VAT is 15% of the money paid into Brighten's
            # account (the 600 Telebirr carpet), not of each car wash paid in cash.
            self.assertAlmostEqual(r["vat_amount"], 90.0)
            self.assertAlmostEqual(r["cash_drawer"], 1150)
            self.assertAlmostEqual(r["telebirr_total"], 600)
            self.assertAlmostEqual(r["petty_cash_expenses"], 555)


class ConsoleSecurityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from sentinel.web_studio.app import start_sentinel_web_studio
        cls.tmp = tempfile.TemporaryDirectory()
        cls.cfg = SentinelConfig(os.path.join(cls.tmp.name, "config.json"))
        cls.cfg.console_password = "test-pass-123"
        cls.db = LocalAuditDB(os.path.join(cls.tmp.name, "t.db"))
        cls.db.insert_audit_event(_event(id=1))
        cls.httpd, cls.port = start_sentinel_web_studio(cls.cfg, cls.db, None,
                                                        ShiftClosingAuditor(cls.cfg, cls.db), None, None, None, port=18088)

    @classmethod
    def tearDownClass(cls):
        cls.httpd.shutdown()
        cls.httpd.server_close()
        cls.tmp.cleanup()

    def _req(self, method, path, body=None, headers=None):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        h = {"Host": f"127.0.0.1:{self.port}"}
        h.update(headers or {})
        conn.request(method, path, body=body, headers=h)
        res = conn.getresponse()
        data = res.read()
        conn.close()
        return res, data

    def _login(self):
        res, _ = self._req("POST", "/login", body=urllib.parse.urlencode({"password": "test-pass-123"}),
                           headers={"Content-Type": "application/x-www-form-urlencoded"})
        self.assertEqual(res.status, 303)
        return res.getheader("Set-Cookie").split(";")[0]

    def test_api_requires_login(self):
        res, _ = self._req("GET", "/api/events")
        self.assertEqual(res.status, 401)

    def test_wrong_password_is_refused(self):
        res, body = self._req("POST", "/login", body="password=nope",
                              headers={"Content-Type": "application/x-www-form-urlencoded"})
        self.assertEqual(res.status, 200)
        self.assertIn(b"Wrong password", body)

    def test_logged_in_sees_readable_events_without_cors(self):
        cookie = self._login()
        res, body = self._req("GET", "/api/events?limit=5", headers={"Cookie": cookie})
        self.assertEqual(res.status, 200)
        self.assertIsNone(res.getheader("Access-Control-Allow-Origin"))
        events = json.loads(body)
        self.assertIn("Status: drying → readyForPickup", events[0]["changes"])

    def test_events_cannot_be_deleted(self):
        cookie = self._login()
        for path in ["/api/delete_event", "/api/clear_events", "/api/prune_events",
                     "/api/delete_anomaly", "/api/clear_anomalies"]:
            res, _ = self._req("POST", path, body="{}", headers={"Cookie": cookie, "Content-Type": "application/json"})
            self.assertEqual(res.status, 404, path)
        self.assertEqual(self.db.get_total_events_count(), 1)

    def test_cross_site_post_is_blocked(self):
        cookie = self._login()
        res, _ = self._req("POST", "/api/clear_chat", body="{}",
                           headers={"Cookie": cookie, "Origin": "https://evil.example", "Content-Type": "application/json"})
        self.assertEqual(res.status, 403)

    def test_browser_login_from_own_page_is_allowed(self):
        # What Chrome/Edge send when the console's own login form is submitted
        res, _ = self._req("POST", "/login", body="password=test-pass-123",
                           headers={"Content-Type": "application/x-www-form-urlencoded",
                                    "Origin": "null", "Sec-Fetch-Site": "same-origin"})
        self.assertEqual(res.status, 303)
        res, _ = self._req("POST", "/login", body="password=test-pass-123",
                           headers={"Content-Type": "application/x-www-form-urlencoded",
                                    "Origin": f"http://127.0.0.1:{self.port}"})
        self.assertEqual(res.status, 303)

    def test_cross_site_fetch_metadata_is_blocked(self):
        cookie = self._login()
        res, _ = self._req("POST", "/api/clear_chat", body="{}",
                           headers={"Cookie": cookie, "Sec-Fetch-Site": "cross-site", "Content-Type": "application/json"})
        self.assertEqual(res.status, 403)

    def test_foreign_host_header_is_blocked(self):
        res, _ = self._req("GET", "/", headers={"Host": "evil.example:18088"})
        self.assertEqual(res.status, 403)

    def test_csv_export(self):
        cookie = self._login()
        res, body = self._req("GET", "/api/events/export.csv", headers={"Cookie": cookie})
        self.assertEqual(res.status, 200)
        text = body.decode("utf-8-sig")
        self.assertIn("time_bishoftu", text)
        self.assertIn("2026-11-30 15:26:56", text)


if __name__ == "__main__":
    unittest.main()
