"""
BISHE Super AI — real supply use learned from empty-for-full exchanges.

Every few hours (laptop on):
  1. Copies the app's stock records (the app keeps only the latest 120) and
     shower records into a local database, so the history grows past that limit.
  2. Copies newly finished bookings (cars and carpets) into the same database.
Once a day:
  3. Compares, item by item, what was really used up (empties returned for
     full ones + daily consumption records) with what the Admin's recipes expect
     for the work finished in the same days, and suggests corrected amounts.
  4. If "supply_write_back" is true in sentinel/config.json, saves the result
     as the app setting 'app_config_supply_real_use'. The Admin sees it in
     "Supplies used per service" and decides with "Use real".

Reads are small and incremental. It never changes bookings, stock or recipes.
"""

import json
import os
import sqlite3
import urllib.parse
from contextlib import contextmanager
from datetime import datetime, timedelta, timezone

from sentinel.core.station_time import STATION_TZ, now_local, parse_ts

WINDOW_DAYS = 56          # compare the last 8 weeks
MIN_DAYS = 21             # at least 3 weeks of history before suggesting
MIN_EXCHANGES = 3         # at least 3 empties returned for an item
USED_TYPES = ("emptyExchangeConsumption", "dailyConsumption")
REAL_USE_KEY = "app_config_supply_real_use"

# --- Starting estimates (same as the app: lib/features/inventory/domain/models/supply_recipe.dart) ---
DEFAULT_SERVICES = {
    "srv_body_wash": {"CS-009": 0.05, "CS-013": 0.06, "CS-016": 0.005},
    "srv_tire_clean": {"CS-004": 0.045, "CS-012": 0.003},
    "srv_window_polish": {"NEW-GLASS": 0.03, "CS-013": 0.02},
    "srv_machine_polish": {"CS-001": 0.10, "CS-002": 0.15, "CS-007": 0.03},
    "srv_scratch_removal": {"CS-011": 0.03, "CS-002": 0.05, "CS-007": 0.02},
    "srv_water_spot": {"CS-005": 0.10, "CS-013": 0.02},
    "srv_int_vacuum": {"CS-013": 0.02},
    "srv_seats_out": {"CS-010B": 0.5, "CS-013": 0.04},
    "srv_roof_cleaning": {"CS-010B": 0.2, "CS-013": 0.02},
    "srv_dashboard_detailing": {"CS-003": 0.04, "CS-010A": 0.08, "CS-006": 0.05},
    "srv_door_panel": {"CS-010B": 0.1, "CS-010A": 0.03},
    "srv_engine_shampoo": {"CS-009": 0.03, "CS-012": 0.003},
    "srv_engine_chemical": {"CS-010C": 0.15, "CS-003": 0.02, "CS-012": 0.003},
    "srv_headlight_restoration": {"CS-008": 0.2},
    "srv_plastic_trim": {"NEW-TRIM": 0.05, "CS-013": 0.01},
}
DEFAULT_OTHER = {
    "carpet_a": {"NEW-CARPET": 0.015, "CS-012": 0.002},
    "carpet_b": {"NEW-CARPET": 0.03, "CS-012": 0.004, "CS-010B": 0.02},
    "shower": {"CS-018": 1.0},
}
DIAMOND_SERVICE = "srv_diamond_detailing"
INTERIOR = ["srv_int_vacuum", "srv_seats_out", "srv_roof_cleaning", "srv_dashboard_detailing", "srv_door_panel"]
PACKAGE_SERVICES = {
    "pkg_silver": ["srv_body_wash", "srv_tire_clean"],
    "pkg_gold": ["srv_body_wash", "srv_tire_clean", "srv_machine_polish", "srv_window_polish"],
    "pkg_engine_chem": ["srv_body_wash", "srv_tire_clean", "srv_engine_chemical"],
    "pkg_plat_interior": INTERIOR,
    "pkg_plat_ext_a": ["srv_body_wash", "srv_tire_clean", "srv_machine_polish", "srv_water_spot"],
    "pkg_plat_ext_b": ["srv_body_wash", "srv_tire_clean", "srv_machine_polish", "srv_water_spot", "srv_plastic_trim"],
    "pkg_plat_ext_c": ["srv_body_wash", "srv_tire_clean", "srv_machine_polish", "srv_water_spot", "srv_plastic_trim",
                       "srv_headlight_restoration", "srv_window_polish"],
    "pkg_diamond_a": INTERIOR + ["srv_body_wash", "srv_tire_clean", "srv_machine_polish", "srv_water_spot"],
    "pkg_diamond_b": INTERIOR + ["srv_body_wash", "srv_tire_clean", "srv_machine_polish", "srv_water_spot",
                                 "srv_plastic_trim"],
    "pkg_diamond_full": INTERIOR + ["srv_body_wash", "srv_tire_clean", "srv_machine_polish", "srv_water_spot",
                                    "srv_plastic_trim", "srv_headlight_restoration", "srv_window_polish"],
}
PACKAGE_EXTRAS = {k: {"NEW-CLAY": 0.25} for k in
                  ("pkg_plat_ext_a", "pkg_plat_ext_b", "pkg_plat_ext_c", "pkg_diamond_a", "pkg_diamond_b",
                   "pkg_diamond_full")}
