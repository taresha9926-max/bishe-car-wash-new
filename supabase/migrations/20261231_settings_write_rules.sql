-- ====================================================================
-- BISHE Car Wash — Who may change which setting
-- Migration: 20261231_settings_write_rules.sql
-- Run on TEST first, check, then on LIVE. Safe to run more than once.
-- Changes only the write rules of the settings rows in staff_credentials
-- (rows named app_config_*). No data is moved or changed.
--
-- Before: any signed-in staff member could overwrite any setting.
-- Now:
--   * services and prices list, TikTok reels, the phone-booking number and the
--     supply recipes: only the Admin;
--   * fixed assets: the Admin and the Storekeeper;
--   * the rest (shop list kept for older phones, store items fallback, customer
--     feedback, old logs): every staff member, as before.
-- Reading is unchanged.
-- ====================================================================

DO $$
BEGIN
    IF to_regclass('public.staff_credentials') IS NULL THEN
        RETURN;
    END IF;
    DROP POLICY IF EXISTS staff_credentials_staff_settings_insert ON public.staff_credentials;
    DROP POLICY IF EXISTS staff_credentials_staff_settings_update ON public.staff_credentials;

    CREATE POLICY staff_credentials_staff_settings_insert ON public.staff_credentials
        FOR INSERT TO authenticated
        WITH CHECK (
            username LIKE 'app\_config\_%' AND public.is_staff()
            AND username NOT IN ('app_config_service_items', 'app_config_tiktok_reels',
                                 'app_config_phone_booking', 'app_config_supply_recipes')
            AND (username <> 'app_config_fixed_assets' OR public.has_role(ARRAY['storekeeper', 'admin']))
        );
    CREATE POLICY staff_credentials_staff_settings_update ON public.staff_credentials
        FOR UPDATE TO authenticated
        USING (
            username LIKE 'app\_config\_%' AND public.is_staff()
            AND username NOT IN ('app_config_service_items', 'app_config_tiktok_reels',
                                 'app_config_phone_booking', 'app_config_supply_recipes')
            AND (username <> 'app_config_fixed_assets' OR public.has_role(ARRAY['storekeeper', 'admin']))
        )
        WITH CHECK (
            username LIKE 'app\_config\_%' AND public.is_staff()
            AND username NOT IN ('app_config_service_items', 'app_config_tiktok_reels',
                                 'app_config_phone_booking', 'app_config_supply_recipes')
            AND (username <> 'app_config_fixed_assets' OR public.has_role(ARRAY['storekeeper', 'admin']))
        );
    -- The Admin keeps full rights through staff_credentials_admin_all (unchanged).
END $$;

-- Check: the write rules now on the settings rows.
SELECT policyname, cmd FROM pg_policies WHERE tablename = 'staff_credentials' ORDER BY policyname;
