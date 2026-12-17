-- ====================================================================
-- BISHE Car Wash — Retail desk stock cards + extra monthly expense lines
-- Migration: 20261221_retail_desk_cards_expenses.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role) and 20261217_monthly_expenses.sql.
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table and widens one check; changes no station data.
--
-- 1. retail_desk_cards: the retail items the Storekeeper hands to the Cashier / Manager to sell.
--    The desk signs the line, sells from it, and confirms the list at closing with the
--    Storekeeper's code. Unsold items go back to the store, a difference is a shortage.
--    Rows are never deleted.
-- 2. monthly_expenses: the Admin can also edit the VAT (category 'vat') and add his own lines
--    (category 'custom_<n>', the label is saved in note).
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.retail_desk_cards (
    id TEXT PRIMARY KEY,
    desk TEXT NOT NULL CHECK (desk IN ('cashier', 'manager')),
    item_id TEXT NOT NULL,
    item_name TEXT NOT NULL,
    unit TEXT NOT NULL DEFAULT 'pcs',
    qty_taken INTEGER NOT NULL CHECK (qty_taken > 0),
    qty_sold INTEGER NOT NULL DEFAULT 0 CHECK (qty_sold >= 0),
    qty_returned INTEGER NOT NULL DEFAULT 0 CHECK (qty_returned >= 0),
    unit_cost NUMERIC(12, 2) NOT NULL DEFAULT 0,
    issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    issued_by TEXT,
    signed_by TEXT,
    signed_at TIMESTAMPTZ,
    confirm_otp TEXT,
    status TEXT NOT NULL DEFAULT 'issued' CHECK (status IN ('issued', 'signed', 'confirmed')),
    confirmed_at TIMESTAMPTZ,
    confirmed_by TEXT,
    shortage INTEGER NOT NULL DEFAULT 0,
    return_applied BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE INDEX IF NOT EXISTS idx_retail_desk_cards_status ON public.retail_desk_cards (status, issued_at DESC);

ALTER TABLE public.retail_desk_cards ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.retail_desk_cards FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.retail_desk_cards TO authenticated;
REVOKE DELETE ON public.retail_desk_cards FROM authenticated;
GRANT ALL ON public.retail_desk_cards TO service_role;

DROP POLICY IF EXISTS retail_desk_cards_read ON public.retail_desk_cards;
DROP POLICY IF EXISTS retail_desk_cards_insert ON public.retail_desk_cards;
DROP POLICY IF EXISTS retail_desk_cards_update ON public.retail_desk_cards;
-- Desks, Storekeeper, Admin and Accountant see the cards.
CREATE POLICY retail_desk_cards_read ON public.retail_desk_cards
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin', 'accountant']));
-- The Storekeeper hands items to a desk.
CREATE POLICY retail_desk_cards_insert ON public.retail_desk_cards
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']));
-- The desk signs / sells / confirms; the Storekeeper sets the closing code and applies returns.
CREATE POLICY retail_desk_cards_update ON public.retail_desk_cards
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin']))
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin']));

-- Extra monthly expense lines + editable VAT.
ALTER TABLE public.monthly_expenses DROP CONSTRAINT IF EXISTS monthly_expenses_category_check;
ALTER TABLE public.monthly_expenses ADD CONSTRAINT monthly_expenses_category_check
    CHECK (category IN ('rent', 'chemicals', 'gov_tax', 'misc', 'vat') OR category LIKE 'custom\_%');

SELECT 'retail_desk_cards' AS table_name, COUNT(*) AS rows FROM public.retail_desk_cards;
