-- ====================================================================
-- BISHE Car Wash — TEST PROJECT ONLY (bishe-v2-test / zqruekctbxsbqqfijfbv)
-- Creates the two tables the live project already has but TEST is missing.
-- Run this BEFORE migrations/20261201_role_based_rls.sql.
-- Safe to run again: it only creates what does not exist. Deletes nothing.
-- Do NOT run on the live project (it already has these tables).
-- ====================================================================

-- Settings store (rows named app_config_*), same design as supabase/schema.sql
CREATE TABLE IF NOT EXISTS public.staff_credentials (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username TEXT NOT NULL UNIQUE,
    pin_hash TEXT NOT NULL,
    role TEXT NOT NULL,
    full_name TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW()),
    updated_at TIMESTAMPTZ DEFAULT TIMEZONE('utc'::text, NOW())
);

-- Station payment (Sentinel) settings, same design as
-- migrations/20261120_digital_payment_sentinel_and_cross_ref.sql (no default secret token)
CREATE TABLE IF NOT EXISTS public.app_config_sentinel (
    id TEXT PRIMARY KEY DEFAULT 'primary',
    sentinel_status TEXT NOT NULL DEFAULT 'online',
    battery_level INT DEFAULT 100,
    target_cbe_account TEXT DEFAULT '10004388',
    target_cbe_name TEXT DEFAULT 'Tariku G/tsadik G/silase',
    target_telebirr_phone TEXT DEFAULT '0910046553',
    target_telebirr_name TEXT DEFAULT 'Tariku Gebretsadike',
    security_mode TEXT NOT NULL DEFAULT 'flexible' CHECK (security_mode IN ('flexible', 'strict')),
    secret_token TEXT,
    last_heartbeat TIMESTAMPTZ DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now())
);
INSERT INTO public.app_config_sentinel (id) VALUES ('primary') ON CONFLICT (id) DO NOTHING;

-- Check: lists any station table that is STILL missing (should return no rows).
SELECT t AS missing_table
FROM unnest(ARRAY['wash_packages','wash_bookings','station_bays','daily_closings','commission_logs',
    'cash_handovers','bank_deposits','urgent_cash_expenses','bank_incoming_transactions','staff_members',
    'staff_credentials','app_config_sentinel','sms_outbox','user_profiles','sentinel_audit_ledger']) AS t
WHERE to_regclass('public.' || t) IS NULL;
