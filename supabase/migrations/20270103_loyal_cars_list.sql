-- ====================================================================
-- BISHE Car Wash — List of loyal cars for the Admin and the Accountant
-- Migration: 20270103_loyal_cars_list.sql  (after 20270102_car_loyalty.sql)
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds one read-only function; changes no data and no table.
--
--   loyalty_cars(since)  staff only. For every car with a counted wash on or after "since"
--                        (the app asks for the last 3 x 21 days: a car away longer has no level
--                        left), all its counted washes (date and amount) and the name and phone
--                        of its latest booking. The app works out each car's level from them.
--   Counted: paid car washes that were not cancelled, not refunded and not credit cars.
-- ====================================================================

CREATE OR REPLACE FUNCTION public.loyalty_cars(p_since TIMESTAMPTZ)
RETURNS JSONB
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_result JSONB;
BEGIN
    IF NOT public.is_staff() THEN
        RETURN jsonb_build_object('cars', '{}'::jsonb, 'visits', '[]'::jsonb);
    END IF;

    WITH counted AS (
        SELECT upper(regexp_replace(coalesce(b.license_plate, ''), '[^A-Za-z0-9]', '', 'g')) AS p,
               b.license_plate, b.owner_name, b.customer_phone, b.created_at,
               coalesce(b.total_amount, 0) AS amount
        FROM wash_bookings b
        WHERE b.is_paid IS TRUE
          AND coalesce(b.is_carpet, FALSE) IS FALSE
          AND coalesce(b.status::text, '') <> 'cancelled'
          AND coalesce(b.delivery_location, '') NOT LIKE '%"crId":%'
          AND coalesce(b.delivery_location, '') NOT LIKE '%"rfAt":%'
          AND length(regexp_replace(coalesce(b.license_plate, ''), '[^A-Za-z0-9]', '', 'g')) >= 3
    ),
    recent AS (
        SELECT p FROM counted GROUP BY p HAVING max(created_at) >= p_since
    ),
    latest AS (
        SELECT DISTINCT ON (c.p) c.p, c.license_plate, c.owner_name, c.customer_phone
        FROM counted c JOIN recent r USING (p)
        ORDER BY c.p, c.created_at DESC
    ),
    visits AS (
        SELECT c.p, c.created_at, c.amount
        FROM counted c JOIN recent r USING (p)
        ORDER BY c.created_at DESC
        LIMIT 5000
    )
    SELECT jsonb_build_object(
        'cars', coalesce((SELECT jsonb_object_agg(p, jsonb_build_array(license_plate, owner_name, customer_phone)) FROM latest), '{}'::jsonb),
        'visits', coalesce((SELECT jsonb_agg(jsonb_build_array(p, (extract(epoch FROM created_at) * 1000)::bigint, amount)) FROM visits), '[]'::jsonb)
    ) INTO v_result;

    RETURN v_result;
END;
$$;

REVOKE ALL ON FUNCTION public.loyalty_cars(TIMESTAMPTZ) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.loyalty_cars(TIMESTAMPTZ) TO authenticated;

-- Check (in the SQL editor you are not signed in as staff, so this returns the empty answer):
SELECT public.loyalty_cars(now() - interval '63 days') AS check_result;
