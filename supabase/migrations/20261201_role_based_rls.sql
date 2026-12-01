-- ====================================================================
-- BISHE Car Wash — Prompt 2: staff sign-in, role-based access, customer RPCs
-- Migration: 20261201_role_based_rls.sql   (run on the TEST project first)
--
-- Safe to run more than once. It never deletes or changes station data.
--
-- What it does
--  1. staff_profiles table, linked to Supabase Auth users (no passwords here).
--  2. Role helpers: my_role(), has_role(text[]), is_staff(), is_super_admin().
--  3. Removes EVERY old policy on the station tables (the old "USING (true)"
--     policies had many different names) and creates strict role policies.
--  4. Customers (not signed in) get only:
--       - wash_packages (read)
--       - public settings rows (service items, reels, phone number, pricing)
--         without the pin_hash column
--       - RPCs: station_status, create_customer_booking, track_my_bookings,
--               submit_customer_feedback, ingest_bank_sms, update_sentinel_heartbeat
--  5. Closes old dangerous functions that anyone could call
--     (verify_staff_pin, update_staff_pin, clear_all_*, delete_*).
--  6. admin_update_staff_pin(): admin changes a staff PIN on the server.
--     An admin can never change a super_admin's PIN or make someone super_admin.
--
-- Staff accounts are NOT created here. Create them in the Supabase dashboard
-- (Authentication -> Add user) and then run supabase/setup_staff_profiles.sql.
-- ====================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

-- --------------------------------------------------------------------
-- 1. staff_profiles
-- --------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.staff_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    username TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('cashier','manager','storekeeper','accountant','admin','super_admin')),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE public.staff_profiles ENABLE ROW LEVEL SECURITY;
-- Older drafts created staff_profiles without some columns: add any that are missing.
ALTER TABLE public.staff_profiles ADD COLUMN IF NOT EXISTS username TEXT;
ALTER TABLE public.staff_profiles ADD COLUMN IF NOT EXISTS full_name TEXT;
ALTER TABLE public.staff_profiles ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE public.staff_profiles ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
ALTER TABLE public.staff_profiles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
-- setup_staff_profiles.sql uses ON CONFLICT (username), which needs a unique rule on username.
CREATE UNIQUE INDEX IF NOT EXISTS staff_profiles_username_uidx ON public.staff_profiles (username);

-- Antigravity's first draft allowed 'customer' in the role check; tighten it if present.
DO $$
BEGIN
    ALTER TABLE public.staff_profiles DROP CONSTRAINT IF EXISTS staff_profiles_role_check;
    ALTER TABLE public.staff_profiles ADD CONSTRAINT staff_profiles_role_check
        CHECK (role IN ('cashier','manager','storekeeper','accountant','admin','super_admin'));
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE 'staff_profiles has rows with role customer; fix them, then re-run.';
END $$;

-- --------------------------------------------------------------------
-- 2. Role helpers (SECURITY DEFINER so they can read staff_profiles under RLS)
-- --------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.my_role()
RETURNS TEXT LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT role FROM public.staff_profiles
    WHERE id = auth.uid() AND is_active = TRUE
    LIMIT 1;
$$;

-- admin and super_admin pass every role check except is_super_admin()
-- Parameter is named "roles" to match the version already in some projects
-- (Postgres cannot rename a parameter with CREATE OR REPLACE).
CREATE OR REPLACE FUNCTION public.has_role(roles TEXT[])
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT COALESCE(
        (SELECT role IN ('admin','super_admin') OR role = ANY(roles)
           FROM public.staff_profiles
          WHERE id = auth.uid() AND is_active = TRUE
          LIMIT 1),
        FALSE);
$$;

CREATE OR REPLACE FUNCTION public.is_staff()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT public.my_role() IS NOT NULL;
$$;

CREATE OR REPLACE FUNCTION public.is_super_admin()
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT COALESCE(public.my_role() = 'super_admin', FALSE);
$$;

REVOKE ALL ON FUNCTION public.my_role() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.has_role(TEXT[]) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.is_staff() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.is_super_admin() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_role() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.has_role(TEXT[]) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.is_staff() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.is_super_admin() TO authenticated, service_role;

