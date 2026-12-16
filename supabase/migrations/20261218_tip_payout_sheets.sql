-- ====================================================================
-- BISHE Car Wash — Signed tips payroll sheets
-- Migration: 20261218_tip_payout_sheets.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- At closing the Cashier / Manager prints the day's tips payroll (one line per washer),
-- pays each washer in cash, has them sign, and uploads a photo of the signed sheet.
-- Only then are those tips shown as paid. Sheets are never deleted (proof of payment).
-- The photo is read only when someone opens it (lists never load it).
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.tip_payout_sheets (
    id TEXT PRIMARY KEY,
    shift_date DATE NOT NULL,
    desk TEXT NOT NULL CHECK (desk IN ('cashier', 'manager')),
    washer_tips JSONB NOT NULL DEFAULT '{}'::jsonb,   -- washer id -> amount paid
    booking_ids JSONB NOT NULL DEFAULT '[]'::jsonb,   -- cars whose tips this sheet paid
    total NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (total >= 0),
    sheet_image TEXT NOT NULL,                        -- photo of the signed sheet
    paid_by TEXT NOT NULL,
    paid_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_tip_payout_sheets_date ON public.tip_payout_sheets (shift_date DESC);

ALTER TABLE public.tip_payout_sheets ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.tip_payout_sheets FROM anon;
GRANT SELECT, INSERT ON public.tip_payout_sheets TO authenticated;
REVOKE UPDATE, DELETE ON public.tip_payout_sheets FROM authenticated;
GRANT ALL ON public.tip_payout_sheets TO service_role;

DROP POLICY IF EXISTS tip_payout_sheets_read ON public.tip_payout_sheets;
DROP POLICY IF EXISTS tip_payout_sheets_insert ON public.tip_payout_sheets;
-- Desks, Admin and Accountant see the sheets.
CREATE POLICY tip_payout_sheets_read ON public.tip_payout_sheets
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['cashier', 'manager', 'admin', 'accountant']));
-- The desks record the sheet of the tips they paid.
CREATE POLICY tip_payout_sheets_insert ON public.tip_payout_sheets
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));

SELECT 'tip_payout_sheets' AS table_name, COUNT(*) AS rows FROM public.tip_payout_sheets;
