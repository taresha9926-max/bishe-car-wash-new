-- ====================================================================
-- BISHE Car Wash — Purchases the Storekeeper signs for + write-off requests
-- Migration: 20261222_stock_purchases_writeoffs.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role and is_super_admin).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates two new tables; changes no station data.
--
-- 1. stock_purchases: the Admin records what was bought (items, quantities, cost, supplier,
--    invoice photo). The stock goes up only when the Storekeeper counts the delivery and
--    signs for it. A count different from the purchase is kept on the row for the Admin.
-- 2. stock_write_offs: the Storekeeper asks to write off stock (damaged, expired, lost) or
--    take an item out of use. Only the Super Admin approves or rejects.
-- Rows are never deleted.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.stock_purchases (
    id TEXT PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by TEXT,
    supplier TEXT NOT NULL DEFAULT '',
    note TEXT NOT NULL DEFAULT '',
    lines JSONB NOT NULL DEFAULT '[]'::jsonb,
    has_invoice BOOLEAN NOT NULL DEFAULT FALSE,
    invoice_photo TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'received')),
    received_at TIMESTAMPTZ,
    received_by TEXT,
    receive_note TEXT
);
CREATE INDEX IF NOT EXISTS idx_stock_purchases_status ON public.stock_purchases (status, created_at DESC);

ALTER TABLE public.stock_purchases ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.stock_purchases FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.stock_purchases TO authenticated;
REVOKE DELETE ON public.stock_purchases FROM authenticated;
GRANT ALL ON public.stock_purchases TO service_role;

DROP POLICY IF EXISTS stock_purchases_read ON public.stock_purchases;
DROP POLICY IF EXISTS stock_purchases_insert ON public.stock_purchases;
DROP POLICY IF EXISTS stock_purchases_update ON public.stock_purchases;
-- Storekeeper, Admin and Accountant see the purchases.
CREATE POLICY stock_purchases_read ON public.stock_purchases
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['storekeeper', 'admin', 'accountant']));
-- Only the Admin records a purchase, and it starts as pending.
CREATE POLICY stock_purchases_insert ON public.stock_purchases
    FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['admin']) AND status = 'pending');
-- The Storekeeper signs for a delivery (the Admin can too).
CREATE POLICY stock_purchases_update ON public.stock_purchases
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['storekeeper', 'admin']))
    WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']));

CREATE TABLE IF NOT EXISTS public.stock_write_offs (
    id TEXT PRIMARY KEY,
    item_id TEXT NOT NULL,
    item_name TEXT NOT NULL,
    unit TEXT NOT NULL DEFAULT '',
    qty NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (qty >= 0),
    unit_cost NUMERIC(12, 2) NOT NULL DEFAULT 0,
    take_out_of_use BOOLEAN NOT NULL DEFAULT FALSE,
    reason TEXT NOT NULL DEFAULT '',
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    requested_by TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    decided_at TIMESTAMPTZ,
    decided_by TEXT
);
CREATE INDEX IF NOT EXISTS idx_stock_write_offs_status ON public.stock_write_offs (status, requested_at DESC);

ALTER TABLE public.stock_write_offs ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.stock_write_offs FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.stock_write_offs TO authenticated;
REVOKE DELETE ON public.stock_write_offs FROM authenticated;
GRANT ALL ON public.stock_write_offs TO service_role;

DROP POLICY IF EXISTS stock_write_offs_read ON public.stock_write_offs;
DROP POLICY IF EXISTS stock_write_offs_insert ON public.stock_write_offs;
DROP POLICY IF EXISTS stock_write_offs_decide ON public.stock_write_offs;
CREATE POLICY stock_write_offs_read ON public.stock_write_offs
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['storekeeper', 'admin', 'accountant']));
-- The Storekeeper (or an Admin) files a request; it always starts as pending.
CREATE POLICY stock_write_offs_insert ON public.stock_write_offs
    FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']) AND status = 'pending');
-- Only the Super Admin approves or rejects.
CREATE POLICY stock_write_offs_decide ON public.stock_write_offs
    FOR UPDATE TO authenticated
    USING (public.is_super_admin())
    WITH CHECK (public.is_super_admin());

SELECT 'stock_purchases' AS table_name, COUNT(*) AS rows FROM public.stock_purchases
UNION ALL
SELECT 'stock_write_offs', COUNT(*) FROM public.stock_write_offs;
