-- ====================================================================
-- BISHE Car Wash — Cash a Cashier keeps after closing ("Keep with me")
-- Migration: 20261219_held_cash.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- At closing the Cashier may keep the cash above her float and settle it later:
--   * deposit it to the owner's, the Manager's or Brighten's account (photo required), or
--   * add it to her next closing (then hand it over as usual).
-- It is overdue at the end of her next day's shift. Records are never deleted.
-- The deposit photo is read only when someone opens it.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.held_cash (
    id TEXT PRIMARY KEY,
    closing_id TEXT,
    held_by TEXT NOT NULL,
    held_by_role TEXT NOT NULL DEFAULT 'cashier',
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    held_since TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    reason TEXT,
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'settled')),
    settled_how TEXT CHECK (settled_how IN ('deposit', 'next_closing')),
    settled_to TEXT CHECK (settled_to IN ('owner', 'manager', 'brighten')),
    settled_ref TEXT,
    proof_image TEXT,
    settled_at TIMESTAMPTZ,
    settled_by TEXT
);
CREATE INDEX IF NOT EXISTS idx_held_cash_status ON public.held_cash (status, held_since DESC);

ALTER TABLE public.held_cash ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.held_cash FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.held_cash TO authenticated;
REVOKE DELETE ON public.held_cash FROM authenticated;
GRANT ALL ON public.held_cash TO service_role;

DROP POLICY IF EXISTS held_cash_read ON public.held_cash;
DROP POLICY IF EXISTS held_cash_insert ON public.held_cash;
DROP POLICY IF EXISTS held_cash_settle ON public.held_cash;
-- Desks, Admin and Accountant see it.
CREATE POLICY held_cash_read ON public.held_cash
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['cashier', 'manager', 'admin', 'accountant']));
-- The desk records the cash it keeps.
CREATE POLICY held_cash_insert ON public.held_cash
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
-- The desk (or the Admin) settles it.
CREATE POLICY held_cash_settle ON public.held_cash
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager', 'admin']))
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager', 'admin']));

SELECT 'held_cash' AS table_name, COUNT(*) AS rows FROM public.held_cash;
