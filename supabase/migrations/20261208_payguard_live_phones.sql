-- ====================================================================
-- BISHE Car Wash — PayGuard: the three REAL receiving phones (LIVE)
-- Run on the LIVE project (siioobajphmwzwwarlrr) AFTER
-- 20261206_payguard_phones.sql.  Do NOT run on TEST (TEST uses test numbers).
--
-- Sets the real Telebirr / CBE numbers for Manager, Brighten and Owner.
-- Safe to run more than once. It only adds or updates these three
-- payguard_phones rows; it does not touch tokens, SMS or any station data.
-- ====================================================================
INSERT INTO public.payguard_phones (id, display_name, telebirr_phone, cbe_account, sort_order)
VALUES ('manager',  'Manager',  '0914791404', '1000553951384', 1),
       ('brighten', 'Brighten', '0983948888', '1000809159179', 2),
       ('owner',    'Owner',    '0910046553', '1000373641457', 3)
ON CONFLICT (id) DO UPDATE
SET display_name   = EXCLUDED.display_name,
    telebirr_phone = EXCLUDED.telebirr_phone,
    cbe_account    = EXCLUDED.cbe_account,
    sort_order     = EXCLUDED.sort_order,
    updated_at     = NOW();

NOTIFY pgrst, 'reload schema';