-- The app calls this right after sign-in to learn the role and name.
CREATE OR REPLACE FUNCTION public.my_staff_profile()
RETURNS JSONB LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT jsonb_build_object('id', id, 'username', username, 'full_name', full_name,
                              'role', role, 'is_active', is_active)
    FROM public.staff_profiles WHERE id = auth.uid() LIMIT 1;
$$;
REVOKE ALL ON FUNCTION public.my_staff_profile() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_staff_profile() TO authenticated, service_role;

-- --------------------------------------------------------------------
-- 3. Admin changes a staff PIN (server side only)
-- --------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.admin_update_staff_pin(UUID, TEXT, TEXT);
CREATE FUNCTION public.admin_update_staff_pin(
    p_staff_id UUID,
    p_new_pin TEXT,
    p_full_name TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions, auth
AS $$
DECLARE
    v_pin TEXT := TRIM(COALESCE(p_new_pin, ''));
    v_target_role TEXT;
BEGIN
    IF NOT public.has_role(ARRAY['admin']) THEN
        RAISE EXCEPTION 'Only an admin can change staff PINs' USING ERRCODE = '42501';
    END IF;

    IF v_pin !~ '^[0-9]{6}$' THEN
        RAISE EXCEPTION 'PIN must be exactly 6 digits';
    END IF;
    IF v_pin IN ('000000','111111','222222','333333','444444','555555','666666',
                 '777777','888888','999999','123456','654321','445000','223300',
                 '778800','334400') THEN
        RAISE EXCEPTION 'PIN is too easy to guess';
    END IF;

    SELECT role INTO v_target_role FROM public.staff_profiles WHERE id = p_staff_id;
    IF v_target_role IS NULL THEN
        RAISE EXCEPTION 'Staff member not found';
    END IF;
    IF v_target_role = 'super_admin' AND NOT public.is_super_admin() THEN
        RAISE EXCEPTION 'Only the super admin can change the super admin PIN' USING ERRCODE = '42501';
    END IF;

    IF p_full_name IS NOT NULL AND TRIM(p_full_name) <> '' THEN
        UPDATE public.staff_profiles
           SET full_name = TRIM(p_full_name), updated_at = NOW()
         WHERE id = p_staff_id;
    END IF;

    UPDATE auth.users
       SET encrypted_password = extensions.crypt(v_pin, extensions.gen_salt('bf')),
           updated_at = NOW()
     WHERE id = p_staff_id;

    RETURN jsonb_build_object('success', TRUE, 'staff_id', p_staff_id, 'updated_at', NOW());
END;
$$;
REVOKE ALL ON FUNCTION public.admin_update_staff_pin(UUID, TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_update_staff_pin(UUID, TEXT, TEXT) TO authenticated, service_role;

-- --------------------------------------------------------------------
-- 4. Remove every existing policy on the station tables
-- --------------------------------------------------------------------
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN
        SELECT schemaname, tablename, policyname
        FROM pg_policies
        WHERE schemaname = 'public'
          AND tablename IN ('wash_packages','staff_profiles','wash_bookings','station_bays',
                            'daily_closings','commission_logs','cash_handovers','bank_deposits',
                            'urgent_cash_expenses','bank_incoming_transactions','staff_members',
                            'staff_credentials','app_config_sentinel','sms_outbox','user_profiles',
                            'sentinel_audit_ledger')
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON %I.%I', r.policyname, r.schemaname, r.tablename);
    END LOOP;
END $$;

-- --------------------------------------------------------------------
-- 5. New policies
--    desk     = cashier, manager           (day shift / night shift)
--    money    = cashier, manager, accountant
--    staff    = every active staff role
--    admin    = admin, super_admin         (has_role always lets them through)
-- --------------------------------------------------------------------
DO $$
DECLARE
    t TEXT;
BEGIN
    -- Make sure RLS is on and customers cannot write directly anywhere.
    FOREACH t IN ARRAY ARRAY['wash_packages','wash_bookings','station_bays','daily_closings',
        'commission_logs','cash_handovers','bank_deposits','urgent_cash_expenses',
        'bank_incoming_transactions','staff_members','staff_credentials','app_config_sentinel',
        'sms_outbox','user_profiles','sentinel_audit_ledger']
    LOOP
        IF to_regclass('public.' || t) IS NOT NULL THEN
            EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
            EXECUTE format('REVOKE INSERT, UPDATE, DELETE, TRUNCATE ON public.%I FROM anon', t);
        END IF;
    END LOOP;
END $$;

-- Table permissions. Supabase normally grants these by default, but some projects
-- (e.g. the TEST project) do not. RLS policies below still decide which rows each
-- role can see or change; these grants only let the request reach the policies.
DO $$
DECLARE
    t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY['wash_packages','staff_profiles','wash_bookings','station_bays',
        'daily_closings','commission_logs','cash_handovers','bank_deposits','urgent_cash_expenses',
        'bank_incoming_transactions','staff_members','staff_credentials','app_config_sentinel',
        'sms_outbox','user_profiles','sentinel_audit_ledger']
    LOOP
        IF to_regclass('public.' || t) IS NOT NULL THEN
            EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
            EXECUTE format('GRANT ALL ON public.%I TO service_role', t);
        END IF;
    END LOOP;
    IF to_regclass('public.wash_packages') IS NOT NULL THEN
        GRANT SELECT ON public.wash_packages TO anon;
    END IF;
END $$;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO authenticated, service_role;

-- 5.1 wash_packages: everyone reads, admin edits
CREATE POLICY wash_packages_read ON public.wash_packages FOR SELECT TO anon, authenticated USING (TRUE);
CREATE POLICY wash_packages_admin ON public.wash_packages FOR ALL TO authenticated
    USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));

