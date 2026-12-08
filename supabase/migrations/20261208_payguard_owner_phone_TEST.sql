-- ====================================================================
-- BISHE Car Wash — PayGuard: third receiving phone "Owner"
-- TEST PROJECT ONLY (zqruekctbxsbqqfijfbv). Uses the owner's personal
-- test number. For LIVE, the number below is replaced with the real
-- owner phone's numbers before running.
--
-- Run AFTER 20261206_payguard_phones.sql. Safe to run more than once.
-- It only adds or updates the 'owner' row; nothing is deleted.
-- ====================================================================
INSERT INTO public.payguard_phones (id, display_name, telebirr_phone, cbe_account, sort_order)
VALUES ('owner', 'Owner', '0990308430', NULL, 3)
ON CONFLICT (id) DO UPDATE
SET display_name = EXCLUDED.display_name,
    telebirr_phone = EXCLUDED.telebirr_phone,
    cbe_account = EXCLUDED.cbe_account,
    updated_at = NOW();

NOTIFY pgrst, 'reload schema';
