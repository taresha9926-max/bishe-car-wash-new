-- ====================================================================
-- BISHE Car Wash — "Noted" marks of the Admin's "Needs your action" list are Admin only
-- Migration: 20270104_admin_noted_admin_only.sql  (after 20261231_prices_admin_only.sql)
-- Run on TEST first, check, then on LIVE. Safe to run more than once. No data changes.
-- The Admin's noted marks live in one settings record (app_config_admin_noted). Every staff
-- role may read settings; only the Admin may write this one (through
-- staff_credentials_admin_all, unchanged). Same list as before, plus app_config_admin_noted.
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
                                 'app_config_phone_booking', 'app_config_supply_recipes',
                                 'app_config_fixed_assets', 'app_config_pricing_rules',
                                 'app_config_admin_noted')
        );
    CREATE POLICY staff_credentials_staff_settings_update ON public.staff_credentials
        FOR UPDATE TO authenticated
        USING (
            username LIKE 'app\_config\_%' AND public.is_staff()
            AND username NOT IN ('app_config_service_items', 'app_config_tiktok_reels',
                                 'app_config_phone_booking', 'app_config_supply_recipes',
                                 'app_config_fixed_assets', 'app_config_pricing_rules',
                                 'app_config_admin_noted')
        )
        WITH CHECK (
            username LIKE 'app\_config\_%' AND public.is_staff()
            AND username NOT IN ('app_config_service_items', 'app_config_tiktok_reels',
                                 'app_config_phone_booking', 'app_config_supply_recipes',
                                 'app_config_fixed_assets', 'app_config_pricing_rules',
                                 'app_config_admin_noted')
        );
END $$;

SELECT policyname, cmd FROM pg_policies WHERE tablename = 'staff_credentials' ORDER BY policyname;
