-- ====================================================================
-- BISHE Car Wash — Loyalty levels for regular cars (Silver / Gold / Platinum)
-- Migration: 20270102_car_loyalty.sql  (after 20270101_credit_car_wash.sql)
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds one read-only function; changes no data and no table.
--
--   car_loyalty(plate)  the counted washes of one car (date and amount paid only, no names
--                       or phone numbers) and the loyalty rules the Super Admin set.
--                       The app works out the level from them (same rules on every screen).
--   Counted: paid car washes that were not cancelled, not refunded and not credit cars.
--   Carpets do not count. The plate is compared without spaces or dashes, any case.
--   The rules live in the prices record (app_config_pricing_rules, Admin only) under "loyalty".
-- ====================================================================

CREATE OR REPLACE FUNCTION public.car_loyalty(p_plate TEXT)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_plate TEXT := upper(regexp_replace(coalesce(p_plate, ''), '[^A-Za-z0-9]', '', 'g'));
    v_rules JSONB;
    v_visits JSONB;
BEGIN
    IF length(v_plate) < 3 THEN
        RETURN jsonb_build_object('rules', NULL, 'visits', '[]'::jsonb);
    END IF;

    BEGIN
        SELECT (full_name::jsonb) -> 'loyalty' INTO v_rules
        FROM staff_credentials
        WHERE username = 'app_config_pricing_rules'
        LIMIT 1;
    EXCEPTION WHEN others THEN
        v_rules := NULL;
    END;

    SELECT coalesce(jsonb_agg(jsonb_build_array(
               (extract(epoch FROM v.created_at) * 1000)::bigint, v.total_amount) ORDER BY v.created_at), '[]'::jsonb)
    INTO v_visits
    FROM (
        SELECT b.created_at, coalesce(b.total_amount, 0) AS total_amount
        FROM wash_bookings b
        WHERE upper(regexp_replace(coalesce(b.license_plate, ''), '[^A-Za-z0-9]', '', 'g')) = v_plate
          AND b.is_paid IS TRUE
          AND coalesce(b.is_carpet, FALSE) IS FALSE
          AND coalesce(b.status::text, '') <> 'cancelled'
          AND coalesce(b.delivery_location, '') NOT LIKE '%"crId":%'
          AND coalesce(b.delivery_location, '') NOT LIKE '%"rfAt":%'
        ORDER BY b.created_at DESC
        LIMIT 500
    ) v;

    RETURN jsonb_build_object('rules', v_rules, 'visits', v_visits);
END;
$$;

REVOKE ALL ON FUNCTION public.car_loyalty(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.car_loyalty(TEXT) TO anon, authenticated;

-- Check: a plate that never washed returns no visits.
SELECT public.car_loyalty('TEST-NO-SUCH-PLATE') AS check_result;
