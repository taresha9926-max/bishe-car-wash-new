-- ====================================================================
-- BISHE Car Wash — Only the Admin changes the prices record
-- Migration: 20261231_prices_admin_only.sql  (after 20261231_fixed_assets_admin_only.sql)
-- Run on TEST first, check, then on LIVE. Safe to run more than once. No data changes.
-- The prices record (app_config_pricing_rules: delivery fees, carpet prices and packages,
-- team commission rate, old copy of the shop list) is saved only from Admin screens.
-- Shop stock lives in its own table (retail_items) and is not affected.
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
                                 'app_config_fixed_assets', 'app_config_pricing_rules')
        );
    CREATE POLICY staff_credentials_staff_settings_update ON public.staff_credentials
        FOR UPDATE TO authenticated
        USING (
            username LIKE 'app\_config\_%' AND public.is_staff()
            AND username NOT IN ('app_config_service_items', 'app_config_tiktok_reels',
                                 'app_config_phone_booking', 'app_config_supply_recipes',
                                 'app_config_fixed_assets', 'app_config_pricing_rules')
        )
        WITH CHECK (
            username LIKE 'app\_config\_%' AND public.is_staff()
            AND username NOT IN ('app_config_service_items', 'app_config_tiktok_reels',
                                 'app_config_phone_booking', 'app_config_supply_recipes',
                                 'app_config_fixed_assets', 'app_config_pricing_rules')
        );
    -- The Admin keeps full rights through staff_credentials_admin_all (unchanged).
END $$;

SELECT policyname, cmd FROM pg_policies WHERE tablename = 'staff_credentials' ORDER BY policyname;