-- 5.2 staff_profiles: you see yourself; admin manages; only super_admin touches super_admin rows
CREATE POLICY staff_profiles_read ON public.staff_profiles FOR SELECT TO authenticated
    USING (id = auth.uid() OR public.has_role(ARRAY['admin']));
CREATE POLICY staff_profiles_admin_write ON public.staff_profiles FOR ALL TO authenticated
    USING (public.has_role(ARRAY['admin']) AND (role <> 'super_admin' OR public.is_super_admin()))
    WITH CHECK (public.has_role(ARRAY['admin']) AND (role <> 'super_admin' OR public.is_super_admin()));

-- 5.3 wash_bookings
CREATE POLICY wash_bookings_read ON public.wash_bookings FOR SELECT TO authenticated
    USING (public.is_staff());
CREATE POLICY wash_bookings_insert ON public.wash_bookings FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['cashier','manager']));
CREATE POLICY wash_bookings_update ON public.wash_bookings FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['cashier','manager','accountant']))
    WITH CHECK (public.has_role(ARRAY['cashier','manager','accountant']));
CREATE POLICY wash_bookings_delete ON public.wash_bookings FOR DELETE TO authenticated
    USING (public.has_role(ARRAY['admin']));

-- 5.4 station_bays
CREATE POLICY station_bays_read ON public.station_bays FOR SELECT TO authenticated
    USING (public.is_staff());
CREATE POLICY station_bays_update ON public.station_bays FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['cashier','manager']))
    WITH CHECK (public.has_role(ARRAY['cashier','manager']));
CREATE POLICY station_bays_admin_insert ON public.station_bays FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY station_bays_admin_delete ON public.station_bays FOR DELETE TO authenticated
    USING (public.has_role(ARRAY['admin']));

-- 5.5 money tables: daily_closings, commission_logs, cash_handovers, bank_deposits,
--     urgent_cash_expenses, bank_incoming_transactions
DO $$
DECLARE
    t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY['daily_closings','commission_logs','cash_handovers','bank_deposits',
        'urgent_cash_expenses','bank_incoming_transactions']
    LOOP
        IF to_regclass('public.' || t) IS NOT NULL THEN
            EXECUTE format($p$CREATE POLICY %I ON public.%I FOR SELECT TO authenticated
                USING (public.has_role(ARRAY['cashier','manager','accountant']))$p$, t || '_read', t);
            EXECUTE format($p$CREATE POLICY %I ON public.%I FOR INSERT TO authenticated
                WITH CHECK (public.has_role(ARRAY['cashier','manager','accountant']))$p$, t || '_insert', t);
            EXECUTE format($p$CREATE POLICY %I ON public.%I FOR UPDATE TO authenticated
                USING (public.has_role(ARRAY['cashier','manager','accountant']))
                WITH CHECK (public.has_role(ARRAY['cashier','manager','accountant']))$p$, t || '_update', t);
            EXECUTE format($p$CREATE POLICY %I ON public.%I FOR DELETE TO authenticated
                USING (public.has_role(ARRAY['admin']))$p$, t || '_delete', t);
        END IF;
    END LOOP;
