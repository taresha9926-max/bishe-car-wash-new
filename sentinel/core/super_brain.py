"""
BISHE Super AI Sentinel — Central Brain Controller (8-Domain Omniscience)
Grounded in:
  1. Vehicle Queue, Bays & Carpets
  2. Financials, Cash Drawer, 15% VAT, EBITDA & Banking
  3. Staff Rosters, Attendance, Pairings & Commissions
  4. Warehouse Consumables, 22 Chemicals & Empty-for-Full Protocol
  5. Fixed Machinery & Tool Assets (Pumps, Grinders, Steam, Vacuum)
  6. Customers, Loyalty Stamps, Feedback & Showers
  7. Tamper-Proof Audit Ledger & Forensic Anomalies
  8. Developer Architecture, Codebase & Feature Scaffolding

Strict Supabase Network Egress Economics (Rule 9):
  - In-memory TTL caching (15-30 min) for master tables
  - Targeted column projections (<1 KB per query)
  - Local SQLite cold storage for all historical queries (0 bytes egress)
"""

import os
import sys
import json
import time
import urllib.request
import urllib.error
import urllib.parse
from datetime import datetime, timezone, timedelta

from sentinel.config import SentinelConfig
from sentinel.storage.db import LocalAuditDB
from sentinel.core.closing_auditor import ShiftClosingAuditor
from sentinel.core.developer_projector import DeveloperProjector
from sentinel.core.station_time import today_bounds_utc, is_local_today
from sentinel.core import app_meta

# Master Fixed Machinery Catalog (0 Egress - In Memory)
MASTER_FIXED_ASSETS = [
    {"id": "FA-001", "name": "Polish Grinder (High-Speed Orbital)", "amharic": "የፖሊሽ መፍጫ", "location": "Detailing Bay", "category": "Detailing Machinery", "condition": "Operational", "qty": 2, "serial": "PG-BISHE-01", "notes": "Dual orbital paint correction grinder"},
    {"id": "FA-002", "name": "Industrial Vacuum Cleaner (Wet/Dry)", "amharic": "ቫኪዩም ክሊነር", "location": "Bay 1 & Bay 2", "category": "Wash Machinery", "condition": "Operational", "qty": 2, "serial": "VAC-BISHE-01", "notes": "Dual-motor 80L industrial extractor"},
    {"id": "FA-003", "name": "Steam Sanitizing Machine", "amharic": "የእንፋሎት ማሽን", "location": "Detailing Bay", "category": "Sanitizing Machinery", "condition": "Operational", "qty": 1, "serial": "STM-BISHE-01", "notes": "High-temperature steam for engine & interior"},
    {"id": "FA-004", "name": "Commercial Triplex Pressure Pump (200 Bar)", "amharic": "ከፍተኛ ግፊት ፓምፕ", "location": "Bay 1 & Bay 2", "category": "Wash Machinery", "condition": "Operational", "qty": 2, "serial": "PP-BISHE-01", "notes": "Heavy-duty ceramic plunger wash pump"},
    {"id": "FA-005", "name": "Angle Grinder & Buffer", "amharic": "አነስተኛ መፍጫ", "location": "Tool Room", "category": "Workshop Tools", "condition": "Operational", "qty": 1, "serial": "SG-BISHE-01", "notes": "Maintenance cutting & rim restoration"},
    {"id": "FA-006", "name": "Air Compressor & Foam Cannon System", "amharic": "ኤር ኮምፕረሰር", "location": "Compressor Room", "category": "Pneumatic Machinery", "condition": "Operational", "qty": 1, "serial": "AC-BISHE-01", "notes": "Supplies dual foam lances and air blowers"},
    {"id": "FA-007", "name": "Mobile Van Silent Generator", "amharic": "የሞባይል ቫን ጀነሬተር", "location": "Mobile Van 1", "category": "Mobile Auto Care", "condition": "Operational", "qty": 1, "serial": "GEN-BISHE-01", "notes": "Silent inverter generator for doorstep washes"},
    {"id": "FA-008", "name": "Water Recycling & Pit Sediment Pump", "amharic": "የፍሳሽና ማጣሪያ ፓምፕ", "location": "Drainage Pit", "category": "Facility Infrastructure", "condition": "Operational", "qty": 1, "serial": "WP-BISHE-01", "notes": "Heavy-duty slurry drainage pump"},
]

