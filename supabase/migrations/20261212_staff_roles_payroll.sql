-- ====================================================================
-- BISHE Car Wash — staff roles clean-up + monthly payroll for all staff
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_super_admin).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Deletes nothing.
--
-- 1. Staff & payroll list roles (staff_members.role, plain text). This is NOT the
--    login list: logins (staff_profiles / PINs) are not touched.
--    - 'leadDetailer' becomes 'washer' (seniority share and salary stay the same),
--      because only staff saved as Washer count as washers now.
--    - 'admin' becomes 'operationalManager'.
-- 2. New table salary_payments: one row per staff member per month, recorded by the
--    Accountant (or the Super Admin) when the salary (+ washer commission) is paid.
-- ====================================================================

-- 1a. Check first: these rows will change.
SELECT id, name, role AS role_now,
       CASE WHEN lower(replace(role, ' ', '')) IN ('leaddetailer', 'lead_detailer') THEN 'washer'
            ELSE 'operationalManager' END AS role_after
FROM public.staff_members
WHERE lower(replace(role, ' ', '')) IN ('leaddetailer', 'lead_detailer', 'admin');

-- 1b. Change only the role text.
UPDATE public.staff_members SET role = 'washer'
WHERE lower(replace(role, ' ', '')) IN ('leaddetailer', 'lead_detailer');

UPDATE public.staff_members SET role = 'operationalManager'
WHERE lower(trim(role)) = 'admin';

-- 2. Monthly salary payments.
CREATE TABLE IF NOT EXISTS public.salary_payments (
    id TEXT PRIMARY KEY,                          -- e.g. 2026-12-<staff id>
    pay_month DATE NOT NULL,                      -- first day of the month
    staff_id TEXT NOT NULL,
    staff_name TEXT NOT NULL,
    staff_role TEXT,
    base_salary NUMERIC(12, 2) NOT NULL DEFAULT 0,
    commission NUMERIC(12, 2) NOT NULL DEFAULT 0, -- washers only
    deductions NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (deductions >= 0),
    deduction_note TEXT,
    net_paid NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (net_paid >= 0),
    method TEXT NOT NULL CHECK (method IN ('cash', 'bank')),
    paid_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    paid_by TEXT,
    UNIQUE (pay_month, staff_id)
);
CREATE INDEX IF NOT EXISTS idx_salary_payments_month ON public.salary_payments (pay_month DESC);

ALTER TABLE public.salary_payments ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.salary_payments FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.salary_payments TO authenticated;
REVOKE DELETE ON public.salary_payments FROM authenticated;
GRANT ALL ON public.salary_payments TO service_role;

DROP POLICY IF EXISTS salary_payments_read ON public.salary_payments;
DROP POLICY IF EXISTS salary_payments_insert ON public.salary_payments;
DROP POLICY IF EXISTS salary_payments_update ON public.salary_payments;
-- Accountant and Admin read the payroll.
CREATE POLICY salary_payments_read ON public.salary_payments
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['accountant']));
-- Accountant or Super Admin record / correct a payment (a secondary admin cannot).
CREATE POLICY salary_payments_insert ON public.salary_payments
    FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['accountant'])
                AND (public.is_super_admin() OR NOT public.has_role(ARRAY['admin'])));
CREATE POLICY salary_payments_update ON public.salary_payments
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['accountant'])
           AND (public.is_super_admin() OR NOT public.has_role(ARRAY['admin'])))
    WITH CHECK (public.has_role(ARRAY['accountant'])
                AND (public.is_super_admin() OR NOT public.has_role(ARRAY['admin'])));

-- Check: roles now in the staff list, and the new table.
SELECT role, COUNT(*) AS staff FROM public.staff_members GROUP BY role ORDER BY role;
SELECT 'salary_payments' AS table_name, COUNT(*) AS rows FROM public.salary_payments;
