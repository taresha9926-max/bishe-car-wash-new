-- ====================================================================
-- BISHE Car Wash — The Admin's monthly expenses
-- Migration: 20261217_monthly_expenses.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- One row per month and expense (house rent, chemicals, government tax, misc).
-- VAT is not stored here: the app works it out (15% of the station money that reached
-- Brighten's accounts). The washers carry 25% of the month's expenses (VAT included),
-- shared equally among them, taken off their car shares before their rate is applied.
-- Rows are never deleted (set the amount to 0 instead).
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.monthly_expenses (
    month DATE NOT NULL,                 -- first day of the month
    category TEXT NOT NULL CHECK (category IN ('rent', 'chemicals', 'gov_tax', 'misc')),
    amount NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (amount >= 0),
    note TEXT,
    updated_by TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (month, category)
);

ALTER TABLE public.monthly_expenses ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.monthly_expenses FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.monthly_expenses TO authenticated;
REVOKE DELETE ON public.monthly_expenses FROM authenticated;
GRANT ALL ON public.monthly_expenses TO service_role;

DROP POLICY IF EXISTS monthly_expenses_read ON public.monthly_expenses;
DROP POLICY IF EXISTS monthly_expenses_insert ON public.monthly_expenses;
DROP POLICY IF EXISTS monthly_expenses_update ON public.monthly_expenses;
-- Admin and Accountant see the expenses.
CREATE POLICY monthly_expenses_read ON public.monthly_expenses
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['admin', 'accountant']));
-- Only the Admin enters them (a Secondary Admin's change waits for the Super Admin in the app).
CREATE POLICY monthly_expenses_insert ON public.monthly_expenses
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY monthly_expenses_update ON public.monthly_expenses
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin']))
    WITH CHECK (public.has_role(ARRAY['admin']));

SELECT 'monthly_expenses' AS table_name, COUNT(*) AS rows FROM public.monthly_expenses;