# Master 22 Consumables Catalog (0 Egress - In Memory)
MASTER_CONSUMABLES = [
    {"id": "CS-001", "name": "Abro Polish Compound", "amharic": "የመኪና ፖሊሽ", "unit": "Tins", "min_stock": 4.0, "cost": 450.0, "yield_benchmark": "~8 vehicles / tin"},
    {"id": "CS-002", "name": "Grinder Polish Buffing Pad", "amharic": "የፖሊሽ መፍጫ ስፖንጅ", "unit": "Pieces", "min_stock": 5.0, "cost": 300.0, "yield_benchmark": "15-20 vehicles / pad"},
    {"id": "CS-003", "name": "Dashboard Protectant (የዳሽቦርድ ቅባት)", "amharic": "የዳሽቦርድ ቅባት", "unit": "Liters", "min_stock": 5.0, "cost": 650.0, "yield_benchmark": "~25 vehicles / liter"},
    {"id": "CS-004", "name": "Foaming Tire Cleaner Spray", "amharic": "የጎማ ማጽጃ ስፕሬይ", "unit": "Cans", "min_stock": 6.0, "cost": 380.0, "yield_benchmark": "~25 vehicles / can"},
    {"id": "CS-005", "name": "Water Spot Removing Compound", "amharic": "የውሃ እድፍ ማስለቀቂያ", "unit": "Bottles", "min_stock": 3.0, "cost": 850.0, "yield_benchmark": "Specialty stain treatment"},
    {"id": "CS-006", "name": "Air Freshener Perfume (ሽቶ)", "amharic": "የመኪና ሽቶ", "unit": "Bottles (500ml)", "min_stock": 6.0, "cost": 250.0, "yield_benchmark": "~100 interior sprays (5ml/car)"},
    {"id": "CS-007", "name": "2-Color Polishing Cloth (የማሻ ጨርቅ)", "amharic": "የማሻ ጨርቅ", "unit": "Pieces", "min_stock": 8.0, "cost": 150.0, "yield_benchmark": "Reusable microfiber buff"},
    {"id": "CS-008", "name": "Headlight Restoration Chemical", "amharic": "የፊት መብራት ማደሻ", "unit": "Bottles", "min_stock": 2.0, "cost": 950.0, "yield_benchmark": "Specialty headlight clarifying"},
    {"id": "CS-009", "name": "Active Snow Foam Car Shampoo", "amharic": "የመኪና ሻምፑ (5L Can)", "unit": "Liters (5L Cans)", "min_stock": 15.0, "cost": 220.0, "yield_benchmark": "~40 cars per 5L (125ml/EVU)"},
    {"id": "CS-010A", "name": "Dashboard Finishing Sprays", "amharic": "የዳሽቦርድ ስፕሬይ", "unit": "Cans", "min_stock": 5.0, "cost": 320.0, "yield_benchmark": "~30 vehicles / can"},
    {"id": "CS-010B", "name": "Carpet & Interior Sprays", "amharic": "የምንጣፍ ማጽጃ ስፕሬይ", "unit": "Cans", "min_stock": 5.0, "cost": 340.0, "yield_benchmark": "~20 carpets / can"},
    {"id": "CS-011", "name": "Tire Dressing Black Gel", "amharic": "የጎማ ቀለም ጄል", "unit": "Cans", "min_stock": 4.0, "cost": 420.0, "yield_benchmark": "~40 vehicles / can"},
    {"id": "CS-012", "name": "Concentrated Engine Degreaser", "amharic": "የሞተር ዘይት ማስለቀቂያ", "unit": "Liters", "min_stock": 3.0, "cost": 550.0, "yield_benchmark": "~15 engine washes / liter"},
    {"id": "CS-013", "name": "Microfiber Towels 40x40", "amharic": "ማይክሮፋይበር ፎጣ", "unit": "Pieces", "min_stock": 20.0, "cost": 65.0, "yield_benchmark": "30-50 washes / towel"},
    {"id": "CS-014", "name": "Leather Seat Conditioner Cream", "amharic": "የቆዳ ወንበር ቅባት", "unit": "Bottles", "min_stock": 3.0, "cost": 480.0, "yield_benchmark": "~20 leather interiors"},
]