END $$;

-- 5.6 staff_members (washers and other staff records)
DO $$
BEGIN
    IF to_regclass('public.staff_members') IS NOT NULL THEN
        CREATE POLICY staff_members_read ON public.staff_members FOR SELECT TO authenticated
            USING (public.is_staff());
        CREATE POLICY staff_members_admin_write ON public.staff_members FOR ALL TO authenticated
            USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
    END IF;
END $$;

-- 5.7 staff_credentials: now only a settings store (rows named app_config_*).
--     Old PIN rows become admin-only. Customers read public settings, never pin_hash.
DO $$
BEGIN
    IF to_regclass('public.staff_credentials') IS NOT NULL THEN
        REVOKE SELECT ON public.staff_credentials FROM anon;
        GRANT SELECT (id, username, role, full_name, is_active) ON public.staff_credentials TO anon;

        CREATE POLICY staff_credentials_public_settings ON public.staff_credentials FOR SELECT TO anon, authenticated
            USING (username IN ('app_config_service_items','app_config_tiktok_reels',
                                'app_config_phone_booking','app_config_pricing_rules',
                                'app_config_customer_feedback'));
        CREATE POLICY staff_credentials_staff_settings_read ON public.staff_credentials FOR SELECT TO authenticated
            USING (username LIKE 'app\_config\_%' AND public.is_staff());
        CREATE POLICY staff_credentials_staff_settings_insert ON public.staff_credentials FOR INSERT TO authenticated
            WITH CHECK (username LIKE 'app\_config\_%' AND public.is_staff());
        CREATE POLICY staff_credentials_staff_settings_update ON public.staff_credentials FOR UPDATE TO authenticated
            USING (username LIKE 'app\_config\_%' AND public.is_staff())
            WITH CHECK (username LIKE 'app\_config\_%' AND public.is_staff());
        CREATE POLICY staff_credentials_admin_all ON public.staff_credentials FOR ALL TO authenticated
            USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
    END IF;
END $$;

-- 5.8 app_config_sentinel (bank account names, phone token): staff read, admin edits
DO $$
BEGIN
    IF to_regclass('public.app_config_sentinel') IS NOT NULL THEN
        REVOKE SELECT ON public.app_config_sentinel FROM anon;
        CREATE POLICY app_config_sentinel_read ON public.app_config_sentinel FOR SELECT TO authenticated
            USING (public.has_role(ARRAY['cashier','manager','accountant']));
        CREATE POLICY app_config_sentinel_admin ON public.app_config_sentinel FOR ALL TO authenticated
            USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
    END IF;
END $$;

-- 5.9 sms_outbox and user_profiles: staff only
DO $$
BEGIN
    IF to_regclass('public.sms_outbox') IS NOT NULL THEN
        REVOKE SELECT ON public.sms_outbox FROM anon;
        CREATE POLICY sms_outbox_staff ON public.sms_outbox FOR ALL TO authenticated
            USING (public.is_staff()) WITH CHECK (public.is_staff());
    END IF;
    IF to_regclass('public.user_profiles') IS NOT NULL THEN
        REVOKE SELECT ON public.user_profiles FROM anon;
        CREATE POLICY user_profiles_admin ON public.user_profiles FOR ALL TO authenticated
            USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
    END IF;
END $$;

-- 5.10 sentinel_audit_ledger: admin reads; only the database triggers write.
--      The laptop Sentinel must use the service_role key (kept only in sentinel/config.json).
DO $$
BEGIN
    IF to_regclass('public.sentinel_audit_ledger') IS NOT NULL THEN
        REVOKE SELECT ON public.sentinel_audit_ledger FROM anon;
        CREATE POLICY sentinel_audit_ledger_admin_read ON public.sentinel_audit_ledger FOR SELECT TO authenticated
            USING (public.has_role(ARRAY['admin']));
    END IF;
END $$;

-- --------------------------------------------------------------------
-- 6. Close old functions that anyone could call
-- --------------------------------------------------------------------
DO $$
DECLARE
    f TEXT;
