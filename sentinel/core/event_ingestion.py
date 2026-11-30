"""
BISHE Super AI Sentinel — Zero-Impact Event Ingestion Engine
Streams incremental mutation events from Supabase sentinel_audit_ledger into local cold storage.
"""

import json
import urllib.request
import urllib.error
from datetime import datetime
from typing import Callable

from sentinel.config import SentinelConfig
from sentinel.storage.db import LocalAuditDB

class EventIngestionEngine:
    def __init__(self, config: SentinelConfig, db: LocalAuditDB, on_event_synced: Callable[[dict], None] = None):
        self.config = config
        self.db = db
        self.on_event_synced = on_event_synced
        self.is_connected = False
        self.last_sync_time = None
        self.last_sync_count = 0
        self.error_count = 0
        self.server_max_id = None

    def _request(self, endpoint: str):
        url = f"{self.config.supabase_url.rstrip('/')}/rest/v1/{endpoint}"
        auth_key = self.config.supabase_service_role_key or self.config.supabase_anon_key
        headers = {"apikey": auth_key, "Authorization": f"Bearer {auth_key}", "Content-Type": "application/json"}
        req = urllib.request.Request(url, headers=headers)
        with urllib.request.urlopen(req, timeout=20) as response:
            return json.loads(response.read().decode("utf-8"))

    def fetch_server_max_id(self):
        """Highest event id on the server (tiny request) — used to spot missing local events."""
        try:
            data = self._request("sentinel_audit_ledger?select=id&order=id.desc&limit=1")
            if isinstance(data, list) and data:
                self.server_max_id = int(data[0]["id"])
        except Exception as e:
            print(f"[Sentinel Ingestion] Could not read server event count: {e}")
        return self.server_max_id

    def backfill_missing(self, batch: int = 40) -> int:
        """Re-downloads events that exist on the server but are missing locally
        (for example ones deleted with the old Clear/Prune buttons). Returns how many were restored."""
        try:
            server_ids = []
            last = 0
            while True:
                page = self._request(f"sentinel_audit_ledger?select=id&id=gt.{last}&order=id.asc&limit=1000")
                if not isinstance(page, list) or not page:
                    break
                server_ids.extend(int(r["id"]) for r in page)
                last = server_ids[-1]
                if len(page) < 1000:
                    break
        except Exception as e:
            print(f"[Sentinel Ingestion] Backfill listing failed: {e}")
            return 0
        local_ids = self.db.get_all_event_ids()
        missing = [i for i in server_ids if i not in local_ids]
        restored = 0
        for start in range(0, len(missing), batch):
            chunk = missing[start:start + batch]
            try:
                rows = self._request(f"sentinel_audit_ledger?id=in.({','.join(str(i) for i in chunk)})&order=id.asc")
            except Exception as e:
                print(f"[Sentinel Ingestion] Backfill batch failed: {e}")
                continue
            for evt in rows or []:
                if self.db.insert_audit_event(evt):
                    restored += 1
        if server_ids:
            self.server_max_id = max(server_ids)
        return restored

    def sync_once(self) -> list[dict]:
        """Pulls a single incremental batch (WHERE id > last_synced_id ORDER BY id ASC LIMIT 50)."""
        last_id = self.db.get_last_synced_id()
        endpoint = f"sentinel_audit_ledger?id=gt.{last_id}&order=id.asc&limit={self.config.sync_batch_limit}"
        url = f"{self.config.supabase_url.rstrip('/')}/rest/v1/{endpoint}"

        auth_key = self.config.supabase_service_role_key or self.config.supabase_anon_key
        headers = {
            "apikey": auth_key,
            "Authorization": f"Bearer {auth_key}",
            "Content-Type": "application/json",
            "Prefer": "count=none"
        }

        req = urllib.request.Request(url, headers=headers)
        new_events = []

        try:
            with urllib.request.urlopen(req, timeout=12) as response:
                payload = json.loads(response.read().decode("utf-8"))
                if isinstance(payload, list):
                    new_events = payload
                self.is_connected = True
                self.error_count = 0
        except urllib.error.HTTPError as e:
            # 404 might mean sentinel_audit_ledger table is not yet migrated
            err_body = e.read().decode("utf-8") if hasattr(e, "read") else str(e)
            self.is_connected = False
            self.error_count += 1
            if e.code == 404 or "relation" in err_body.lower() or "does not exist" in err_body.lower():
                print(f"[Sentinel Ingestion] Note: sentinel_audit_ledger table pending migration on Supabase (HTTP {e.code}).")
            else:
                print(f"[Sentinel Ingestion] HTTP {e.code} Error: {err_body}")
            return []
        except Exception as e:
            self.is_connected = False
            self.error_count += 1
            print(f"[Sentinel Ingestion] Connection check failed: {e}")
            return []

        # Process and store newly fetched events
        max_seen_id = last_id
        stored_events = []

        for evt in new_events:
            evt_id = evt.get("id")
            if evt_id:
                if self.db.insert_audit_event(evt):
                    stored_events.append(evt)
                    if self.on_event_synced:
                        try:
                            self.on_event_synced(evt)
                        except Exception as e:
                            print(f"[Sentinel Ingestion] Error in event listener callback: {e}")
                if evt_id > max_seen_id:
                    max_seen_id = evt_id

        if max_seen_id > last_id:
            self.db.update_last_synced_id(max_seen_id)
        if self.server_max_id is None or max_seen_id > self.server_max_id:
            self.server_max_id = max_seen_id

        self.last_sync_time = datetime.now()
        self.last_sync_count = len(stored_events)
        return stored_events