PACKAGE_ID_SUFFIX = {
    "0101": "pkg_silver", "0102": "pkg_gold", "0103": "pkg_plat_interior", "0104": "pkg_plat_ext_a",
    "0105": "pkg_plat_ext_b", "0106": "pkg_plat_ext_c", "0107": "pkg_diamond_a", "0108": "pkg_diamond_b",
    "0109": "pkg_diamond_full", "0110": "pkg_engine_chem",
}
SERVICE_NAMES = {
    "body hand wash with shampoo & fiber towel": "srv_body_wash",
    "tire cleaning & tire black finish": "srv_tire_clean",
    "window polish & cleaning": "srv_window_polish",
    "machine body polish": "srv_machine_polish",
    "scratch / minor scratch removal": "srv_scratch_removal",
    "water spot chemical removal": "srv_water_spot",
    "interior vacuum: floor & seat cleaning": "srv_int_vacuum",
    "seat & floor carpet removed & washed": "srv_seats_out",
    "roof headliner deep cleaning": "srv_roof_cleaning",
    "dashboard detailing: cream & airfresh": "srv_dashboard_detailing",
    "door panel deep cleaning": "srv_door_panel",
    "engine cleaning: shampoo": "srv_engine_shampoo",
    "engine bay chemical degreasing: deep clean, rinse & dry": "srv_engine_chemical",
    "headlight restoration": "srv_headlight_restoration",
    "plastic trim restoration": "srv_plastic_trim",
    "diamond - interior & exterior detailing (1 day)": DIAMOND_SERVICE,
}
PLACEHOLDER_MATCH = {
    "NEW-GLASS": "glass cleaner", "NEW-TRIM": "trim restorer", "NEW-CLAY": "clay bar", "NEW-CARPET": "carpet shampoo",
}
BOOKING_META_PREFIX = "[BOOKING_META:"
PLACEHOLDER_NAMES = {
    "NEW-GLASS": "Glass Cleaner (not in stock yet)", "NEW-TRIM": "Plastic Trim Restorer (not in stock yet)",
    "NEW-CLAY": "Clay Bar (not in stock yet)", "NEW-CARPET": "Carpet Shampoo (not in stock yet)",
}


def _add(out: dict, recipe: dict, times: float = 1.0):
    for k, v in recipe.items():
        out[k] = out.get(k, 0.0) + float(v) * times


class RecipeBook:
    def __init__(self, saved: dict | None = None):
        saved = saved or {}
        self.services = {k: dict(v) for k, v in DEFAULT_SERVICES.items()}
        self.other = {k: dict(v) for k, v in DEFAULT_OTHER.items()}
        for src, dst in ((saved.get("services"), self.services), (saved.get("other"), self.other)):
            if isinstance(src, dict):
                for k, v in src.items():
                    if isinstance(v, dict):
                        dst[str(k)] = {str(i): float(a) for i, a in v.items() if isinstance(a, (int, float))}
        self.factors = {
            "automobile": 1.0,
            "minibus": float(saved.get("minibusFactor") or 1.6),
            "truck": float(saved.get("truckFactor") or 2.2),
        }

    def service(self, sid: str) -> dict:
        if sid == DIAMOND_SERVICE:
            out = {}
            for s in DEFAULT_SERVICES:
                _add(out, self.services.get(s, {}))
            return out
        return self.services.get(sid, {})

    def package(self, key: str) -> dict:
        out = {}
        for s in PACKAGE_SERVICES.get(key, []):
            _add(out, self.service(s))
        _add(out, PACKAGE_EXTRAS.get(key, {}))
        return out


