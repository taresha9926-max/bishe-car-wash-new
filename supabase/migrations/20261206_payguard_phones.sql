-- ====================================================================
-- BISHE Car Wash — PayGuard: one row per receiving phone
-- Migration: 20261206_payguard_phones.sql   (run on the TEST project first)
-- Run AFTER 20261201_role_based_rls.sql (uses has_role).
--
-- Safe to run more than once. It never deletes station data.
--
-- What it does
--  1. payguard_phones: each PayGuard phone (Manager, Brighten, ...), its
--     Telebirr / CBE numbers, and what the phone itself last reported
--     (battery, name, app version, last heartbeat). last_heartbeat stays
--     NULL until the phone really reports, so the app can say
--     "never reported" instead of pretending it is online.
--  2. payguard_phone_tokens: one token per phone, stored only as a SHA-256
--     hash (no plain-text secret in the database). No app role can read it.
--  3. The old single token in app_config_sentinel.secret_token is moved to
--     the Manager phone (hashed) and the plain-text copy is cleared.
--  4. bank_incoming_transactions.phone_id: which phone received each SMS.
--  5. ingest_bank_sms: finds the phone by its token. An SMS without a
--     known token is refused (before, a missing token was accepted).
--  6. update_sentinel_heartbeat(p_battery, p_status, p_secret_token, ...):
--     the signature the PayGuard APK already sends. Before this, no such
--     function existed, so every heartbeat was refused.
--  7. admin_set_payguard_token: Admin sets a phone's token from the app.
-- ====================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

-- 1. Phones -----------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.payguard_phones (
    id TEXT PRIMARY KEY,                       -- 'manager', 'brighten'
    display_name TEXT NOT NULL,
    telebirr_phone TEXT,
    cbe_account TEXT,
    sort_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    reported_name TEXT,                        -- name typed in the APK settings
    battery_level INT,
    app_version TEXT,
    last_heartbeat TIMESTAMPTZ,                -- NULL = never reported
    last_sms_at TIMESTAMPTZ,
    token_hint TEXT,                           -- last 4 characters, for the Admin to recognise
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Tokens (hash only) -------------------------------------------------
CREATE TABLE IF NOT EXISTS public.payguard_phone_tokens (
    phone_id TEXT PRIMARY KEY REFERENCES public.payguard_phones(id),
    token_hash TEXT NOT NULL UNIQUE,
    set_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.payguard_phones ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payguard_phone_tokens ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.payguard_phones FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.payguard_phones TO authenticated;
GRANT ALL ON public.payguard_phones TO service_role;

-- Nobody reads token hashes from the app; only the functions below use them.
REVOKE ALL ON public.payguard_phone_tokens FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.payguard_phone_tokens TO service_role;

DROP POLICY IF EXISTS payguard_phones_read ON public.payguard_phones;
DROP POLICY IF EXISTS payguard_phones_admin ON public.payguard_phones;
CREATE POLICY payguard_phones_read ON public.payguard_phones FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['cashier','manager','accountant']));
CREATE POLICY payguard_phones_admin ON public.payguard_phones FOR ALL TO authenticated
    USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));

-- The two receiving phones. Existing rows are left as they are.
INSERT INTO public.payguard_phones (id, display_name, telebirr_phone, cbe_account, sort_order)
VALUES ('manager',  'Manager',  '0962274450', '1000542824388', 1),
       ('brighten', 'Brighten', '0913751239', '1000137121976', 2)
ON CONFLICT (id) DO NOTHING;

-- 3. Move the old single token to the Manager phone -----------------------
DO $$
DECLARE
    v_old TEXT;
BEGIN
    IF to_regclass('public.app_config_sentinel') IS NULL THEN
        RETURN;
    END IF;
    SELECT secret_token INTO v_old FROM public.app_config_sentinel WHERE id = 'primary';
    IF v_old IS NOT NULL AND v_old <> '' THEN
        INSERT INTO public.payguard_phone_tokens (phone_id, token_hash)
        VALUES ('manager', encode(extensions.digest(v_old, 'sha256'), 'hex'))
        ON CONFLICT (phone_id) DO NOTHING;
        UPDATE public.payguard_phones SET token_hint = right(v_old, 4), updated_at = NOW()
        WHERE id = 'manager' AND token_hint IS NULL;
        -- The hash is kept; the plain-text copy goes.
        UPDATE public.app_config_sentinel SET secret_token = NULL, updated_at = NOW()
        WHERE id = 'primary'
          AND EXISTS (SELECT 1 FROM public.payguard_phone_tokens WHERE phone_id = 'manager');
    END IF;
END $$;

-- 4. Which phone received each SMS ---------------------------------------
ALTER TABLE IF EXISTS public.bank_incoming_transactions ADD COLUMN IF NOT EXISTS phone_id TEXT;
CREATE INDEX IF NOT EXISTS idx_bank_incoming_phone ON public.bank_incoming_transactions(phone_id);