BEGIN
    -- Nobody from the app: old PIN check/change and the "wipe everything" buttons.
    FOREACH f IN ARRAY ARRAY[
        'public.verify_staff_pin(text,text)',
        'public.update_staff_pin(text,text,text)',
        'public.clear_all_bookings()',
        'public.clear_all_bank_incoming_transactions()',
        'public.clear_all_station_receipts()',
        'public.prune_old_sentinel_audit_ledger(integer)']
    LOOP
        IF to_regprocedure(f) IS NOT NULL THEN
            EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC, anon, authenticated', f);
            EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO service_role', f);
        END IF;
    END LOOP;

    -- Signed-in staff only.
    FOREACH f IN ARRAY ARRAY[
        'public.accept_cash_handover(text,text,text)',
        'public.delete_bank_incoming_transaction(text)',
        'public.delete_station_receipt(text)',
        'public.sentinel_db_stats()']
    LOOP
        IF to_regprocedure(f) IS NOT NULL THEN
            EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC, anon', f);
            EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO authenticated, service_role', f);
        END IF;
    END LOOP;
    -- ingest_bank_sms and update_sentinel_heartbeat stay open: the bank SMS phone uses them.
END $$;

-- --------------------------------------------------------------------
-- 7. Customer RPCs (no sign-in needed). They never return names or phone numbers.
-- --------------------------------------------------------------------

-- 7.1 Bays and today's waiting queue, for the customer home screen.
DROP FUNCTION IF EXISTS public.station_status();
CREATE FUNCTION public.station_status()
RETURNS JSONB LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
    SELECT jsonb_build_object(
        'bays', COALESCE((
            SELECT jsonb_agg(jsonb_build_object('bay_number', bay_number,
                                                'is_occupied', is_occupied,
                                                'started_at', started_at)
                             ORDER BY bay_number)
            FROM public.station_bays), '[]'::jsonb),
        'queue', COALESCE((
            SELECT jsonb_agg(jsonb_build_object('status', status,
                                                'service_type', service_type,
                                                'package_id', package_id,
                                                'created_at', created_at)
                             ORDER BY created_at)
            FROM (
                SELECT status, service_type, package_id, created_at
                FROM public.wash_bookings
                WHERE (created_at AT TIME ZONE 'Africa/Addis_Ababa')::date
                      = (NOW() AT TIME ZONE 'Africa/Addis_Ababa')::date
                  AND COALESCE(is_carpet, FALSE) = FALSE
                  AND status NOT IN ('completed','cancelled')
                ORDER BY created_at
                LIMIT 40
            ) q), '[]'::jsonb),
        'server_time', NOW()
    );
$$;
REVOKE ALL ON FUNCTION public.station_status() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.station_status() TO anon, authenticated, service_role;

-- 7.2 Customer creates a booking. The server forces: unpaid, pending, no bay, no washer,
--     no receipt. Price: package price from wash_packages when it is a plain package
--     booking; otherwise the quoted total (custom items / carpet) is kept, capped, and
--     confirmed by the cashier at the desk as today.
DROP FUNCTION IF EXISTS public.create_customer_booking(TEXT, TEXT, TEXT, UUID, TEXT, TEXT, TEXT, TEXT);
DROP FUNCTION IF EXISTS public.create_customer_booking(JSONB);
CREATE FUNCTION public.create_customer_booking(p_booking JSONB)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_id UUID;
    v_phone TEXT := LEFT(TRIM(COALESCE(p_booking->>'customer_phone', '')), 20);
    v_name TEXT := LEFT(TRIM(COALESCE(p_booking->>'owner_name', '')), 80);
    v_car TEXT := LOWER(COALESCE(p_booking->>'car_type', 'automobile'));
    v_service TEXT := COALESCE(p_booking->>'service_type', 'walkInStation');
    v_pkg_id UUID;
    v_pkg RECORD;
    v_quote NUMERIC;
    v_total NUMERIC;
    v_is_carpet BOOLEAN := COALESCE((p_booking->>'is_carpet')::BOOLEAN, FALSE);
    v_row JSONB;
    v_cols TEXT;
    v_recent INT;
