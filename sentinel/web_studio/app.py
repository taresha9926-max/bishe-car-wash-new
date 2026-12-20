"""
BISHE Super AI Sentinel — Local Developer Cockpit (Web Studio)
Runs on http://127.0.0.1:8088

Security:
  * Only this laptop can connect (bound to 127.0.0.1).
  * Requests must use the console's own address (Host check) — blocks DNS-rebinding tricks.
  * No cross-site access: no Access-Control-Allow-Origin header, and POSTs must come from the console itself.
  * A password (config.json -> "console_password") is required; a session cookie is set after login.
Audit trail:
  * Events and anomalies can never be deleted. Anomalies can only be marked resolved.
  * The full history can be exported as CSV.
"""

import csv
import hmac
import io
import json
import os
import secrets
import threading
import time
import urllib.parse
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler

from sentinel.core.event_view import describe
from sentinel.core import ai_fix
from sentinel.core.station_time import now_local

SESSION_COOKIE = "bishe_sentinel_session"
SESSION_TTL_SECONDS = 12 * 3600

LOGIN_PAGE = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>BISHE Sentinel — Sign in</title><link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'%3E%3Ctext y='.9em' font-size='90'%3E%F0%9F%9B%A1%3C/text%3E%3C/svg%3E">
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>body{margin:0;font-family:Segoe UI,system-ui,sans-serif;background:#0B1F2A;color:#F8FAFC;display:flex;min-height:100vh;align-items:center;justify-content:center}
form{background:#12303D;padding:28px;border-radius:14px;width:320px;display:flex;flex-direction:column;gap:12px}
input{padding:12px;border-radius:10px;border:1px solid #2A4855;background:#0B1F2A;color:#fff;font-size:16px}
button{padding:12px;border-radius:10px;border:0;background:#007791;color:#fff;font-weight:600;font-size:15px;cursor:pointer}
.err{color:#FCA5A5;font-size:14px}label{font-size:14px;color:#B8CDD6}</style></head>
<body><form method="post" action="/login"><h2 style="margin:0">BISHE Sentinel</h2>
<label for="pw">Console password</label><input id="pw" name="password" type="password" autofocus autocomplete="current-password">
__ERROR__<button type="submit">Sign in</button></form></body></html>"""


class SentinelWebHandler(BaseHTTPRequestHandler):
    config = None
    db = None
    forensic_engine = None
    closing_auditor = None
    developer_projector = None
    super_brain = None
    ingestion_engine = None
    health_checker = None
    _usage_cache = None  # (time, report)
    quota_monitor = None
    sessions: dict[str, float] = {}
    _failed_logins: list[float] = []

    def log_message(self, format, *args):
        pass  # keep the terminal clean

    # ---------------- security helpers ----------------
    def _allowed_hosts(self) -> set[str]:
        port = self.config.web_port
        return {f"127.0.0.1:{port}", f"localhost:{port}"}

    def _host_ok(self) -> bool:
        return (self.headers.get("Host") or "") in self._allowed_hosts()

    def _same_origin_ok(self) -> bool:
        """For POSTs: block requests coming from other websites.
        Modern browsers say where a request came from in Sec-Fetch-Site; older ones send Origin/Referer."""
        site = (self.headers.get("Sec-Fetch-Site") or "").lower()
        if site in ("cross-site", "same-site"):
            return False
        if site in ("same-origin", "none"):
            return True
        origin = self.headers.get("Origin")
        if origin and origin != "null":
            return urllib.parse.urlparse(origin).netloc in self._allowed_hosts()
        referer = self.headers.get("Referer")
        if referer:
            return urllib.parse.urlparse(referer).netloc in self._allowed_hosts()
        return origin != "null"  # local tools send nothing (allowed); an opaque "null" origin is refused

    def _session_token(self) -> str | None:
        raw = self.headers.get("Cookie") or ""
        for part in raw.split(";"):
            name, _, value = part.strip().partition("=")
            if name == SESSION_COOKIE:
                return value
        return None

    def _logged_in(self) -> bool:
        token = self._session_token()
        if not token:
            return False
        expiry = self.sessions.get(token)
        if not expiry or expiry < time.time():
            self.sessions.pop(token, None)
            return False
        return True

    def _send_security_headers(self):
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "same-origin")
        self.send_header("Cache-Control", "no-store")

    def _reject(self, status: int, message: str):
        content = message.encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self._send_security_headers()
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)

    def _serve_login(self, error: str = ""):
        html = LOGIN_PAGE.replace("__ERROR__", f'<div class="err">{error}</div>' if error else "")
        content = html.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self._send_security_headers()
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)

    def _redirect(self, location: str, cookie: str = None):
        self.send_response(303)
        self.send_header("Location", location)
        if cookie:
            self.send_header("Set-Cookie", cookie)
        self._send_security_headers()
        self.send_header("Content-Length", "0")
        self.end_headers()

    def _handle_login(self, body: str):
        now = time.time()
        recent = [t for t in self._failed_logins if now - t < 300]
        SentinelWebHandler._failed_logins = recent
        if len(recent) >= 5:
            return self._serve_login("Too many attempts. Wait 5 minutes.")
        form = urllib.parse.parse_qs(body)
        given = (form.get("password") or [""])[0]
        if given and hmac.compare_digest(given.encode(), str(self.config.console_password).encode()):
            token = secrets.token_urlsafe(32)
            self.sessions[token] = now + SESSION_TTL_SECONDS
            cookie = f"{SESSION_COOKIE}={token}; HttpOnly; SameSite=Strict; Path=/; Max-Age={SESSION_TTL_SECONDS}"
            return self._redirect("/", cookie)
        SentinelWebHandler._failed_logins.append(now)
        return self._serve_login("Wrong password.")

    # ---------------- HTTP verbs ----------------
    def do_OPTIONS(self):
        self._reject(405, "Not allowed")

    def do_GET(self):
        if not self._host_ok():
            return self._reject(403, "Forbidden host")
        parsed = urllib.parse.urlparse(self.path)
        path = parsed.path

        if path == "/favicon.ico":
            # The pages carry their own icon; answer direct requests without a 404 in the console.
            self.send_response(204)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        if path == "/login":
            return self._serve_login()
        if path == "/logout":
            token = self._session_token()
            if token:
                self.sessions.pop(token, None)
            return self._redirect("/login", f"{SESSION_COOKIE}=; Max-Age=0; Path=/")
        if not self._logged_in():
            if path.startswith("/api/"):
                return self._reject(401, "Sign in required")
            return self._redirect("/login")

        if path in ["/", "/index.html"]:
            html_file = os.path.join(os.path.dirname(__file__), "templates", "index.html")
            if not os.path.exists(html_file):
                return self._reject(404, "Not found")
            with open(html_file, "rb") as f:
                content = f.read()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self._send_security_headers()
            self.send_header("Content-Length", str(len(content)))
            self.end_headers()
            self.wfile.write(content)
        elif path == "/api/status":
            self._serve_json(self._status())
        elif path == "/api/events":
            q = urllib.parse.parse_qs(parsed.query)
            limit = max(1, min(int((q.get("limit") or ["50"])[0]), 500))
            before = int((q.get("before") or ["0"])[0]) or None
            table = (q.get("table") or [""])[0] or None
            min_risk = int((q.get("min_risk") or ["0"])[0])
            events = self.db.get_events_page(limit=limit, before_id=before, table=table, min_risk=min_risk)
            self._serve_json([describe(e) for e in events])
        elif path == "/api/events/export.csv":
            self._serve_events_csv()
        elif path == "/api/anomalies":
            self._serve_json(self.db.get_unresolved_anomalies())
        elif path == "/api/closing":
            self._serve_json(self._closing_report())
        elif path == "/api/yield":
            self._serve_json(self._yield())
        elif path == "/api/health":
            hc = self.health_checker
            if hc and hc.last_run_at is None:
                hc.run_all()
            self._serve_json({
                "last_run": hc.last_run_at.astimezone(now_local().tzinfo).strftime("%Y-%m-%d %H:%M") if hc and hc.last_run_at else None,
                "results": hc.last_results if hc else [],
            })
        elif path == "/api/quota":
            qm = self.quota_monitor
            self._serve_json(qm.refresh() if qm else {"stats_available": False})
        elif path == "/api/supply":
            sl = getattr(self, "supply_learner", None)
            self._serve_json((sl.last_result or sl.compute()) if sl else {"available": False})
        elif path == "/api/usage":
            # Usage Watch: how staff use the Dec 2026 features (7 days). Cached 10 min (egress).
            hc = self.health_checker
            if not hc:
                return self._serve_json({"available": False})
            force = "refresh=1" in (parsed.query or "")
            cache = SentinelWebHandler._usage_cache
            if force or not cache or (time.time() - cache[0]) > 600:
                from sentinel.core.usage_watch import UsageWatch
                SentinelWebHandler._usage_cache = (time.time(), UsageWatch(hc.fetch).report())
            self._serve_json(SentinelWebHandler._usage_cache[1])
        elif path == "/api/proposals":
            suggestions = self.developer_projector.detect_ux_friction_patterns(self.db.get_recent_events(limit=50))
            self._serve_json(suggestions)
        elif path == "/api/chat_history":
            history = self.super_brain.conversation_history if self.super_brain else []
            self._serve_json(history)
        else:
            self._reject(404, "Not found")

    def do_POST(self):
        # Read the (small, capped) body first: answering before reading it makes Windows
        # reset the connection, and the browser never sees the 403.
        length = min(int(self.headers.get("Content-Length", 0) or 0), 64 * 1024)
        body = self.rfile.read(length).decode("utf-8", errors="replace") if length > 0 else ""
        if not self._host_ok():
            return self._reject(403, "Forbidden host")
        if not self._same_origin_ok():
            return self._reject(403, "Cross-site request blocked")
        parsed = urllib.parse.urlparse(self.path)
        path = parsed.path

        if path == "/login":
            return self._handle_login(body)
        if not self._logged_in():
            return self._reject(401, "Sign in required")

        try:
            payload = json.loads(body) if body else {}
        except json.JSONDecodeError:
            return self._reject(400, "Invalid JSON")

        if path == "/api/resolve_anomaly":
            anom_id = int(payload.get("anomaly_id", 0))
            notes = str(payload.get("notes") or "Resolved")[:500]
            success = self.db.resolve_anomaly(anom_id, "Tare (Super Admin)", notes)
            self._serve_json({"success": success})
        elif path == "/api/supply/run":
            sl = getattr(self, "supply_learner", None)
            if not sl:
                return self._serve_json({"available": False})
            res = sl.run_daily(force=True)
            return self._serve_json(res)
        elif path == "/api/health/run":
            hc = self.health_checker
            results = hc.run_all() if hc else []
            self._serve_json({"last_run": now_local().strftime("%Y-%m-%d %H:%M"), "results": results})
        elif path == "/api/health/diagnose":
            hc = self.health_checker
            check = next((r for r in (hc.last_results if hc else []) if r.get("id") == payload.get("check_id")), None)
            if not check:
                return self._reject(404, "Unknown check — run the checks first")
            self._serve_json(ai_fix.diagnose(check, self.config.gemini_api_key))
        elif path == "/api/quota/egress":
            try:
                gb = float(payload.get("gb"))
            except (TypeError, ValueError):
                return self._reject(400, "Enter a number in GB")
            if not 0 <= gb <= 1000:
                return self._reject(400, "Out of range")
            self._serve_json(self.quota_monitor.record_egress(gb) if self.quota_monitor else {})
        elif path == "/api/backfill":
            restored = self.ingestion_engine.backfill_missing() if self.ingestion_engine else 0
            self._serve_json({"success": True, "restored": restored, **self._status()})
        elif path == "/api/delete_chat_message":
            idx = int(payload.get("index", -1))
            if self.super_brain and 0 <= idx < len(self.super_brain.conversation_history):
                self.super_brain.conversation_history.pop(idx)
            self._serve_json({"success": True})
        elif path == "/api/project":
            feature_name = str(payload.get("feature_name", "quick-walkin"))[:60]
            self._serve_json(self.developer_projector.scaffold_feature(feature_name))
        elif path == "/api/ask":
            query = str(payload.get("query", "")).strip()[:2000]
            if not query:
                return self._serve_json({"answer": "Please ask a question."})
            if self.super_brain:
                self._serve_json(self.super_brain.ask(query))
            else:
                self._serve_json({"answer": "Super AI Brain initializing..."})
        elif path == "/api/clear_chat":
            if self.super_brain:
                self.super_brain.conversation_history = []
            self._serve_json({"status": "cleared"})
        elif path == "/api/refresh":
            synced_count = 0
            if self.ingestion_engine:
                try:
                    new_events = self.ingestion_engine.sync_once()
                    synced_count = len(new_events) if new_events else 0
                except Exception as e:
                    print(f"[Sentinel Web Studio] Sync error on refresh: {e}")
            if self.super_brain:
                self.super_brain.refresh_all_live_data()
            report = self._closing_report(force=True)
            self._serve_json({"success": True, "synced_events_count": synced_count, **report})
        else:
            self._reject(404, "Not found")

    # ---------------- data helpers ----------------
    def _status(self) -> dict:
        local_count = self.db.get_total_events_count()
        server_max = None
        if self.ingestion_engine:
            server_max = self.ingestion_engine.server_max_id
            if server_max is None:
                server_max = self.ingestion_engine.fetch_server_max_id()
        last_id = self.db.get_last_synced_id()
        reference = server_max if server_max is not None else last_id
        missing = max(0, int(reference or 0) - local_count)
        live_bookings = self.super_brain.get_today_bookings() if self.super_brain else []
        return {
            "status": "online",
            "last_synced_id": last_id,
            "server_max_id": server_max,
            "total_cached_events": local_count,
            "missing_events": missing,
            "unresolved_anomalies_count": len(self.db.get_unresolved_anomalies()),
            "today_live_bookings_count": len(live_bookings),
            "telegram_configured": bool(self.config.telegram_bot_token and self.config.telegram_chat_id),
            "gemini_active": bool(self.config.gemini_api_key),
            "station_time": now_local().strftime("%Y-%m-%d %H:%M"),
            "port": self.config.web_port,
        }

    def _closing_report(self, force: bool = False) -> dict:
        live_bookings = self.super_brain.get_today_bookings(force_refresh=force) if self.super_brain else None
        closings = self.super_brain.get_today_closings() if self.super_brain else []
        staff = self.super_brain.get_staff() if self.super_brain else None
        return self.closing_auditor.compile_shift_audit("day_shift", live_bookings=live_bookings, closings=closings,
                                                        staff=staff)

    def _yield(self) -> dict:
        bookings = self.super_brain.get_today_bookings() if self.super_brain else []
        total_evu = 0.0
        cars_count = 0
        for b in bookings:
            cars_count += 1
            ctype = str(b.get("car_type", "")).lower()
            if b.get("is_carpet"):
                total_evu += round(float(b.get("carpet_area_sq_meters") or 12.0) * 0.25, 2)
            elif any(k in ctype for k in ["truck", "heavy"]):
                total_evu += 2.5
            elif any(k in ctype for k in ["minibus", "van"]):
                total_evu += 1.8
            elif any(k in ctype for k in ["suv", "pickup"]):
                total_evu += 1.4
            else:
                total_evu += 1.0
        shampoo_liters = (total_evu * 125.0) / 1000.0
        perfume_ml = total_evu * 5.0
        return {
            "total_evu": round(total_evu, 1),
            "cars_count": cars_count,
            "shampoo_liters_consumed": round(shampoo_liters, 2),
            "shampoo_canisters_estimated": round(shampoo_liters / 5.0, 2),
            "perfume_ml_consumed": round(perfume_ml, 0),
            "perfume_bottles_estimated": round(perfume_ml / 500.0, 2),
            "chemical_cost_etb": round(total_evu * 28.50, 2),
        }

    def _serve_events_csv(self):
        buf = io.StringIO()
        writer = csv.writer(buf)
        writer.writerow(["event_id", "time_bishoftu", "table", "action", "record", "staff", "what_changed",
                         "risk", "flags", "notes"])
        for e in self.db.iter_all_events():
            d = describe(e)
            writer.writerow([d["id"], d["local_time"], d["table_name"], d["action"], d["record"], d["actor"],
                             d["changes"], d["risk_score"], "|".join(map(str, d["flags"])), d["notes"]])
        content = ("﻿" + buf.getvalue()).encode("utf-8")  # BOM so Excel shows Amharic correctly
        filename = f"bishe_audit_{now_local().strftime('%Y%m%d_%H%M')}.csv"
        self.send_response(200)
        self.send_header("Content-Type", "text/csv; charset=utf-8")
        self.send_header("Content-Disposition", f'attachment; filename="{filename}"')
        self._send_security_headers()
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)

    def _serve_json(self, data, status=200):
        content = json.dumps(data, default=str).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self._send_security_headers()
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)


def start_sentinel_web_studio(config, db, forensic, closing, projector, super_brain, ingestion=None, port=8088,
                              health=None, quota=None, supply=None):
    SentinelWebHandler.config = config
    SentinelWebHandler.db = db
    SentinelWebHandler.forensic_engine = forensic
    SentinelWebHandler.closing_auditor = closing
    SentinelWebHandler.developer_projector = projector
    SentinelWebHandler.super_brain = super_brain
    SentinelWebHandler.ingestion_engine = ingestion
    SentinelWebHandler.health_checker = health
    SentinelWebHandler.quota_monitor = quota
    SentinelWebHandler.supply_learner = supply

    if config.ensure_console_password():
        print("\n" + "=" * 68)
        print("  NEW SENTINEL CONSOLE PASSWORD (saved in sentinel/config.json):")
        print(f"      {config.console_password}")
        print("  Write it down. You can change it in config.json -> console_password")
        print("=" * 68 + "\n")

    try:
        httpd = ThreadingHTTPServer(("127.0.0.1", port), SentinelWebHandler)
    except OSError:
        port = port + 1
        httpd = ThreadingHTTPServer(("127.0.0.1", port), SentinelWebHandler)
    config.web_port = port

    t = threading.Thread(target=httpd.serve_forever, daemon=True)
    t.start()
    return httpd, port
