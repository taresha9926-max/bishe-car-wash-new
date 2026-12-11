-- ====================================================================
-- BISHE Car Wash — Secondary Admin requests waiting for the Super Admin
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_super_admin).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- When a Secondary Admin (an Admin login that is not the Super Admin) adds or edits
-- staff, salaries, prices, shop items, recipes, missed cars, ... the change is saved
-- here as a request. The Super Admin sees it on any device and approves or rejects it;
-- only then is the change made. Requests are never deleted (history of who asked what).
-- Login / PIN changes are NOT saved here (a PIN must never be stored in a table).
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.pending_approvals (
    id TEXT PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    action_type TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    payload JSONB NOT NULL DEFAULT '{}'::jsonb,
    requested_by TEXT,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    decided_at TIMESTAMPTZ,
    decided_by TEXT
);
CREATE INDEX IF NOT EXISTS idx_pending_approvals_status ON public.pending_approvals (status, created_at DESC);

ALTER TABLE public.pending_approvals ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.pending_approvals FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.pending_approvals TO authenticated;
REVOKE DELETE ON public.pending_approvals FROM authenticated;
GRANT ALL ON public.pending_approvals TO service_role;

DROP POLICY IF EXISTS pending_approvals_read ON public.pending_approvals;
DROP POLICY IF EXISTS pending_approvals_insert ON public.pending_approvals;
DROP POLICY IF EXISTS pending_approvals_decide ON public.pending_approvals;
-- Admins (Super Admin and Secondary Admin) see the requests.
CREATE POLICY pending_approvals_read ON public.pending_approvals
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['admin']));
-- An Admin files a request; it always starts as pending.
CREATE POLICY pending_approvals_insert ON public.pending_approvals
    FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['admin']) AND status = 'pending');
-- Only the Super Admin approves or rejects.
CREATE POLICY pending_approvals_decide ON public.pending_approvals
    FOR UPDATE TO authenticated
    USING (public.is_super_admin())
    WITH CHECK (public.is_super_admin());

SELECT 'pending_approvals' AS table_name, COUNT(*) AS rows FROM public.pending_approvals;