BEGIN
    IF v_name = '' THEN RAISE EXCEPTION 'Customer name is required'; END IF;
    IF v_phone <> '' AND v_phone !~ '^\+?[0-9 -]{9,18}$' THEN RAISE EXCEPTION 'Phone number is not valid'; END IF;
    IF v_car NOT IN ('automobile','minibus','truck') THEN v_car := 'automobile'; END IF;
    IF v_service NOT IN ('walkInStation','atHomeMobile','valetPickUp') THEN v_service := 'walkInStation'; END IF;

    -- Simple flood guard: at most 5 bookings per phone number per hour.
    IF v_phone <> '' THEN
        SELECT COUNT(*) INTO v_recent FROM public.wash_bookings
         WHERE customer_phone = v_phone AND created_at > NOW() - INTERVAL '1 hour';
        IF v_recent >= 5 THEN RAISE EXCEPTION 'Too many bookings from this phone. Please call the station.'; END IF;
    END IF;

    BEGIN
        v_id := NULLIF(p_booking->>'id', '')::UUID;
    EXCEPTION WHEN invalid_text_representation THEN
        v_id := NULL;
    END;
    v_id := COALESCE(v_id, gen_random_uuid());

    -- Same id sent twice (lost internet reply): return the existing booking, do not duplicate.
    IF EXISTS (SELECT 1 FROM public.wash_bookings WHERE id = v_id) THEN
        RETURN (SELECT jsonb_build_object('id', id, 'status', status, 'total_amount', total_amount,
                                          'created_at', created_at, 'duplicate', TRUE)
                FROM public.wash_bookings WHERE id = v_id);
    END IF;

    BEGIN
        v_pkg_id := NULLIF(p_booking->>'package_id', '')::UUID;
    EXCEPTION WHEN invalid_text_representation THEN
        v_pkg_id := NULL;
    END;
    v_quote := LEAST(GREATEST(COALESCE(NULLIF(p_booking->>'custom_total_price', '')::NUMERIC,
                                       NULLIF(p_booking->>'total_amount', '')::NUMERIC, 0), 0), 50000);

    IF v_pkg_id IS NOT NULL AND NOT v_is_carpet
       AND NULLIF(p_booking->>'custom_total_price', '') IS NULL THEN
        SELECT * INTO v_pkg FROM public.wash_packages WHERE id = v_pkg_id;
        IF FOUND THEN
            v_total := CASE v_car WHEN 'minibus' THEN v_pkg.price_minibus
                                  WHEN 'truck' THEN v_pkg.price_truck
                                  ELSE v_pkg.price_automobile END;
        END IF;
    END IF;
    v_total := COALESCE(v_total, v_quote);

    v_row := jsonb_build_object(
        'id', v_id,
        'owner_name', v_name,
        'customer_phone', v_phone,
        'car_type', v_car,
        'service_type', v_service,
        'package_id', v_pkg_id,
        'license_plate', LEFT(UPPER(TRIM(COALESCE(p_booking->>'license_plate', ''))), 20),
        'delivery_location', LEFT(COALESCE(p_booking->>'delivery_location', ''), 4000),
        'scheduled_time', NULLIF(p_booking->>'scheduled_time', ''),
        'status', 'pending',
        'is_paid', FALSE,
        'payment_method', CASE WHEN p_booking->>'payment_method' IN
                ('cash','telebirr','cbeBirr','bankOfAbyssinia','awashBank','dashenBank','otherBankTransfer')
                THEN p_booking->>'payment_method' ELSE 'cash' END,
        'total_amount', v_total,
        'custom_total_price', CASE WHEN NULLIF(p_booking->>'custom_total_price', '') IS NULL
                                   THEN NULL ELSE v_total END,
        'booking_origin', 'customer_app',
        'is_carpet', v_is_carpet,
        'carpet_type', LEFT(COALESCE(p_booking->>'carpet_type', ''), 60),
        'carpet_area_sq_meters', NULLIF(p_booking->>'carpet_area_sq_meters', ''),
        'carpet_dimensions', LEFT(COALESCE(p_booking->>'carpet_dimensions', ''), 60)
    );

    -- Insert only the columns this database really has (TEST and LIVE can differ).
    SELECT string_agg(quote_ident(c.column_name), ', ')
      INTO v_cols
      FROM information_schema.columns c
     WHERE c.table_schema = 'public' AND c.table_name = 'wash_bookings'
       AND v_row ? c.column_name;

    EXECUTE format('INSERT INTO public.wash_bookings (%s) SELECT %s FROM jsonb_populate_record(NULL::public.wash_bookings, $1)',
                   v_cols, v_cols)
      USING v_row;

    RETURN (SELECT jsonb_build_object('id', id, 'status', status, 'total_amount', total_amount,
                                      'created_at', created_at, 'duplicate', FALSE)
            FROM public.wash_bookings WHERE id = v_id);
