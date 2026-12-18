-- ====================================================================
-- BISHE Car Wash — Cars: when each was last changed (saves data on every phone)
-- Migration: 20261227_bookings_updated_at.sql
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds one column with a trigger; changes no station data
-- (existing cars get the time this runs).
--
-- With it, a phone reads only the cars changed since its last read instead of all of
-- today's cars every time any car changes. Without it the app still works (reads all).
-- ====================================================================

ALTER TABLE public.wash_bookings
    ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

CREATE OR REPLACE FUNCTION public.touch_wash_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
    NEW.updated_at := clock_timestamp();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_touch_wash_booking ON public.wash_bookings;
CREATE TRIGGER trg_touch_wash_booking
    BEFORE INSERT OR UPDATE ON public.wash_bookings
    FOR EACH ROW EXECUTE FUNCTION public.touch_wash_booking();

CREATE INDEX IF NOT EXISTS idx_wash_bookings_updated_at ON public.wash_bookings (updated_at);
CREATE INDEX IF NOT EXISTS idx_wash_bookings_unpaid ON public.wash_bookings (is_paid) WHERE is_paid = false;

SELECT COUNT(*) AS cars, MAX(updated_at) AS last_change FROM public.wash_bookings;
