-- ====================================================================
-- BISHE Car Wash — Money the Manager sends on from his own account
-- Migration: 20261216_account_transfers.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- Customers may pay into the Manager's CBE/Telebirr. The Manager sends that money
-- on to the owner's personal account (no VAT) and/or Brighten's account (15% VAT
-- on what Brighten receives). Each transfer he makes is recorded here. Records are
-- never deleted (history); only the Admin may correct one.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.account_transfers (
    id TEXT PRIMARY KEY,
    transfer_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    from_account TEXT NOT NULL DEFAULT 'manager' CHECK (from_account IN ('manager')),
    to_account TEXT NOT NULL CHECK (to_account IN ('owner', 'brighten')),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    method TEXT NOT NULL DEFAULT 'telebirr',
    reference TEXT,
    recorded_by TEXT NOT NULL,
    recorded_by_role TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_account_transfers_at ON public.account_transfers (transfer_at DESC);

ALTER TABLE public.account_transfers ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.account_transfers FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.account_transfers TO authenticated;
REVOKE DELETE ON public.account_transfers FROM authenticated;
GRANT ALL ON public.account_transfers TO service_role;

DROP POLICY IF EXISTS account_transfers_read ON public.account_transfers;
DROP POLICY IF EXISTS account_transfers_insert ON public.account_transfers;
DROP POLICY IF EXISTS account_transfers_fix ON public.account_transfers;
-- Manager, Admin and Accountant see the transfers.
CREATE POLICY account_transfers_read ON public.account_transfers
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['manager', 'admin', 'accountant']));
-- The Manager (or the Admin for him) records a transfer.
CREATE POLICY account_transfers_insert ON public.account_transfers
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['manager', 'admin']));
-- Only the Admin corrects a transfer.
CREATE POLICY account_transfers_fix ON public.account_transfers
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin']))
    WITH CHECK (public.has_role(ARRAY['admin']));

SELECT 'account_transfers' AS table_name, COUNT(*) AS rows FROM public.account_transfers;
