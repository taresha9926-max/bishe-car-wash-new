-- ====================================================================
-- BISHE Car Wash — new pay rules, step 1: tips paid in cash at closing
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds one column; changes no station data.
--
-- commission_disbursements.washer_tips: per washer, the tips the desk paid in cash
-- at closing (from 15 Dec 2026). washer_shares then holds commission only, which the
-- Accountant pays on the monthly payroll.
-- ====================================================================

ALTER TABLE public.commission_disbursements
    ADD COLUMN IF NOT EXISTS washer_tips JSONB NOT NULL DEFAULT '{}'::jsonb;

-- Check: 1 = the column exists.
SELECT COUNT(*) AS washer_tips_column
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'commission_disbursements' AND column_name = 'washer_tips';