-- Helper: token -> phone id (NULL when unknown). Not callable from the app.
CREATE OR REPLACE FUNCTION public.payguard_phone_for_token(p_token TEXT)
RETURNS TEXT
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
    SELECT t.phone_id
    FROM public.payguard_phone_tokens t
    JOIN public.payguard_phones p ON p.id = t.phone_id AND p.is_active
    WHERE p_token IS NOT NULL AND p_token <> ''
      AND t.token_hash = encode(extensions.digest(p_token, 'sha256'), 'hex')
    LIMIT 1;
$$;
REVOKE ALL ON FUNCTION public.payguard_phone_for_token(TEXT) FROM PUBLIC, anon, authenticated;

-- 5. ingest_bank_sms: same parsing as before, plus the phone ---------------
CREATE OR REPLACE FUNCTION public.ingest_bank_sms(
    p_provider TEXT,
    p_raw_sms TEXT,
    p_secret_token TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    clean_provider TEXT;
    clean_sms TEXT;
    extracted_ref TEXT;
    extracted_amount NUMERIC(12, 2);
    extracted_payer TEXT;
    extracted_phone TEXT;
    extracted_target TEXT;
    extracted_receipt_url TEXT;
    match_row_id TEXT;
    amount_str TEXT;
    booking_id_match TEXT;
    v_phone_id TEXT;
BEGIN
    clean_provider := lower(trim(p_provider));
    clean_sms := trim(p_raw_sms);

    IF clean_sms IS NULL OR clean_sms = '' THEN
        RETURN jsonb_build_object('success', false, 'error', 'Empty SMS content');
    END IF;

    v_phone_id := public.payguard_phone_for_token(p_secret_token);
    IF v_phone_id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'error', 'Unknown PayGuard phone token');
    END IF;

    IF clean_provider = 'telebirr' THEN
        amount_str := substring(clean_sms from '(?i)received ETB\s*([0-9,]+\.?[0-9]*)');
        IF amount_str IS NOT NULL THEN
            extracted_amount := replace(amount_str, ',', '')::NUMERIC;
        END IF;
        extracted_ref := substring(clean_sms from '(?i)transaction number is\s+([A-Za-z0-9]+)');
        extracted_payer := trim(substring(clean_sms from '(?i)from\s+([^(]+)\('));
        extracted_phone := substring(clean_sms from '\((2519[0-9*]+)\)');
        extracted_target := 'telebirr';
        extracted_receipt_url := 'https://transactioninfo.ethiotelecom.et/receipt/' || COALESCE(extracted_ref, '');
    ELSIF clean_provider = 'cbe' THEN
        amount_str := substring(clean_sms from '(?i)received ETB\s*([0-9,]+\.?[0-9]*)');
        IF amount_str IS NOT NULL THEN
            extracted_amount := replace(amount_str, ',', '')::NUMERIC;
        END IF;
        extracted_ref := substring(clean_sms from '(?i)\b(FT[0-9A-Za-z]{8,14})\b');
        IF extracted_ref IS NULL THEN
            extracted_ref := substring(clean_sms from '(?i)mbreciept\.cbe\.com\.et/([A-Za-z0-9_-]+)');
            IF extracted_ref IS NOT NULL THEN
                extracted_receipt_url := 'https://mbreciept.cbe.com.et/' || extracted_ref;
            END IF;
        ELSE
            extracted_receipt_url := 'https://mbreciept.cbe.com.et/' || extracted_ref;
        END IF;
        extracted_phone := substring(clean_sms from '(?i)from account\s+([0-9*]+)');
        extracted_payer := substring(clean_sms from '(?i)\(([A-Za-z\s]+)\)\s+to your account');
        extracted_target := substring(clean_sms from '(?i)to your account\s+([0-9*]+)');
    ELSE
        RETURN jsonb_build_object('success', false, 'error', 'Unsupported provider: ' || p_provider);
    END IF;

    -- A real SMS proves the phone is alive, even between heartbeats.
    UPDATE public.payguard_phones
    SET last_heartbeat = NOW(), last_sms_at = NOW(), updated_at = NOW()
    WHERE id = v_phone_id;

    IF extracted_ref IS NULL OR extracted_ref = '' THEN
        RETURN jsonb_build_object('success', false, 'error', 'Could not parse reference number from SMS');
    END IF;

    IF extracted_amount IS NULL OR extracted_amount <= 0 THEN
        RETURN jsonb_build_object('success', false, 'error', 'Could not parse amount from SMS');
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.bank_incoming_transactions
        WHERE lower(provider) = clean_provider AND lower(ref_no) = lower(extracted_ref)
    ) THEN
        RETURN jsonb_build_object(
            'success', true,
            'is_duplicate', true,
            'provider', clean_provider,
            'ref_no', extracted_ref,
            'amount', extracted_amount,
            'phone_id', v_phone_id
        );
    END IF;

    SELECT id::text INTO booking_id_match
    FROM public.wash_bookings
    WHERE lower(trim(COALESCE(transaction_ref, ''))) = lower(trim(extracted_ref))
    ORDER BY created_at DESC
    LIMIT 1;

    INSERT INTO public.bank_incoming_transactions (
        provider, ref_no, amount, payer_name, payer_phone, target_account,
        raw_sms, matched_booking_id, match_status, receipt_url, phone_id
    ) VALUES (
        clean_provider, extracted_ref, extracted_amount, extracted_payer, extracted_phone,
        extracted_target, clean_sms, booking_id_match,
        CASE WHEN booking_id_match IS NOT NULL THEN 'matched' ELSE 'unmatched' END,
        extracted_receipt_url, v_phone_id
    )
    RETURNING id::text INTO match_row_id;

    RETURN jsonb_build_object(
        'success', true,
        'id', match_row_id,
        'provider', clean_provider,
        'ref_no', extracted_ref,
        'amount', extracted_amount,
        'payer_name', extracted_payer,
        'matched_booking_id', booking_id_match,
        'is_matched', (booking_id_match IS NOT NULL),
        'phone_id', v_phone_id
    );
