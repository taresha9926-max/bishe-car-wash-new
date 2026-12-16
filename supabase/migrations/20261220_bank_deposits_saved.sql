-- ====================================================================
-- BISHE Car Wash — Bank deposits are saved (they were kept only in the app's memory)
-- Migration: 20261220_bank_deposits_saved.sql
-- Run AFTER 20261113_financial_engine_handovers_and_vat.sql and 20261201_role_based_rls.sql.
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds columns only; changes no station data.
--
-- The app now saves every bank deposit (Money tab, and "Bank deposit" at closing) here.
-- A deposit made at closing may have no slip photo yet, so the photo becomes optional.
-- Lists read has_photo only; the photo itself is read when someone opens it.
-- Access stays as set in 20261201 (desks and Accountant read/write; Admin everything).
-- ====================================================================

ALTER TABLE public.bank_deposits ALTER COLUMN bank_slip_photo_url DROP NOT NULL;
ALTER TABLE public.bank_deposits ADD COLUMN IF NOT EXISTS account_key TEXT;
ALTER TABLE public.bank_deposits ADD COLUMN IF NOT EXISTS account_name TEXT;
ALTER TABLE public.bank_deposits ADD COLUMN IF NOT EXISTS has_photo BOOLEAN NOT NULL DEFAULT FALSE;
CREATE INDEX IF NOT EXISTS idx_bank_deposits_created ON public.bank_deposits (created_at DESC);

SELECT column_name FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'bank_deposits'
  AND column_name IN ('account_key', 'account_name', 'has_photo')
ORDER BY column_name;
