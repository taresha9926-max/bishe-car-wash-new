-- Online bookings by customers (not signed in): the phone number stays optional, so the
-- existing "5 bookings per phone per hour" guard did not cover bookings with no phone.
-- This adds a guard per network address: at most 20 customer bookings per hour from the
-- same address, with or without a phone (20, not fewer: many phones share one mobile
-- network address). Staff bookings (signed in) are not affected.
-- Adds one small table and one trigger; changes no bookings.
-- Run on TEST first, then LIVE, before the push.

CREATE TABLE IF NOT EXISTS public.customer_booking_attempts (
    id BIGSERIAL PRIMARY KEY,
    client_key TEXT NOT NULL,
    tried_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_customer_booking_attempts_client
    ON public.customer_booking_attempts (client_key, tried_at DESC);
ALTER TABLE public.customer_booking_attempts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.customer_booking_attempts FROM anon, authenticated;
GRANT ALL ON public.customer_booking_attempts TO service_role;

CREATE OR REPLACE FUNCTION public.guard_customer_booking_flood()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_client TEXT := 'unknown';
BEGIN
    -- Only customers (no signed-in staff user) are counted.
    IF auth.uid() IS NOT NULL THEN
        RETURN NEW;
    END IF;
    BEGIN
        v_client := COALESCE(NULLIF(TRIM(split_part(
            COALESCE(current_setting('request.headers', true)::json->>'x-forwarded-for', ''), ',', 1)), ''), 'unknown');
    EXCEPTION WHEN OTHERS THEN
        v_client := 'unknown';
    END;
    -- Without a known address (e.g. the SQL editor) nothing is limited.
    IF v_client = 'unknown' THEN
        RETURN NEW;
    END IF;
    IF (SELECT COUNT(*) FROM public.customer_booking_attempts a
         WHERE a.client_key = v_client AND a.tried_at > NOW() - INTERVAL '1 hour') >= 20 THEN
        RAISE EXCEPTION 'Too many bookings from this device. Please call the station.';
    END IF;
    INSERT INTO public.customer_booking_attempts (client_key) VALUES (v_client);
    DELETE FROM public.customer_booking_attempts
     WHERE client_key = v_client AND tried_at < NOW() - INTERVAL '1 day';
    RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.guard_customer_booking_flood() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_guard_customer_booking_flood ON public.wash_bookings;
CREATE TRIGGER trg_guard_customer_booking_flood
    BEFORE INSERT ON public.wash_bookings
    FOR EACH ROW EXECUTE FUNCTION public.guard_customer_booking_flood();

SELECT 'customer booking flood guard ready' AS result;