END;
$$;
GRANT EXECUTE ON FUNCTION public.ingest_bank_sms(TEXT, TEXT, TEXT) TO anon, authenticated, service_role;

-- 6. Per-phone heartbeat (the arguments the APK sends) ---------------------
DROP FUNCTION IF EXISTS public.update_sentinel_heartbeat(INT, TEXT, TEXT, TEXT, TEXT);
CREATE FUNCTION public.update_sentinel_heartbeat(
    p_battery INT,
    p_status TEXT,
    p_secret_token TEXT,
    p_device_name TEXT DEFAULT NULL,
    p_app_version TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_phone_id TEXT;
    v_name TEXT;
BEGIN
    v_phone_id := public.payguard_phone_for_token(p_secret_token);
    IF v_phone_id IS NULL THEN
        RETURN jsonb_build_object('success', false, 'error', 'Unknown PayGuard phone token');
    END IF;

    UPDATE public.payguard_phones
    SET last_heartbeat = NOW(),
        battery_level = CASE WHEN p_battery BETWEEN 0 AND 100 THEN p_battery ELSE battery_level END,
        reported_name = COALESCE(NULLIF(left(trim(p_device_name), 60), ''), reported_name),
        app_version = COALESCE(NULLIF(left(trim(p_app_version), 20), ''), app_version),
        updated_at = NOW()
    WHERE id = v_phone_id
    RETURNING display_name INTO v_name;

    RETURN jsonb_build_object('success', true, 'phone_id', v_phone_id, 'display_name', v_name);
END;
$$;
GRANT EXECUTE ON FUNCTION public.update_sentinel_heartbeat(INT, TEXT, TEXT, TEXT, TEXT) TO anon, authenticated, service_role;

-- 7. Admin sets (or replaces) a phone's token ------------------------------
CREATE OR REPLACE FUNCTION public.admin_set_payguard_token(p_phone_id TEXT, p_token TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_hash TEXT;
BEGIN
    IF NOT public.has_role(ARRAY['admin']) THEN
        RETURN jsonb_build_object('success', false, 'error', 'not_allowed');
    END IF;
    IF p_token IS NULL OR length(trim(p_token)) < 12 THEN
        RETURN jsonb_build_object('success', false, 'error', 'token_too_short');
    END IF;
    IF NOT EXISTS (SELECT 1 FROM public.payguard_phones WHERE id = p_phone_id) THEN
        RETURN jsonb_build_object('success', false, 'error', 'unknown_phone');
    END IF;

    v_hash := encode(extensions.digest(trim(p_token), 'sha256'), 'hex');
    IF EXISTS (SELECT 1 FROM public.payguard_phone_tokens WHERE token_hash = v_hash AND phone_id <> p_phone_id) THEN
        RETURN jsonb_build_object('success', false, 'error', 'token_in_use');
    END IF;

    INSERT INTO public.payguard_phone_tokens (phone_id, token_hash, set_at)
    VALUES (p_phone_id, v_hash, NOW())
    ON CONFLICT (phone_id) DO UPDATE SET token_hash = EXCLUDED.token_hash, set_at = NOW();

    UPDATE public.payguard_phones SET token_hint = right(trim(p_token), 4), updated_at = NOW()
    WHERE id = p_phone_id;

    RETURN jsonb_build_object('success', true);
END;
$$;
REVOKE ALL ON FUNCTION public.admin_set_payguard_token(TEXT, TEXT) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.admin_set_payguard_token(TEXT, TEXT) TO authenticated, service_role;

NOTIFY pgrst, 'reload schema';