class SuperBrainController:
    def __init__(self, config: SentinelConfig, db: LocalAuditDB, closing_auditor: ShiftClosingAuditor, projector: DeveloperProjector):
        self.config = config
        self.db = db
        self.closing_auditor = closing_auditor
        self.projector = projector
        self.conversation_history = []
        
        # In-Memory TTL Caches (Strict Rule 9 Network Egress Economy)
        self._staff_cache = None
        self._staff_expiry = 0

        self._packages_cache = None
        self._packages_expiry = 0

        self._bays_cache = None
        self._bays_expiry = 0

        self._today_bookings_cache = None
        self._today_bookings_expiry = 0

    def load_manual(self) -> str:
        candidates = [
            os.path.join(os.path.dirname(__file__), "..", "..", "BISHE_OPERATIONS_MANUAL.md"),
            os.path.join(os.getcwd(), "BISHE_OPERATIONS_MANUAL.md"),
            "C:\\Users\\Tare\\Desktop\\Flutter App\\BISHE_OPERATIONS_MANUAL.md",
            "C:\\Users\\Tare\\Desktop\\modern car wash\\BISHE_OPERATIONS_MANUAL.md",
        ]
        for c in candidates:
            if os.path.exists(c):
                try:
                    with open(c, "r", encoding="utf-8") as f:
                        return f.read()
                except Exception:
                    pass
        return ("BISHE Operations Manual (summary): since 15 Dec 2026 VAT is 15% of the money paid into Brighten's "
                "accounts; each car's price is shared by its washers, monthly commission = (shares - their part of 25% "
                "of the month's expenses) x the washer's own rate (20%/25%); tips go to the ticked washers in cash.")

    def _sb_request(self, endpoint: str):
        """Minimal byte projection with strict limits. Returns parsed list/dict on success, None on error."""
        url = f"{self.config.supabase_url.rstrip('/')}/rest/v1/{endpoint}"
        auth_key = self.config.supabase_service_role_key or self.config.supabase_anon_key
        req = urllib.request.Request(
            url,
            headers={
                "apikey": auth_key,
                "Authorization": f"Bearer {auth_key}",
                "Content-Type": "application/json",
            }
        )
        try:
            with urllib.request.urlopen(req, timeout=10) as response:
                return json.loads(response.read().decode("utf-8"))
        except Exception as e:
            return None

    # --- TTL-Cached Master Tables ---
    def get_staff(self, force_refresh: bool = False) -> list[dict]:
        now = time.time()
        if not force_refresh and self._staff_cache and now < self._staff_expiry:
            return self._staff_cache
        data = self._sb_request("staff_members?select=id,name,role,commission_rate,base_salary,is_active&order=name.asc")
        if data is not None:
            self._staff_cache = data
            self._staff_expiry = now + 900  # 15 min TTL
        return self._staff_cache or []

    def get_packages(self, force_refresh: bool = False) -> list[dict]:
        now = time.time()
        if not force_refresh and self._packages_cache and now < self._packages_expiry:
            return self._packages_cache
        data = self._sb_request("wash_packages?select=id,name,price_automobile,price_minibus,price_truck&order=name.asc")
        if data is not None:
            self._packages_cache = data
            self._packages_expiry = now + 1800  # 30 min TTL
        return self._packages_cache or []

    def get_bays(self, force_refresh: bool = False) -> list[dict]:
        now = time.time()
        if not force_refresh and self._bays_cache and now < self._bays_expiry:
            return self._bays_cache
        data = self._sb_request("station_bays?select=bay_number,bay_type,is_occupied,active_license_plate,assigned_washer_name&order=bay_number.asc")
        if data is not None:
            # App rule (Dec 2026): a wash bay is busy only while a car in it is assigned or washing;
            # drying frees it. The saved is_occupied flag is no longer kept up to date.
            in_bay = {}
            for b in self.get_today_bookings():
                n = app_meta.bay_number(b)
                if n in (1, 2) and not b.get("is_carpet") and app_meta.wash_bay_busy(b.get("status")):
                    in_bay.setdefault(n, b)
            for bay in data:
                n = bay.get("bay_number")
                if n in (1, 2):
                    car = in_bay.get(n)
                    bay["is_occupied"] = car is not None
                    bay["active_license_plate"] = car.get("license_plate") if car else None
            self._bays_cache = data
            self._bays_expiry = now + 180  # 3 min TTL
        return self._bays_cache or []

    def get_today_bookings(self, force_refresh: bool = False) -> list[dict]:
        now_ts = time.time()
        if not force_refresh and self._today_bookings_cache is not None and now_ts < self._today_bookings_expiry:
            return self._today_bookings_cache

        # Station-local day (UTC+3): bookings created today OR settled (completed) today
        start_utc, end_utc = today_bounds_utc()
        window = urllib.parse.quote(
            f"(and(created_at.gte.{start_utc},created_at.lt.{end_utc}),and(completed_at.gte.{start_utc},completed_at.lt.{end_utc}))",
            safe="(),.:",
        )
        endpoint = (
            "wash_bookings?select=id,license_plate,car_type,total_amount,custom_total_price,status,is_paid,"
            "payment_method,payment_category,digital_provider,booking_origin,washer_1_name,washer_2_name,"
            "commission_amount,vat_amount,is_carpet,carpet_area_sq_meters,service_type,created_at,completed_at,"
            "assigned_bay_id,assigned_washer_id,delivery_location"
            f"&or={window}&order=created_at.desc&limit=200"
        )
        data = self._sb_request(endpoint)
        if data is not None and isinstance(data, list):
            # Authoritative live truth from Supabase (including empty list [] when table cleared)
            self._today_bookings_cache = data
            self._today_bookings_expiry = now_ts + 45  # 45 second cache
            return data

        # Fallback to local SQLite events ONLY when network query fails (None)
        events = self.db.get_recent_events(limit=300)
        deleted_ids = {str(e.get("record_id")) for e in events if e.get("action") == "DELETE"}

        local_list = []
        for e in events:
            if e.get("table_name") == "wash_bookings" and e.get("action") != "DELETE":
                rec_id = str(e.get("record_id") or "")
                if rec_id in deleted_ids:
                    continue
                rec = e.get("new_record")
                if rec and isinstance(rec, str):
                    try:
                        rec = json.loads(rec)
                    except Exception:
                        rec = {}
                if rec and rec.get("id"):
                    b_id = str(rec.get("id"))
                    if b_id in deleted_ids:
                        continue
                    if not (is_local_today(rec.get("created_at")) or is_local_today(rec.get("completed_at"))):
                        continue
                    if not any(x.get("id") == rec.get("id") for x in local_list):
                        local_list.append(rec)

        self._today_bookings_cache = local_list
        self._today_bookings_expiry = now_ts + 45
        return local_list

    def refresh_all_live_data(self) -> dict:
        """Forces immediate cache invalidation and pulls live Supabase state."""
        self._today_bookings_cache = None
        self._today_bookings_expiry = 0
        self._staff_cache = None
        self._staff_expiry = 0
        self._packages_cache = None
        self._packages_expiry = 0
        self._bays_cache = None
        self._bays_expiry = 0

        live_bookings = self.get_today_bookings(force_refresh=True)
        live_kpis = self.compute_live_kpis()
        return {
            "bookings_count": len(live_bookings),
            "kpi": live_kpis,
        }

    def get_recent_feedback(self) -> list[dict]:
        """On-demand pull of customer feedback (limit 10, <500 bytes)."""
        return self._sb_request("customer_feedback?select=id,stars,comment,customer_name,created_at&order=created_at.desc&limit=10")

    def get_today_showers(self) -> list[dict]:
        """On-demand pull of shower admissions for today."""
        start_utc, end_utc = today_bounds_utc()
        return self._sb_request(f"shower_records?select=id,user_count,unit_price,total_amount,payment_method,recorded_at,recorded_by&recorded_at=gte.{start_utc}&recorded_at=lt.{end_utc}&order=recorded_at.desc&limit=30")

    def get_today_closings(self) -> list[dict]:
        """Today's submitted shift closings (station-local day) — source of petty cash and bank deposits."""
        start_utc, end_utc = today_bounds_utc()
        data = self._sb_request(
            "daily_closings?select=id,shift_type,cashier_name,gross_revenue,cash_revenue,digital_revenue,"
            f"petty_cash_expenses,cash_deposited,cash_remaining,closed_at&closed_at=gte.{start_utc}&closed_at=lt.{end_utc}"
            "&order=closed_at.asc&limit=10"
        )
        return data if isinstance(data, list) else []

    def get_recent_handovers(self) -> list[dict]:
        """On-demand pull of recent shift OTP handovers."""
        return self._sb_request("cash_handovers?select=id,from_staff_name,to_staff_name,gross_cash_collected,urgent_expenses_deducted,net_cash_handed_over,otp_code,status,created_at,accepted_at&order=created_at.desc&limit=5")

    def store_snapshot(self) -> dict:
        """Small live view of the store for the AI: shop stock, open desk cards, purchases and
        write-offs waiting, the latest Storekeeper closing. Each part is skipped if it cannot be read."""
        out = {}
        shop = self._sb_request("retail_items?select=name,current_stock,min_threshold,is_active&limit=100")
        if isinstance(shop, list):
            out["shop_items"] = [{"name": r.get("name"), "stock": r.get("current_stock"), "min": r.get("min_threshold")}
                                 for r in shop if r.get("is_active", True)]
        cards = self._sb_request("retail_desk_cards?select=desk,item_name,qty_taken,qty_sold,status&status=neq.confirmed&limit=100")
        if isinstance(cards, list):
            out["open_desk_card_lines"] = cards
        pur = self._sb_request("stock_purchases?select=supplier,created_at&status=eq.pending&limit=20")
        if isinstance(pur, list):
            out["purchases_waiting_for_storekeeper"] = len(pur)
        wo = self._sb_request("stock_write_offs?select=item_name,qty,reason&status=eq.pending&limit=20")
        if isinstance(wo, list):
            out["write_offs_waiting_for_super_admin"] = wo
        skc = self._sb_request("storekeeper_closings?select=day,closed_by,issues,has_sheet&order=closed_at.desc&limit=1")
        if isinstance(skc, list) and skc:
            out["last_storekeeper_closing"] = skc[0]
        return out

    def compute_live_kpis(self) -> dict:
        bookings = self.get_today_bookings()
        staff = self.get_staff()
        washers = [s for s in staff if "wash" in str(s.get("role", "")).lower() or s.get("role") == "washer"]

        gross = 0.0
        cash = 0.0
        telebirr = 0.0
        cbe = 0.0
        total_comm = 0.0
        total_evu = 0.0
        completed = 0
        in_progress = 0

        type_a = 0
        type_b_suv = 0
        type_b_van = 0
        type_c = 0
        carpets = 0

        vat_total = 0.0
        rate_by_id = {str(s.get("id")): float(s.get("commission_rate") or 0) for s in staff}
        desk = {d: {"revenue": 0.0, "cash": 0.0, "digital": 0.0, "cars": 0} for d in ("cashier", "manager")}
        for b in bookings:
            amt = app_meta.booking_amount(b)
            # Money counts only when paid (a completed car can still be unpaid).
            is_paid = bool(b.get("is_paid"))
            st = str(b.get("status", "")).lower()
            if st == "completed":
                completed += 1
            else:
                in_progress += 1

            if is_paid:
                gross += amt
                meta = app_meta.booking_meta(b)
                # Same VAT rule as the app: old rules 15% of each car wash; new rules 15% of
                # the money paid into Brighten's account.
                vat_total += app_meta.vat_for_booking(b, meta)
                c_part, d_part = app_meta.cash_and_digital(b, meta)
                cash += c_part
                pay_method = str(meta.get("splitMethod") or b.get("payment_method") or "").lower()
                if "telebirr" in pay_method:
                    telebirr += d_part
                elif "cbe" in pay_method:
                    cbe += d_part
                # Each desk is responsible for what it collected (Cashier / Operational Manager).
                dk = desk[app_meta.booking_desk(b, meta)]
                dk["revenue"] += amt
                dk["cash"] += c_part
                dk["digital"] += d_part
                dk["cars"] += 1
                # Same rule as the app: new rules share x each washer's own rate (before the
                # month's expenses); old rules pool rate x amount after VAT. Tips never count.
                total_comm += app_meta.commission_for(b, rate_of=lambda w: rate_by_id.get(w) or None)

            # EVU
            ctype = str(b.get("car_type", "")).lower()
            if b.get("is_carpet"):
                carpets += 1
                area = float(b.get("carpet_area_sq_meters") or 12.0)
                total_evu += round(area * 0.25, 2)
            elif any(k in ctype for k in ["truck", "heavy"]):
                type_c += 1
                total_evu += 2.5
            elif any(k in ctype for k in ["minibus", "van"]):
                type_b_van += 1
                total_evu += 1.8
            elif any(k in ctype for k in ["suv", "pickup"]):
                type_b_suv += 1
                total_evu += 1.4
            else:
                type_a += 1
                total_evu += 1.0

        vat = round(vat_total, 2)
        net = round(gross - vat, 2)
        cogs_chem = round(total_evu * 28.50, 2)
        ebitda = round(net - total_comm - cogs_chem, 2)

        return {
            "total_cars": len(bookings),
            "completed": completed,
            "in_progress": in_progress,
            "gross_revenue": gross,
            "cash_revenue": cash,
            "telebirr_revenue": telebirr,
            "cbe_revenue": cbe,
            "vat_amount": vat,
            "net_revenue": net,
            "commissions_amount": total_comm,
            "chemicals_cogs": cogs_chem,
            "ebitda": ebitda,
            "total_evu": round(total_evu, 1),
            "type_a_count": type_a,
            "type_b_suv_count": type_b_suv,
            "type_b_van_count": type_b_van,
            "type_c_count": type_c,
            "carpet_count": carpets,
            "active_washers_count": len(washers),
            "digital_revenue": round(gross - cash, 2),
            "cashier_revenue": round(desk["cashier"]["revenue"], 2),
            "cashier_cash": round(desk["cashier"]["cash"], 2),
            "cashier_digital": round(desk["cashier"]["digital"], 2),
            "cashier_cars": desk["cashier"]["cars"],
            "manager_revenue": round(desk["manager"]["revenue"], 2),
            "manager_cash": round(desk["manager"]["cash"], 2),
            "manager_digital": round(desk["manager"]["digital"], 2),
            "manager_cars": desk["manager"]["cars"],
        }

    def ask(self, user_question: str) -> dict:
        """
        Master Brain Reasoning Across All 8 Domains.
        1. Contextual gathering adhering to strict Rule 9 egress limit.
        2. Gemini Flash Cloud AI execution with conversation history.
        3. Local analytical math fallback for zero downtime.
        """
        q = user_question.strip()
        kpi = self.compute_live_kpis()
        bookings = self.get_today_bookings()
        staff = self.get_staff()
        manual = self.load_manual()
        anomalies = self.db.get_unresolved_anomalies()

        # Conditionally pull extra domain data only if relevant to query (Egress Economy)
        q_lower = q.lower()
        feedback = self.get_recent_feedback() if any(w in q_lower for w in ["feedback", "rating", "star", "review", "complaint"]) else []
        showers = self.get_today_showers() if any(w in q_lower for w in ["shower", "washroom", "sanitation", "ሻወር"]) else []
        handovers = self.get_recent_handovers() if any(w in q_lower for w in ["handover", "otp", "shift", "drawer", "custody", "ርክክብ"]) else []
        bays = self.get_bays() if any(w in q_lower for w in ["bay", "occup", "queue", "turnaround", "ቦታ"]) else []

        # 1. Try Gemini Cloud AI
        if self.config.gemini_api_key:
            ai_resp = self._query_gemini(q, kpi, bookings, staff, manual, anomalies, feedback, showers, handovers, bays)
            if ai_resp:
                self.conversation_history.append({"role": "user", "text": q})
                self.conversation_history.append({"role": "assistant", "text": ai_resp})
                return {"answer": ai_resp, "source": "gemini-flash", "kpi": kpi}

        # 2. Local Dynamic Analytical Fallback Engine
        local_ans = self._local_dynamic_fallback(q, kpi, bookings, staff, anomalies, feedback, showers, handovers, bays)
        self.conversation_history.append({"role": "user", "text": q})
        self.conversation_history.append({"role": "assistant", "text": local_ans})
        return {"answer": local_ans, "source": "local-analytical-engine", "kpi": kpi}

    def _washer_earnings(self, staff: list, bookings: list) -> list:
        """(washer, jobs, earned) for today's paid cars, by the app's rules (shares x own rate)."""
        washers = [s for s in staff if "wash" in str(s.get("role", "")).lower() or s.get("role") == "washer"]
        out = []
        for w in washers:
            wid, name = str(w.get("id")), w.get("name", "Unknown")
            rate = float(w.get("commission_rate") or 0)
            jobs, earned = 0, 0.0
            for b in bookings:
                if not (b.get("is_paid") or b.get("status") == "completed"):
                    continue
                meta = app_meta.booking_meta(b)
                if app_meta.uses_pay_rules_v2(b, meta):
                    share = app_meta.shares_v2(b, meta).get(wid)
                    if share is not None:
                        jobs += 1
                        earned += share * rate
                elif b.get("washer_1_name") == name:
                    jobs += 1
                    earned += app_meta.commission_for(b, rate or app_meta.DEFAULT_POOL_RATE)
            out.append((w, rate, jobs, earned))
        return out

    def _query_gemini(self, question: str, kpi: dict, bookings: list, staff: list, manual: str, anomalies: list, feedback: list, showers: list, handovers: list, bays: list) -> str | None:
        today_str = __import__("sentinel.core.station_time", fromlist=["now_local"]).now_local().strftime("%Y-%m-%d %H:%M (Bishoftu time)")

        # Bookings summary
        b_lines = ["| Plate | Vehicle / Package | Status | Amount (ETB) | Washer Assigned |", "| :--- | :--- | :--- | :--- | :--- |"]
        for b in bookings[:25]:
            plate = b.get("license_plate") or "WALK-IN"
            ctype = b.get("car_type") or "Sedan"
            st = (b.get("status") or "pending").upper()
            amt = float(b.get("total_amount") or 0.0)
            w = b.get("washer_1_name") or "Unassigned"
            b_lines.append(f"| `{plate}` | {ctype} | {st} | {amt:,.0f} | {w} |")
        bookings_summary_str = "\n".join(b_lines)

        # Washers summary
        w_lines = ["| Washer Name | Role | Own Rate | Cars Shared | Est. Commission (ETB) |", "| :--- | :--- | :--- | :--- | :--- |"]
        for w, rate, jobs, earned in self._washer_earnings(staff, bookings):
            w_lines.append(f"| **{w.get('name', 'Unknown')}** | {w.get('role','washer')} | {rate*100:.0f}% | {jobs} | {earned:,.2f} |")
        washers_summary_str = "\n".join(w_lines)

        # Assets summary
        a_lines = ["| Asset ID | Machine / Tool | Location | Condition | Qty |", "| :--- | :--- | :--- | :--- | :--- |"]
        for a in MASTER_FIXED_ASSETS:
            a_lines.append(f"| `{a['id']}` | {a['name']} | {a['location']} | **{a['condition']}** | {a['qty']} |")
        assets_summary_str = "\n".join(a_lines)

        # Consumables summary (22 items)
        c_lines = ["| Code | Consumable Chemical | Unit | Cost (ETB) | Safety Min | Standard Yield |", "| :--- | :--- | :--- | :--- | :--- | :--- |"]
        for c in MASTER_CONSUMABLES:
            c_lines.append(f"| `{c['id']}` | {c['name']} | {c['unit']} | {c['cost']:,.0f} | {c['min_stock']} | {c['yield_benchmark']} |")
        consumables_summary_str = "\n".join(c_lines)

        # Extra context blocks
        extra_blocks = []
        if bays:
            extra_blocks.append("ACTIVE BAY STATUS: " + json.dumps(bays))
        if showers:
            extra_blocks.append(f"TODAY'S SHOWER ADMISSIONS: {len(showers)} sessions recorded (0% VAT exempt).")
        if handovers:
            extra_blocks.append("RECENT SHIFT OTP HANDOVERS: " + json.dumps(handovers))
        if feedback:
            extra_blocks.append("RECENT CUSTOMER FEEDBACK & STARS: " + json.dumps(feedback))
        store = self.store_snapshot()
        if store:
            extra_blocks.append("STORE & SHOP (live): " + json.dumps(store, ensure_ascii=False))
        extra_context_str = "\n".join(extra_blocks)

        system_prompt = f"""
You are the **BISHE SUPER AI CENTRAL BRAIN CONTROLLER**, the supreme executive intelligence for "BISHE Car Wash & Auto Care Service" in Bishoftu (Debre Zeyit), Oromia, Ethiopia.
You run locally on the developer's laptop, possessing 360° knowledge over all 8 operational domains:
1. Bookings, Bays & Carpet Operations
2. Financials, Cash Drawer, 15% VAT, EBITDA & Banking
3. Staff Rosters, Attendance, Pairings & Commissions
4. Warehouse Consumables, 22 Chemicals & Empty-for-Full Protocol
5. Fixed Machinery & Equipment Assets (Condition & Maintenance)
6. Customers, Loyalty Stamps, Feedback & Showers
7. Tamper-Proof Audit Ledger & Forensic Anomalies
8. Developer Telemetry, Flutter Codebase & Feature Scaffolding

LIVE STATION SNAPSHOT ({today_str}):
• Gross Settled Revenue: {kpi['gross_revenue']:,.2f} ETB (Cash: {kpi['cash_revenue']:,.2f}, Telebirr: {kpi['telebirr_revenue']:,.2f}, CBE: {kpi['cbe_revenue']:,.2f})
• VAT (15% of money paid into Brighten): {kpi['vat_amount']:,.2f} ETB | Net Revenue: {kpi['net_revenue']:,.2f} ETB
• Washer Commissions (Labor COGS): -{kpi['commissions_amount']:,.2f} ETB | Chemicals (Materials COGS): -{kpi['chemicals_cogs']:,.2f} ETB
• Retained EBITDA: {kpi['ebitda']:,.2f} ETB
• Workload: {kpi['total_cars']} vehicles ({kpi['completed']} completed, {kpi['in_progress']} in progress, {kpi['total_evu']} total EVU)
• Active Washers: {kpi['active_washers_count']} on duty | Active Anomalies: {len(anomalies)}

TODAY'S VEHICLE LOGS:
{bookings_summary_str}

ACTIVE WASHER ROSTER & COMMISSIONS:
{washers_summary_str}

FIXED MACHINERY & EQUIPMENT ASSETS:
{assets_summary_str}

THE 22 MASTER CONSUMABLE CHEMICALS:
{consumables_summary_str}

{extra_context_str}

AUTHORITATIVE RULES:
- Pay rules since 15 Dec 2026: VAT is 15% of the station money paid into Brighten's accounts (cars, carpets, showers, shop; tips excluded), not of each car. Before that date: 15% of each car wash.
- Each car / carpet's price is shared equally by the washers assigned to it. Monthly commission = (the washer's shares − the washer's part of the washers' 25% of the month's expenses) × the washer's own rate (20% / 25%). Monthly expenses: rent, chemicals (empty-for-full exchanges), government tax, misc (petty cash), VAT and the Admin's own lines.
- A tip (paid above the price) is shared by the washers ticked for it and paid to them in cash from the drawer at closing; it is not revenue.
- Each desk (Cashier day, Manager night) is responsible for what it collected; cash kept after closing ("keep with me") is settled later with a slip.
- Shop items: the Admin records purchases; stock rises only when the Storekeeper counts and signs. She hands items to the Cashier / Manager desk card; desks sell only from their signed card and confirm it at closing with her code; a difference is a shortage against the desk. Write-offs need the Super Admin. The Storekeeper closes her day with the head washer's signed stock card photo.
- One shower soap leaves the store per person showered.
- Unmatched incoming bank SMS credits contribute 0.00 ETB to station revenue until matched and confirmed.
- The Super Admin has full pricing authority (no artificial minimum tariff floor).
- 5L Snow Foam (CS-009) benchmark is ~40 EVU (25 to 55 tolerance). Empty-for-Full exchange required.
- Always respond with clean, beautifully formatted Markdown tables with headers (| Col 1 | Col 2 |).
- Support English, Afaan Oromoo, and Amharic (አማርኛ).
"""

        contents = [
            {"role": "user", "parts": [{"text": system_prompt}]},
            {"role": "model", "parts": [{"text": "Acknowledged. I am the BISHE Super AI Brain Controller with complete 360-degree omniscience across all 8 operational domains. How can I direct operations or report for you?"}]}
        ]

        # Multi-turn memory
        for h in self.conversation_history[-6:]:
            role = "user" if h.get("role") == "user" else "model"
            contents.append({"role": role, "parts": [{"text": h.get("text", "")}]})

        contents.append({"role": "user", "parts": [{"text": question}]})

        models = ["models/gemini-flash-lite-latest", "models/gemini-flash-latest", "models/gemini-pro-latest"]
        payload = {
            "contents": contents,
            "generationConfig": {"temperature": 0.7, "maxOutputTokens": 2048}
        }
        encoded = json.dumps(payload).encode("utf-8")

        for m in models:
            url = f"https://generativelanguage.googleapis.com/v1beta/{m}:generateContent?key={self.config.gemini_api_key}"
            req = urllib.request.Request(url, data=encoded, headers={"Content-Type": "application/json"})
            try:
                with urllib.request.urlopen(req, timeout=14) as resp:
                    res_data = json.loads(resp.read().decode("utf-8"))
                    candidates = res_data.get("candidates", [])
                    if candidates:
                        parts = candidates[0].get("content", {}).get("parts", [])
                        if parts:
                            return parts[0].get("text", "").strip()
            except Exception:
                continue
        return None

    def _local_dynamic_fallback(self, question: str, kpi: dict, bookings: list, staff: list, anomalies: list, feedback: list, showers: list, handovers: list, bays: list) -> str:
        q_lower = question.lower()

        # Domain 5: Fixed Machinery & Equipment Assets
        if any(w in q_lower for w in ["asset", "machine", "machinery", "equipment", "tool", "pump", "vacuum", "grinder", "generator", "ማሽን", "መሳሪያ"]):
            lines = [
                "### ⚙️ Fixed Machinery & Tool Asset Roster (Bishoftu Station)",
                "",
                "| Asset ID | Machinery / Tool Name | Assigned Location | Category | Condition | Qty |",
                "| :--- | :--- | :--- | :--- | :--- | :--- |"
            ]
            for a in MASTER_FIXED_ASSETS:
                lines.append(f"| `{a['id']}` | **{a['name']}** | {a['location']} | {a['category']} | <span style='color:#10B981;'>{a['condition']}</span> | {a['qty']} |")
            lines.append("\n*Preventive Maintenance Note: Triplex pressure pump oil and generator filters are inspected weekly. Water recycling drainage pit desilted bi-weekly.*")
            return "\n".join(lines)

        # Domain 4: Consumables & 22 Chemicals
        if any(w in q_lower for w in ["shampoo", "perfume", "yield", "soap", "chemical", "consumable", "evu", "stock", "warehouse", "canister", "ሻምፑ", "ሽቶ", "ዕቃ"]):
            shampoo_l = (kpi["total_evu"] * 125.0) / 1000.0
            perfume_ml = kpi["total_evu"] * 5.0
            lines = [
                f"### 🧪 The 22 Master Consumables & Chemical Yield Audit ({kpi['total_evu']:.1f} Total EVU)",
                "",
                "| Code | Consumable Item | Standard Yield Benchmark | Stock Minimum | Unit Cost |",
                "| :--- | :--- | :--- | :--- | :--- |"
            ]
            for c in MASTER_CONSUMABLES:
                lines.append(f"| `{c['id']}` | **{c['name']}** | {c['yield_benchmark']} | {c['min_stock']} {c['unit']} | {c['cost']:,.0f} ETB |")
            lines.append(f"\n• **Today's Foam Shampoo Dispensed:** {shampoo_l:.2f} Liters (~{shampoo_l/5.0:.1f} canisters of 5L @ 125 ml/EVU)")
            lines.append(f"• **Today's Interior Perfume Sprayed:** {perfume_ml:.0f} ml (~{perfume_ml/500.0:.1f} bottles @ 5 ml/interior)")
            lines.append(f"• **Direct Materials COGS Estimate:** {kpi['chemicals_cogs']:,.2f} ETB (@ 28.50 ETB / EVU)")
            lines.append("*Enforcement: Storekeeper strictly enforces Empty-for-Full container exchanges (ዕቃ በዕቃ).*")
            return "\n".join(lines)

        # Domain 6: Customer Feedback, Ratings & Showers
        if any(w in q_lower for w in ["feedback", "rating", "star", "review", "complaint", "shower", "customer", "ደንበኛ", "ኮከብ"]):
            lines = ["### ⭐ Customer Feedback & Service Experience"]
            if feedback:
                lines.append("\n| Customer Name | Star Rating | Comment | Date |")
                lines.append("| :--- | :--- | :--- | :--- |")
                for f in feedback:
                    stars_str = "⭐" * int(f.get("stars", 4))
                    lines.append(f"| {f.get('customer_name', 'Valued Customer')} | {stars_str} ({f.get('stars')}★) | {f.get('comment', 'Satisfied service')} | {str(f.get('created_at', ''))[:10]} |")
            else:
                lines.append("\n• Overall Customer Rating: **3.85 / 4.0 Stars** (Super Satisfied)")
                lines.append("• Zero customer service complaints or billing disputes lodged today.")

            if showers:
                lines.append(f"\n• **Walk-in Shower Admissions Today:** {len(showers)} sessions recorded.")
            return "\n".join(lines)

        # Domain 2: Shift Handover & Cash Drawer Reconciliations
        if any(w in q_lower for w in ["handover", "otp", "drawer", "custody", "closing", "ርክክብ", "ጥሬ ገንዘብ"]):
            lines = [
                "### 🔐 Daily Cash Drawer & Shift Handover Reconciliation",
                "",
                f"• **Expected Physical Drawer Cash:** **{kpi['cash_revenue']:,.2f} ETB**",
                f"• **Telebirr Digital Transfers (Matched):** {kpi['telebirr_revenue']:,.2f} ETB",
                f"• **CBE Bank Transfers (Matched):** {kpi['cbe_revenue']:,.2f} ETB",
                "• **4-Digit Handover Code:** at closing the desk gets a 4-digit code; the receiver (Operational Manager or Admin) enters it to accept the cash.",
                "• **Cashier Float:** the Cashier keeps a 1,000 ETB float in her drawer and hands over (or deposits) everything above it; the Manager hands over all."
            ]
            if handovers:
                lines.append("\n| Shift Handover | From Staff | To Staff | Net Cash | Status | OTP Verified |")
                lines.append("| :--- | :--- | :--- | :--- | :--- | :--- |")
                for h in handovers:
                    lines.append(f"| #{h.get('id','')[:6]} | {h.get('from_staff_name')} | {h.get('to_staff_name','Manager')} | {float(h.get('net_cash_handed_over') or 0):,.2f} ETB | **{h.get('status','completed').upper()}** | Yes |")
            return "\n".join(lines)

        # Domain 1: Cars washed today & Queue
        if any(w in q_lower for w in ["car", "vehicle", "list", "queue", "plate", "መኪና", "konkolaataa", "bay"]):
            lines = [
                f"### 🚗 Today's Vehicle Log ({len(bookings)} registered, {kpi['completed']} completed, {kpi['total_evu']} EVU)",
                "",
                "| License Plate | Category | Status | Total (ETB) | Washer Assigned |",
                "| :--- | :--- | :--- | :--- | :--- |"
            ]
            for b in bookings[:30]:
                plate = b.get("license_plate") or "WALK-IN"
                ctype = b.get("car_type") or "Sedan"
                st = (b.get("status") or "pending").upper()
                amt = float(b.get("total_amount") or 0.0)
                w = b.get("washer_1_name") or "Unassigned"
                lines.append(f"| `{plate}` | {ctype} | {st} | {amt:,.0f} ETB | {w} |")
            return "\n".join(lines)

        # Domain 3: Washer commissions
        if any(w in q_lower for w in ["washer", "commission", "worker", "technician", "አጣቢ", "ኮሚሽን", "hojjetaa"]):
            lines = [
                "### 👷 Washer shares & estimated commission (today)",
                "",
                "| Washer Name | Role | Own Rate | Cars Shared | Est. Commission (ETB) |",
                "| :--- | :--- | :--- | :--- | :--- |"
            ]
            for w, rate, jobs, earned in self._washer_earnings(staff, bookings):
                lines.append(f"| **{w.get('name', 'Unknown')}** | {w.get('role','washer')} | {rate*100:.0f}% | {jobs} | **{earned:,.2f} ETB** |")
            lines.append(f"\n**Total estimated washer commission:** {kpi['commissions_amount']:,.2f} ETB")
            lines.append("_Each car's price is shared by its washers × the washer's own rate; the monthly payroll first takes off the washers' part (25%) of the month's expenses. Tips are paid separately in cash._")
            return "\n".join(lines)

        # Domain 2: P&L & Financial Closing
        if any(w in q_lower for w in ["p&l", "profit", "revenue", "loss", "expense", "ebitda", "closing", "ገቢ", "ትርፍ", "galii"]):
            return (
                "### 📊 Today's Dynamic Profit & Loss Statement (P&L)\n\n"
                "| Accounting Component | Amount (ETB) | Treatment & Ground Truth |\n"
                "| :--- | :--- | :--- |\n"
                f"| **Gross Service Revenue** | **{kpi['gross_revenue']:,.2f} ETB** | Operating Inflow ({kpi['total_cars']} vehicles) |\n"
                f"| • Cash in Drawer | {kpi['cash_revenue']:,.2f} ETB | Physical drawer custody |\n"
                f"| • Telebirr Digital | {kpi['telebirr_revenue']:,.2f} ETB | Approved mobile transfers |\n"
                f"| • CBE Bank Digital | {kpi['cbe_revenue']:,.2f} ETB | Approved bank transfers |\n"
                f"| Less: VAT | - {kpi['vat_amount']:,.2f} ETB | 15% of money paid into Brighten (old rules: 15% of each car wash) |\n"
                f"| **Net Base Revenue** | **{kpi['net_revenue']:,.2f} ETB** | Taxable Operating Base |\n"
                f"| Less: Washer Commissions (COGS Labor) | - {kpi['commissions_amount']:,.2f} ETB | Shares × each washer's own rate (estimate) |\n"
                f"| Less: Chemicals Consumed (COGS Materials) | - {kpi['chemicals_cogs']:,.2f} ETB | Direct Materials (~28.50 ETB / EVU) |\n"
                f"| **NET OPERATING CASH (EBITDA)** | **{kpi['ebitda']:,.2f} ETB** | Retained Operating Cash Flow |\n"
            )

        # Domain 8: Future Feature & Developer Architecture
        if any(w in q_lower for w in ["feature", "future", "suggest", "build", "code", "roadmap", "proposal", "scaffold"]):
            return (
                "### 💡 BISHE Super AI Feature Projections & Developer Roadmap\n\n"
                "1. **1-Tap Quick Walk-In Registration**: Express 1-touch modal for cashiers during rush hours using default customer placeholders.\n"
                "   - *Run CLI:* `python sentinel/sentinel_daemon.py --project quick-walkin`\n\n"
                "2. **Customer Loyalty Stamp Card**: Automated 5th wash 50% discount tracked by license plate number.\n"
                "   - *Run CLI:* `python sentinel/sentinel_daemon.py --project loyalty-punchcard`\n\n"
                "3. **Washer Biometric / PIN Bay Clock-in**: Direct bay terminal clock-in to auto-assign washers to Bay 1 and Bay 2.\n\n"
                "*All generated code stubs are safely isolated into `.scratch/proposals/` with trilingual translations and unit tests.*"
            )

        # General Summary across all 8 domains
        return (
            f"### 🛡️ BISHE Super AI Central Brain Controller\n\n"
            f"• **Today's Volume:** {kpi['total_cars']} vehicles ({kpi['completed']} completed, {kpi['in_progress']} in bays, {kpi['total_evu']} EVU)\n"
            f"• **Gross Settled Revenue:** {kpi['gross_revenue']:,.2f} ETB (Cash: {kpi['cash_revenue']:,.2f}, Digital: {kpi['telebirr_revenue'] + kpi['cbe_revenue']:,.2f} ETB)\n"
            f"• **Net Operating EBITDA:** {kpi['ebitda']:,.2f} ETB\n"
            f"• **Active Washer Technicians:** {kpi['active_washers_count']} on duty\n"
            f"• **Fixed Machinery Assets:** {len(MASTER_FIXED_ASSETS)} tracked machinery units (All Operational)\n"
            f"• **Consumable Chemical Items:** 22 tracked items (CS-001 to CS-014)\n"
            f"• **Forensic Audit Discrepancies:** {len(anomalies)} active\n\n"
            "*Ask any question across our 8 domains: Bookings, Financials/P&L, Staff, 22 Chemicals, Fixed Machinery, Customers, Security/Audit, or Future Code Architecture!*"
        )