def package_key(package_id) -> str | None:
    pid = str(package_id or "")
    for suffix, key in PACKAGE_ID_SUFFIX.items():
        if pid.endswith(suffix):
            return key
    return None


def services_from_location(raw) -> list[str]:
    """The app saves ticked checklist services as 'Services: a, b' in delivery_location."""
    if not raw:
        return []
    s = str(raw)
    idx = s.find(BOOKING_META_PREFIX)
    if idx != -1:
        s = s[:idx]
    s = s.strip()
    if not s.startswith("Services: "):
        return []
    return [x.strip() for x in s[len("Services: "):].split(", ") if x.strip()]


def car_kind(car_type) -> str:
    c = str(car_type or "").lower()
    if "truck" in c:
        return "truck"
    if "minibus" in c or "large" in c:
        return "minibus"
    return "automobile"


class SupplyLearner:
    def __init__(self, fetch, write=None, db_path: str | None = None, write_back: bool = False, now=now_local,
                 project_url: str = ""):
        """fetch(endpoint) -> parsed JSON or None; write(key, payload_text) -> bool."""
        self.fetch = fetch
        self.write = write
        self.write_back = write_back
        self.now = now
        if not db_path:
            d = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data")
            os.makedirs(d, exist_ok=True)
            db_path = SupplyLearner.history_path(project_url, d)
        self.db_path = db_path
        self.last_result: dict | None = None
        self._init_db()

    @staticmethod
    def history_path(project_url: str, data_dir: str) -> str:
        """One history file per Supabase project, so TEST and live records never mix."""
        ref = urllib.parse.urlparse(project_url).hostname or "default"
        ref = ref.split(".")[0] or "default"
        return os.path.join(data_dir, f"bishe_supply_history_{ref}.db")

    # ---------- local storage ----------
    @contextmanager
    def _conn(self):
        """Opens the local database, commits on success and always closes it
        (Windows cannot move or delete a file that is still open)."""
        c = sqlite3.connect(self.db_path)
        c.row_factory = sqlite3.Row
        try:
            with c:
                yield c
        finally:
            c.close()

    def _init_db(self):
        with self._conn() as c:
            c.execute("""CREATE TABLE IF NOT EXISTS stock_tx (
                id TEXT PRIMARY KEY, at TEXT NOT NULL, item_id TEXT NOT NULL, item_name TEXT,
                type TEXT NOT NULL, quantity REAL NOT NULL, unit TEXT)""")
            c.execute("""CREATE TABLE IF NOT EXISTS finished_jobs (
                id TEXT PRIMARY KEY, completed_at TEXT NOT NULL, car_type TEXT, package_id TEXT,
                is_carpet INTEGER, carpet_type TEXT, carpet_area REAL, services TEXT)""")
            c.execute("""CREATE TABLE IF NOT EXISTS showers (
                id TEXT PRIMARY KEY, at TEXT NOT NULL, users INTEGER NOT NULL)""")
            c.execute("""CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY, value TEXT)""")

    def _meta(self, key, value=None):
        with self._conn() as c:
            if value is None:
                row = c.execute("SELECT value FROM meta WHERE key=?", (key,)).fetchone()
                return row["value"] if row else None
            c.execute("INSERT OR REPLACE INTO meta(key, value) VALUES(?, ?)", (key, str(value)))
            return value

    def _setting(self, key):
        data = self.fetch(f"staff_credentials?username=eq.{key}&select=full_name")
        if isinstance(data, list) and data:
            raw = data[0].get("full_name") or ""
            try:
                return json.loads(raw)
            except Exception:
                return None
        return None

    # ---------- collecting ----------
    def collect_once(self) -> dict:
        added = {"stock": 0, "undone": 0, "jobs": 0, "showers": 0}
        # Store movements table (one row each; an undo is a row pointing at the movement it
        # cancels). Only the rows added since the last read. Older apps: the settings list.
        mark = self._meta("movements_since")
        q = ("&created_at=gt." + urllib.parse.quote(mark, safe="")) if mark else ""
        moves = self.fetch("stock_movements?select=id,moved_at,item_id,item_name,type,quantity,unit,reverses_id,created_at"
                           f"{q}&order=created_at.asc&limit=5000")
        txs = None if isinstance(moves, list) else self._setting("app_config_stock_transactions")
        if isinstance(moves, list):
            with self._conn() as c:
                for t in moves:
                    if not isinstance(t, dict) or not t.get("id"):
                        continue
                    if t.get("created_at"):
                        mark = t["created_at"]
                    if t.get("reverses_id"):
                        cur = c.execute("DELETE FROM stock_tx WHERE id=?", (str(t["reverses_id"]),))
                        added["undone"] += cur.rowcount
                        continue
                    at = parse_ts(t.get("moved_at"))
                    if not at:
                        continue
                    cur = c.execute(
                        "INSERT OR IGNORE INTO stock_tx(id, at, item_id, item_name, type, quantity, unit) VALUES(?,?,?,?,?,?,?)",
                        (str(t["id"]), at.astimezone(timezone.utc).isoformat(), str(t.get("item_id") or ""),
                         t.get("item_name"), str(t.get("type") or ""), float(t.get("quantity") or 0), t.get("unit")))
                    added["stock"] += cur.rowcount
            if mark:
                self._meta("movements_since", mark)
        if isinstance(txs, list):
            seen, oldest = set(), None
            with self._conn() as c:
                for t in txs:
                    if not isinstance(t, dict) or not t.get("id") or not t.get("date"):
                        continue
                    at = parse_ts(t["date"])
                    if not at:
                        continue
                    seen.add(str(t["id"]))
                    oldest = at if oldest is None or at < oldest else oldest
                    cur = c.execute(
                        "INSERT OR IGNORE INTO stock_tx(id, at, item_id, item_name, type, quantity, unit) VALUES(?,?,?,?,?,?,?)",
                        (str(t["id"]), at.astimezone(timezone.utc).isoformat(), str(t.get("itemId") or ""),
                         t.get("itemName"), str(t.get("type") or ""), float(t.get("quantity") or 0), t.get("unit")))
                    added["stock"] += cur.rowcount
                # An exchange undone in the app disappears from its list: drop it here too.
                if oldest is not None and len(txs) > 0:
                    rows = c.execute("SELECT id FROM stock_tx WHERE at >= ?",
                                     (oldest.astimezone(timezone.utc).isoformat(),)).fetchall()
                    for r in rows:
                        if r["id"] not in seen:
                            c.execute("DELETE FROM stock_tx WHERE id=?", (r["id"],))
                            added["undone"] += 1

        # Showers: their own table (since Dec 2026); older apps kept them in the settings list.
        sh_since = urllib.parse.quote((self.now() - timedelta(days=WINDOW_DAYS)).astimezone(timezone.utc)
                                      .strftime("%Y-%m-%dT%H:%M:%SZ"), safe="")
        sh_rows = self.fetch(f"shower_records?select=id,recorded_at,user_count&recorded_at=gte.{sh_since}&limit=5000")
        if isinstance(sh_rows, list):
            with self._conn() as c:
                for r in sh_rows:
                    at = parse_ts(r.get("recorded_at")) if isinstance(r, dict) else None
                    if not at or not r.get("id"):
                        continue
                    cur = c.execute("INSERT OR IGNORE INTO showers(id, at, users) VALUES(?,?,?)",
                                    (str(r["id"]), at.astimezone(timezone.utc).isoformat(), int(r.get("user_count") or 1)))
                    added["showers"] += cur.rowcount
        showers = None if isinstance(sh_rows, list) else self._setting("app_config_shower_records")
        if isinstance(showers, list):
            with self._conn() as c:
                for s in showers:
                    at = parse_ts(s.get("recordedAt")) if isinstance(s, dict) else None
                    if not at or not s.get("id"):
                        continue
                    cur = c.execute("INSERT OR IGNORE INTO showers(id, at, users) VALUES(?,?,?)",
                                    (str(s["id"]), at.astimezone(timezone.utc).isoformat(), int(s.get("userCount") or 1)))
                    added["showers"] += cur.rowcount

        since = self._meta("jobs_since")
        if since:
            since_dt = parse_ts(since) - timedelta(days=1)  # catch late edits
        else:
            since_dt = self.now() - timedelta(days=WINDOW_DAYS)
        since_q = urllib.parse.quote(since_dt.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), safe="")
        rows = self.fetch(
            "wash_bookings?select=id,car_type,package_id,is_carpet,carpet_type,carpet_area_sq_meters,"
            f"delivery_location,completed_at&status=eq.completed&completed_at=gte.{since_q}"
            "&order=completed_at.asc&limit=1000"
        )
        if isinstance(rows, list):
            latest = since
            with self._conn() as c:
                for b in rows:
                    at = parse_ts(b.get("completed_at"))
                    if not at or not b.get("id"):
                        continue
                    cur = c.execute(
                        "INSERT OR REPLACE INTO finished_jobs(id, completed_at, car_type, package_id, is_carpet, "
                        "carpet_type, carpet_area, services) VALUES(?,?,?,?,?,?,?,?)",
                        (str(b["id"]), at.astimezone(timezone.utc).isoformat(), b.get("car_type"),
                         str(b.get("package_id") or ""), 1 if b.get("is_carpet") else 0, b.get("carpet_type"),
                         float(b.get("carpet_area_sq_meters") or 0),
                         json.dumps(services_from_location(b.get("delivery_location")))))
                    added["jobs"] += 1 if cur.rowcount else 0
                    latest = at.isoformat()
            if latest:
                self._meta("jobs_since", latest)
        if self._meta("first_collected") is None:
            self._meta("first_collected", self.now().isoformat())
        return added

    # ---------- learning ----------
    def _resolver(self):
        """Placeholder ids → the real storeroom item once the Storekeeper adds one with that name.
        Also remembers item names and units for the console."""
        # Store items: their own table since 20261230 (used once it holds items); else the old settings list.
        items = None
        try:
            rows = self.fetch("consumables?select=id,name,unit,is_decommissioned&order=name.asc&limit=1000")
            if isinstance(rows, list) and rows:
                items = [{"id": r.get("id"), "name": r.get("name"), "unit": r.get("unit"),
                          "isDecommissioned": r.get("is_decommissioned")} for r in rows]
        except Exception:
            items = None
        if items is None:
            items = self._setting("app_config_consumables")
        self._names = {k: (v, "") for k, v in PLACEHOLDER_NAMES.items()}
        if isinstance(items, list):
            for it in items:
                if isinstance(it, dict) and it.get("id"):
                    self._names[str(it["id"])] = (str(it.get("name") or it["id"]), str(it.get("unit") or ""))
        mapping = {}
        if isinstance(items, list):
            for ph, word in PLACEHOLDER_MATCH.items():
                for it in items:
                    if isinstance(it, dict) and not it.get("isDecommissioned") and word in str(it.get("name", "")).lower():
                        mapping[ph] = str(it.get("id"))
                        break
        return lambda i: mapping.get(i, i)

    def compute(self) -> dict:
        now = self.now()
        start = now - timedelta(days=WINDOW_DAYS)
        first = parse_ts(self._meta("first_collected")) or now
        stock_start = max(start, first)
        days = max(0, (now - stock_start).days)
        start_q = stock_start.astimezone(timezone.utc).isoformat()

        book = RecipeBook(self._setting("app_config_supply_recipes"))
        resolve = self._resolver()
        expected, cars, carpet_m2, users = {}, 0, 0.0, 0
        with self._conn() as c:
            jobs = c.execute("SELECT * FROM finished_jobs WHERE completed_at >= ?", (start_q,)).fetchall()
            sh = c.execute("SELECT users FROM showers WHERE at >= ?", (start_q,)).fetchall()
            tx = c.execute("SELECT item_id, quantity FROM stock_tx WHERE at >= ? AND type IN (?, ?)",
                           (start_q, *USED_TYPES)).fetchall()
        for j in jobs:
            use = {}
            if j["is_carpet"]:
                _add(use, book.other.get("carpet_b" if j["carpet_type"] == "type_b" else "carpet_a", {}),
                     float(j["carpet_area"] or 0))
                carpet_m2 += float(j["carpet_area"] or 0)
            else:
                cars += 1
                factor = book.factors[car_kind(j["car_type"])]
                names = json.loads(j["services"] or "[]")
                if names:
                    for n in names:
                        sid = SERVICE_NAMES.get(n.strip().lower())
                        if sid:
                            _add(use, book.service(sid), factor)
                else:
                    _add(use, book.package(package_key(j["package_id"]) or ""), factor)
            for k, v in use.items():
                rk = resolve(k)
                expected[rk] = expected.get(rk, 0.0) + v
        for s in sh:
            users += int(s["users"])
            for k, v in book.other.get("shower", {}).items():
                rk = resolve(k)
                expected[rk] = expected.get(rk, 0.0) + v * int(s["users"])
        used, counts = {}, {}
        for t in tx:
            used[t["item_id"]] = used.get(t["item_id"], 0.0) + float(t["quantity"])
            counts[t["item_id"]] = counts.get(t["item_id"], 0) + 1

        items = {}
        for item in set(expected) | set(used):
            e, u, n = expected.get(item, 0.0), used.get(item, 0.0), counts.get(item, 0)
            ready = days >= MIN_DAYS and n >= MIN_EXCHANGES and e > 0
            name, unit = getattr(self, "_names", {}).get(item, (item, ""))
            items[item] = {
                "name": name, "unit": unit,
                "used": round(u, 4), "expected": round(e, 4), "exchanges": n,
                "ratio": round(u / e, 4) if e > 0 else None, "ready": ready,
            }

        def suggest(recipe: dict) -> dict:
            out = {}
            for k, amount in recipe.items():
                info = items.get(resolve(k))
                if info and info["ready"] and info["ratio"] is not None:
                    out[k] = round(amount * info["ratio"], 4)
            return out

        suggestions = {}
        for sid in DEFAULT_SERVICES:
            s = suggest(book.services.get(sid, {}))
            if s:
                suggestions[sid] = s
        for oid in DEFAULT_OTHER:
            s = suggest(book.other.get(oid, {}))
            if s:
                suggestions[oid] = s

        result = {
            "v": 1,
            "computedAt": now.astimezone(timezone.utc).isoformat(),
            "windowStart": stock_start.astimezone(timezone.utc).isoformat(),
            "days": days,
            "cars": cars,
            "carpetSqMeters": round(carpet_m2, 2),
            "showerUsers": users,
            "minDays": MIN_DAYS,
            "minExchanges": MIN_EXCHANGES,
            "writeBack": bool(self.write_back),
            "items": items,
            "suggestions": suggestions,
        }
        with self._conn() as c:
            result["history"] = {
                "file": os.path.basename(self.db_path),
                "collectingSince": self._meta("first_collected"),
                "stockRecords": c.execute("SELECT COUNT(*) FROM stock_tx").fetchone()[0],
                "emptiesReturned": c.execute("SELECT COUNT(*) FROM stock_tx WHERE type IN (?, ?)", USED_TYPES).fetchone()[0],
                "finishedJobs": c.execute("SELECT COUNT(*) FROM finished_jobs").fetchone()[0],
                "showerRecords": c.execute("SELECT COUNT(*) FROM showers").fetchone()[0],
            }
        self.last_result = result
        return result

    def run_daily(self, force: bool = False) -> dict | None:
        """Collect, and once a day compute and (if allowed) save the result for the app."""
        self.collect_once()
        last = parse_ts(self._meta("last_computed"))
        if not force and last and self.now() - last < timedelta(hours=20):
            return None
        result = self.compute()
        self._meta("last_computed", self.now().isoformat())
        if self.write_back and self.write:
            ok = self.write(REAL_USE_KEY, json.dumps(result, separators=(",", ":")))
            result["savedToApp"] = bool(ok)
        else:
            result["savedToApp"] = False
        return result


