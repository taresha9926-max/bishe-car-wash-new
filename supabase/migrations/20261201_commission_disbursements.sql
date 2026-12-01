-- ====================================================================
-- BISHE Car Wash — washer commission payout records, per desk
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_staff).
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- The Cashier and the Operational Manager each disburse commission on the payments
-- THEY collected. One row per station day per desk ('cashier' or 'manager').
-- The desk only records the payout; the money is paid later by the Accountant /
-- Admin on payroll.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.commission_disbursements (
    id TEXT PRIMARY KEY,                                -- e.g. 2026-12-01-cashier
    shift_date DATE NOT NULL,                           -- station day
    desk TEXT NOT NULL,                                 -- 'cashier' or 'manager'
    pool_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    washer_shares JSONB NOT NULL DEFAULT '{}'::jsonb,   -- washer id -> amount
    disbursed_by TEXT,
    disbursed_by_role TEXT,
    disbursed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- An earlier draft of this script used a 'shift' column ('day'/'night'). Upgrade it.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns
               WHERE table_schema = 'public' AND table_name = 'commission_disbursements' AND column_name = 'shift')
       AND NOT EXISTS (SELECT 1 FROM information_schema.columns
               WHERE table_schema = 'public' AND table_name = 'commission_disbursements' AND column_name = 'desk') THEN
        ALTER TABLE public.commission_disbursements DROP CONSTRAINT IF EXISTS commission_disbursements_shift_check;
        ALTER TABLE public.commission_disbursements DROP CONSTRAINT IF EXISTS commission_disbursements_shift_date_shift_key;
        ALTER TABLE public.commission_disbursements RENAME COLUMN shift TO desk;
        UPDATE public.commission_disbursements SET desk = 'cashier' WHERE desk = 'day';
        UPDATE public.commission_disbursements SET desk = 'manager' WHERE desk = 'night';
        UPDATE public.commission_disbursements SET id = replace(replace(id, '-day', '-cashier'), '-night', '-manager');
    END IF;
END $$;

ALTER TABLE public.commission_disbursements DROP CONSTRAINT IF EXISTS commission_disbursements_desk_check;
ALTER TABLE public.commission_disbursements ADD CONSTRAINT commission_disbursements_desk_check
    CHECK (desk IN ('cashier', 'manager'));
CREATE UNIQUE INDEX IF NOT EXISTS commission_disbursements_date_desk_uidx
    ON public.commission_disbursements (shift_date, desk);
CREATE INDEX IF NOT EXISTS idx_commission_disbursements_date ON public.commission_disbursements (shift_date DESC);

ALTER TABLE public.commission_disbursements ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.commission_disbursements FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.commission_disbursements TO authenticated;
GRANT ALL ON public.commission_disbursements TO service_role;

DROP POLICY IF EXISTS commission_disbursements_read ON public.commission_disbursements;
DROP POLICY IF EXISTS commission_disbursements_insert ON public.commission_disbursements;
DROP POLICY IF EXISTS commission_disbursements_update ON public.commission_disbursements;
DROP POLICY IF EXISTS commission_disbursements_admin_delete ON public.commission_disbursements;

-- Every staff role can see payouts (Accountant / Admin pay them on payroll).
CREATE POLICY commission_disbursements_read ON public.commission_disbursements
    FOR SELECT TO authenticated USING (public.is_staff());
-- The station desks record payouts (admin always passes has_role).
CREATE POLICY commission_disbursements_insert ON public.commission_disbursements
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
CREATE POLICY commission_disbursements_update ON public.commission_disbursements
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager']))
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
-- Only admin can remove a payout record.
CREATE POLICY commission_disbursements_admin_delete ON public.commission_disbursements
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));