END;
$$;
REVOKE ALL ON FUNCTION public.create_customer_booking(JSONB) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_customer_booking(JSONB) TO anon, authenticated, service_role;

-- 7.3 Customer follows their own bookings (ids saved on their phone), or finds one by
--     plate/phone. Returns status only: no names, no phone numbers.
DROP FUNCTION IF EXISTS public.track_booking(TEXT);
DROP FUNCTION IF EXISTS public.track_my_bookings(UUID[], TEXT);
CREATE FUNCTION public.track_my_bookings(p_ids UUID[] DEFAULT NULL, p_search TEXT DEFAULT NULL)
RETURNS JSONB LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_clean TEXT := UPPER(REGEXP_REPLACE(COALESCE(p_search, ''), '[\s\-]', '', 'g'));
    v_result JSONB;
BEGIN
    IF COALESCE(array_length(p_ids, 1), 0) = 0 AND LENGTH(v_clean) < 4 THEN
        RETURN '[]'::jsonb;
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
              OR (LENGTH(v_clean) >= 4 AND (
                     UPPER(REGEXP_REPLACE(COALESCE(w.license_plate, ''), '[\s\-]', '', 'g')) = v_clean
                  OR REGEXP_REPLACE(COALESCE(w.customer_phone, ''), '[\s\-]', '', 'g') = v_clean)) )
         ORDER BY w.created_at DESC
         LIMIT 10
      ) b;
    RETURN v_result;
END;
$$;
REVOKE ALL ON FUNCTION public.track_my_bookings(UUID[], TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.track_my_bookings(UUID[], TEXT) TO anon, authenticated, service_role;

-- 7.4 Customer leaves feedback. Always saved as "pending" for admin moderation.
DROP FUNCTION IF EXISTS public.submit_customer_feedback(JSONB);
CREATE FUNCTION public.submit_customer_feedback(p_entry JSONB)
RETURNS BOOLEAN LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
    v_entry JSONB;
    v_list JSONB;
BEGIN
    IF to_regclass('public.staff_credentials') IS NULL THEN RETURN FALSE; END IF;

    v_entry := jsonb_build_object(
        'id', LEFT(COALESCE(p_entry->>'id', gen_random_uuid()::TEXT), 64),
        'stars', LEAST(GREATEST(COALESCE((p_entry->>'stars')::INT, 1), 1), 4),
        'comment', LEFT(COALESCE(p_entry->>'comment', ''), 600),
        'customerName', LEFT(COALESCE(p_entry->>'customerName', ''), 60),
        'createdAt', NOW(),
        'status', 'pending');

    SELECT CASE WHEN full_name ~ '^\s*\[' THEN full_name::JSONB ELSE '[]'::JSONB END
      INTO v_list
      FROM public.staff_credentials WHERE username = 'app_config_customer_feedback'
      FOR UPDATE;

    IF v_list IS NULL THEN
        INSERT INTO public.staff_credentials (username, pin_hash, role, full_name, is_active)
        VALUES ('app_config_customer_feedback', 'system_config', 'admin',
                jsonb_build_array(v_entry)::TEXT, TRUE);
        RETURN TRUE;
    END IF;

    IF EXISTS (SELECT 1 FROM jsonb_array_elements(v_list) e WHERE e->>'id' = v_entry->>'id') THEN
        RETURN TRUE;
    END IF;

    -- newest first, keep at most 300
    SELECT jsonb_agg(e) INTO v_list FROM (
        SELECT v_entry AS e
        UNION ALL
        SELECT e FROM (SELECT e FROM jsonb_array_elements(v_list) e LIMIT 299) old
    ) x;

    UPDATE public.staff_credentials SET full_name = v_list::TEXT
     WHERE username = 'app_config_customer_feedback';
    RETURN TRUE;
END;
$$;
REVOKE ALL ON FUNCTION public.submit_customer_feedback(JSONB) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.submit_customer_feedback(JSONB) TO anon, authenticated, service_role;

NOTIFY pgrst, 'reload schema';