def make_writer(config):
    """Saves one app setting row (same store the app uses). Needs the service key in config.json."""
    import urllib.request

    key = config.supabase_service_role_key
    if not key:
        return None
    base = config.supabase_url.rstrip("/") + "/rest/v1/"
    headers = {"apikey": key, "Authorization": f"Bearer {key}", "Content-Type": "application/json",
               "Prefer": "return=minimal"}

    def call(method, endpoint, body=None):
        data = json.dumps(body).encode("utf-8") if body is not None else None
        req = urllib.request.Request(base + endpoint, data=data, headers=headers, method=method)
        with urllib.request.urlopen(req, timeout=15) as r:
            raw = r.read()
            return json.loads(raw.decode("utf-8")) if raw else None

    def write(setting_key: str, payload: str) -> bool:
        try:
            existing = call("GET", f"staff_credentials?username=eq.{setting_key}&select=id")
            if isinstance(existing, list) and existing:
                call("PATCH", f"staff_credentials?username=eq.{setting_key}", {"full_name": payload, "is_active": True})
            else:
                call("POST", "staff_credentials", {"username": setting_key, "pin_hash": "system_config",
                                                   "role": "admin", "full_name": payload, "is_active": True})
            return True
        except Exception as e:
            print(f"[Sentinel Supply] Could not save real use to the app: {e}")
            return False

    return write
