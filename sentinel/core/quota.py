"""
BISHE Super AI Sentinel — Quota & Database monitor (Supabase free tier)
* Database size and biggest tables come from the read-only SQL function sentinel_db_stats()
  (supabase/migrations/20261201_sentinel_db_stats.sql — run it once in Supabase).
* Egress can't be read with the app's key, so you type this month's figure from
  Supabase -> Project Settings -> Usage; the Sentinel keeps the history and forecasts.
"""

import calendar
from datetime import date

from sentinel.core.station_time import now_local

FREE_DB_MB = 500
FREE_EGRESS_GB = 5.0


class QuotaMonitor:
    def __init__(self, fetch, db):
        self.fetch = fetch   # fetch(endpoint) -> JSON or None
        self.db = db

    def refresh(self) -> dict:
        today = now_local().date().isoformat()
        stats = self.fetch("rpc/sentinel_db_stats")
        if isinstance(stats, dict) and stats.get("database_bytes") is not None:
            ledger = next((t.get("total_bytes") for t in stats.get("tables", []) if t.get("table") == "sentinel_audit_ledger"), None)
            self.db.upsert_quota_snapshot(today, db_bytes=int(stats["database_bytes"]), ledger_bytes=ledger)
        return self.report(stats if isinstance(stats, dict) else None)

    def record_egress(self, gb: float) -> dict:
        self.db.upsert_quota_snapshot(now_local().date().isoformat(), egress_gb=round(float(gb), 3))
        return self.report(None)

    def report(self, stats: dict | None) -> dict:
        today = now_local().date()
        snaps = sorted(self.db.get_quota_snapshots(90), key=lambda s: s["day"])
        out = {
            "stats_available": stats is not None,
            "setup_hint": None if stats is not None else
                "Run supabase/migrations/20261201_sentinel_db_stats.sql once in Supabase SQL Editor to enable database size tracking.",
            "free_db_mb": FREE_DB_MB,
            "free_egress_gb": FREE_EGRESS_GB,
            "tables": (stats or {}).get("tables", [])[:12],
        }

        # Database size + growth forecast
        db_points = [(date.fromisoformat(s["day"]), s["db_bytes"]) for s in snaps if s.get("db_bytes")]
        if db_points:
            cur = db_points[-1][1]
            out["db_mb"] = round(cur / 1_048_576, 1)
            out["db_pct"] = round(cur / (FREE_DB_MB * 1_048_576) * 100, 1)
            if len(db_points) >= 2 and (db_points[-1][0] - db_points[0][0]).days >= 1:
                days = (db_points[-1][0] - db_points[0][0]).days
                per_day = (db_points[-1][1] - db_points[0][1]) / days
                out["db_growth_mb_per_day"] = round(per_day / 1_048_576, 2)
                if per_day > 0:
                    left = FREE_DB_MB * 1_048_576 - cur
                    out["db_days_left"] = int(left / per_day)
        # Egress this month (manual entries) + forecast for month end
        month_entries = [s for s in snaps if s.get("egress_gb") is not None and s["day"][:7] == today.isoformat()[:7]]
        if month_entries:
            last = month_entries[-1]
            used = float(last["egress_gb"])
            day_of_month = date.fromisoformat(last["day"]).day
            days_in_month = calendar.monthrange(today.year, today.month)[1]
            forecast = used / max(day_of_month, 1) * days_in_month
            out.update({
                "egress_gb": round(used, 3),
                "egress_entered_on": last["day"],
                "egress_pct": round(used / FREE_EGRESS_GB * 100, 1),
                "egress_forecast_gb": round(forecast, 2),
                "egress_forecast_pct": round(forecast / FREE_EGRESS_GB * 100, 1),
            })
        out["history"] = snaps[-30:]
        return out
