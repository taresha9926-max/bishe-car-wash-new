-- ====================================================================
-- BISHE Car Wash — customer tracking needs the 4-digit code sent by SMS at Start Wash
-- Run AFTER 20261201_role_based_rls.sql (replaces its track_my_bookings function).
-- Run on TEST first, check, then on LIVE, then push the app right away
-- (until the new app is live, customers cannot search their car).
-- Safe to run more than once. Deletes no station data.
--
-- 1. wash_bookings.track_code: the code the desk gives a car at Start Wash.
-- 2. track_my_bookings(p_ids, p_search, p_code):
--    - search needs the code; the plate (p_search) is optional, but must match when given;
--    - only a car in progress (washing, drying, ready for pick-up), never a carpet,
--      never by phone number, never once Completed;
--    - the code itself is never returned;
--    - a device's own online bookings (p_ids) still work without a code.
-- 3. track_lookup_attempts: after 10 wrong codes in 15 minutes from the same
--    network address, searching stops for a while (guessing protection). Only this
--    function writes it; old rows of that address are removed after a day.
-- ====================================================================

ALTER TABLE public.wash_bookings ADD COLUMN IF NOT EXISTS track_code TEXT;

CREATE TABLE IF NOT EXISTS public.track_lookup_attempts (
    id BIGSERIAL PRIMARY KEY,
    client_key TEXT NOT NULL,
    tried_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_track_lookup_attempts_client
    ON public.track_lookup_attempts (client_key, tried_at DESC);
ALTER TABLE public.track_lookup_attempts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.track_lookup_attempts FROM anon, authenticated;
GRANT ALL ON public.track_lookup_attempts TO service_role;

DROP FUNCTION IF EXISTS public.track_my_bookings(UUID[], TEXT);
DROP FUNCTION IF EXISTS public.track_my_bookings(UUID[], TEXT, TEXT);
CREATE FUNCTION public.track_my_bookings(
    p_ids UUID[] DEFAULT NULL,
    p_search TEXT DEFAULT NULL,
    p_code TEXT DEFAULT NULL
)
RETURNS JSONB LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_clean TEXT := UPPER(REGEXP_REPLACE(COALESCE(p_search, ''), '[\s\-]', '', 'g'));
    v_code TEXT := TRIM(COALESCE(p_code, ''));
    v_by_code BOOLEAN := TRIM(COALESCE(p_code, '')) ~ '^[0-9]{4}$';
    v_client TEXT := 'unknown';
    v_result JSONB;
BEGIN
    IF COALESCE(array_length(p_ids, 1), 0) = 0 AND NOT v_by_code THEN
        RETURN '[]'::jsonb;
    END IF;

    IF v_by_code THEN
        BEGIN
            v_client := COALESCE(NULLIF(TRIM(split_part(
                COALESCE(current_setting('request.headers', true)::json->>'x-forwarded-for', ''), ',', 1)), ''), 'unknown');
        EXCEPTION WHEN OTHERS THEN
            v_client := 'unknown';
        END;
        IF (SELECT COUNT(*) FROM public.track_lookup_attempts t
             WHERE t.client_key = v_client AND t.tried_at > NOW() - INTERVAL '15 minutes') >= 10 THEN
            RETURN '[]'::jsonb;
        END IF;
    END IF;

    SELECT COALESCE(jsonb_agg(jsonb_build_object(
               'id', b.id,
               'status', b.status,
               'service_type', b.service_type,
               'car_type', b.car_type,
               'package_id', b.package_id,
               'license_plate', b.license_plate,
               'is_carpet', COALESCE(b.is_carpet, FALSE),
               'is_paid', COALESCE(b.is_paid, FALSE),
               'total_amount', b.total_amount,
               'assigned_bay_id', b.assigned_bay_id,
               'created_at', b.created_at,
               'cars_ahead', (SELECT COUNT(*) FROM public.wash_bookings a
                               WHERE a.status IN ('pending','confirmed','assignedToBay')
                                 AND COALESCE(a.is_carpet, FALSE) = FALSE
                                 AND a.created_at < b.created_at
                                 AND a.created_at > NOW() - INTERVAL '24 hours')
           )), '[]'::jsonb)
      INTO v_result
      FROM (
        SELECT * FROM public.wash_bookings w
         WHERE w.created_at > NOW() - INTERVAL '72 hours'
           AND ( (p_ids IS NOT NULL AND w.id = ANY(p_ids[1:10]))
              OR (v_by_code
                  AND w.track_code = v_code
                  AND COALESCE(w.is_carpet, FALSE) = FALSE
                  AND w.status IN ('washing', 'drying', 'readyForPickup')
                  AND (LENGTH(v_clean) = 0
                       OR UPPER(REGEXP_REPLACE(COALESCE(w.license_plate, ''), '[\s\-]', '', 'g')) = v_clean)) )
         ORDER BY w.created_at DESC
         LIMIT 10
      ) b;

    IF v_by_code AND v_result = '[]'::jsonb THEN
        INSERT INTO public.track_lookup_attempts (client_key) VALUES (v_client);
        DELETE FROM public.track_lookup_attempts
         WHERE client_key = v_client AND tried_at < NOW() - INTERVAL '1 day';
    END IF;
    RETURN v_result;
END;
$$;
REVOKE ALL ON FUNCTION public.track_my_bookings(UUID[], TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.track_my_bookings(UUID[], TEXT, TEXT) TO anon, authenticated, service_role;

-- Check: the new column and function exist.
SELECT
  (SELECT COUNT(*) FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'wash_bookings' AND column_name = 'track_code') AS track_code_column,
  (SELECT COUNT(*) FROM pg_proc WHERE proname = 'track_my_bookings') AS track_function;
