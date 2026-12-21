-- ====================================================================
-- BISHE Car Wash — The owner confirms the Manager's transfers
-- Migration: 20261231_transfer_confirmation.sql
-- Run AFTER 20261216_account_transfers.sql.
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds four columns to account_transfers; changes no
-- other data.
--
-- The Manager records money he sent from his account to the owner's account and/or
-- Brighten's account (optionally with a photo). Each transfer now shows "Needs
-- confirmation" until the Admin (owner) marks it Received or Not received. A transfer
-- marked Not received is left out of the sent totals and of Brighten's VAT.
-- Transfers recorded before this change also start as "Needs confirmation".
-- Only the Admin may change a transfer (policy account_transfers_fix, unchanged).
-- ====================================================================

ALTER TABLE public.account_transfers ADD COLUMN IF NOT EXISTS confirm_status TEXT NOT NULL DEFAULT 'pending';
ALTER TABLE public.account_transfers ADD COLUMN IF NOT EXISTS confirmed_by TEXT;
ALTER TABLE public.account_transfers ADD COLUMN IF NOT EXISTS confirmed_at TIMESTAMPTZ;
-- A reference to the photo in the private Storage bucket "photos" (never the picture).
ALTER TABLE public.account_transfers ADD COLUMN IF NOT EXISTS proof_photo TEXT;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'account_transfers_confirm_status_check') THEN
        ALTER TABLE public.account_transfers ADD CONSTRAINT account_transfers_confirm_status_check
            CHECK (confirm_status IN ('pending', 'received', 'notReceived'));
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_account_transfers_pending
    ON public.account_transfers (transfer_at DESC) WHERE confirm_status = 'pending';

-- Check: transfers by status.
SELECT confirm_status, COUNT(*) AS transfers, COALESCE(SUM(amount), 0) AS amount
  FROM public.account_transfers GROUP BY confirm_status ORDER BY confirm_status;
