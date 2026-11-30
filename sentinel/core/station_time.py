"""
Station local time helpers (Bishoftu, Ethiopia — UTC+3, no daylight saving).
All "today" logic and every time shown in the console uses these helpers.
"""

from datetime import datetime, timedelta, timezone

STATION_TZ = timezone(timedelta(hours=3), name="EAT")


def now_local() -> datetime:
    return datetime.now(STATION_TZ)


def today_bounds_utc(now: datetime = None) -> tuple[str, str]:
    """Returns (start, end) of the station's local calendar day as UTC ISO strings for Supabase filters."""
    now = now or now_local()
    local = now.astimezone(STATION_TZ)
    start_local = local.replace(hour=0, minute=0, second=0, microsecond=0)
    end_local = start_local + timedelta(days=1)
    fmt = lambda d: d.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    return fmt(start_local), fmt(end_local)


def parse_ts(value) -> datetime | None:
    if not value:
        return None
    s = str(value).strip().replace(" ", "T")
    if s.endswith("Z"):
        s = s[:-1] + "+00:00"
    try:
        dt = datetime.fromisoformat(s)
    except ValueError:
        try:
            dt = datetime.fromisoformat(s[:19])
        except ValueError:
            return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)  # Supabase timestamps are UTC
    return dt


def to_local_str(value, fmt: str = "%Y-%m-%d %H:%M:%S") -> str:
    dt = parse_ts(value)
    return dt.astimezone(STATION_TZ).strftime(fmt) if dt else ""


def is_local_today(value, now: datetime = None) -> bool:
    dt = parse_ts(value)
    if not dt:
        return False
    now = (now or now_local()).astimezone(STATION_TZ)
    return dt.astimezone(STATION_TZ).date() == now.date()
