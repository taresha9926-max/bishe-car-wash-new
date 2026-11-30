-- ====================================================================
-- OPTIONAL one-time fix: times saved 3 hours too late (OLD app versions)
--
-- Why: the old app sent local Bishoftu time WITHOUT a time zone (e.g. "21:39").
-- Postgres stored it as 21:39 UTC = 00:39 the next morning in Bishoftu. That is
-- why cars finished after 21:00 showed up as "today" the next day while their money
-- stayed on the previous day. The new app sends UTC, so new rows are correct.
--
-- This changes stored data, so:
--   1. Take a backup first (Supabase -> Database -> Backups, or export the tables).
--   2. Set the cutoff below to the moment the NEW app went live (UTC).
--      Rows saved after that are already correct and are not touched.
--   3. Run the PREVIEW, check the numbers, then run the UPDATE block.
-- Run it once only. Running it twice would move the times 3 more hours back.
-- ====================================================================

-- PREVIEW (changes nothing)
WITH cfg AS (SELECT TIMESTAMPTZ '2026-12-01 00:00:00+00' AS cutoff)  -- <-- set this
SELECT 'wash_bookings.completed_at' AS what, COUNT(*) FROM public.wash_bookings, cfg
 WHERE completed_at IS NOT NULL AND completed_at < cfg.cutoff
UNION ALL
SELECT 'wash_bookings.scheduled_time', COUNT(*) FROM public.wash_bookings, cfg
 WHERE scheduled_time IS NOT NULL AND scheduled_time < cfg.cutoff + INTERVAL '30 days' AND created_at < cfg.cutoff
UNION ALL
SELECT 'station_bays.started_at', COUNT(*) FROM public.station_bays, cfg
 WHERE started_at IS NOT NULL AND started_at < cfg.cutoff
UNION ALL
SELECT 'commission_logs.logged_at', COUNT(*) FROM public.commission_logs, cfg
 WHERE logged_at IS NOT NULL AND logged_at < cfg.cutoff
UNION ALL
SELECT 'daily_closings.closing_date / closed_at', COUNT(*) FROM public.daily_closings, cfg
 WHERE closed_at IS NOT NULL AND closed_at < cfg.cutoff;

-- UPDATE (remove the two dashes in front of each line to run it)
-- BEGIN;
-- UPDATE public.wash_bookings  SET completed_at   = completed_at   - INTERVAL '3 hours'
--  WHERE completed_at IS NOT NULL AND completed_at < TIMESTAMPTZ '2026-12-01 00:00:00+00';
-- UPDATE public.wash_bookings  SET scheduled_time = scheduled_time - INTERVAL '3 hours'
--  WHERE scheduled_time IS NOT NULL AND created_at < TIMESTAMPTZ '2026-12-01 00:00:00+00';
-- UPDATE public.station_bays   SET started_at     = started_at     - INTERVAL '3 hours'
--  WHERE started_at IS NOT NULL AND started_at < TIMESTAMPTZ '2026-12-01 00:00:00+00';
-- UPDATE public.commission_logs SET logged_at     = logged_at      - INTERVAL '3 hours'
--  WHERE logged_at IS NOT NULL AND logged_at < TIMESTAMPTZ '2026-12-01 00:00:00+00';
-- UPDATE public.daily_closings SET closing_date   = closing_date   - INTERVAL '3 hours',
--                                  closed_at      = closed_at      - INTERVAL '3 hours'
--  WHERE closed_at IS NOT NULL AND closed_at < TIMESTAMPTZ '2026-12-01 00:00:00+00';
-- COMMIT;
