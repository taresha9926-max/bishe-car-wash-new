-- ====================================================================
-- BISHE Car Wash — missed cars (washed and paid, but never registered)
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_staff).
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- The Cashier / Operational Manager reports a missed car (same day); the Admin
-- approves or rejects it after checking (e.g. CCTV). An approved request becomes
-- a normal paid booking dated on the day it was washed.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.missed_car_requests (
    id TEXT PRIMARY KEY,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    requested_by TEXT,
    requested_role TEXT NOT NULL CHECK (requested_role IN ('cashier', 'manager', 'admin')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    plate TEXT NOT NULL,
    is_carpet BOOLEAN NOT NULL DEFAULT FALSE,
    package_id TEXT,
    package_name TEXT,
    car_type TEXT,
    price NUMERIC(12, 2) NOT NULL DEFAULT 0,
    tip NUMERIC(12, 2) NOT NULL DEFAULT 0,
    washed_at TIMESTAMPTZ NOT NULL,
    payment_method TEXT NOT NULL,
    received_by TEXT NOT NULL CHECK (received_by IN ('cashier', 'manager', 'admin_bank')),
    transaction_ref TEXT,
    washer_ids JSONB NOT NULL DEFAULT '[]'::jsonb,
    reason TEXT,
    decided_by TEXT,
    decided_at TIMESTAMPTZ,
    decision_note TEXT,
    booking_id TEXT
);

CREATE INDEX IF NOT EXISTS idx_missed_car_requests_created
    ON public.missed_car_requests (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_missed_car_requests_status
    ON public.missed_car_requests (status);

ALTER TABLE public.missed_car_requests ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.missed_car_requests FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.missed_car_requests TO authenticated;
GRANT ALL ON public.missed_car_requests TO service_role;

DROP POLICY IF EXISTS missed_car_requests_read ON public.missed_car_requests;
DROP POLICY IF EXISTS missed_car_requests_insert ON public.missed_car_requests;
DROP POLICY IF EXISTS missed_car_requests_admin_update ON public.missed_car_requests;
DROP POLICY IF EXISTS missed_car_requests_admin_delete ON public.missed_car_requests;

-- Every staff role can see requests (desks see their own reports and the decision).
CREATE POLICY missed_car_requests_read ON public.missed_car_requests
    FOR SELECT TO authenticated USING (public.is_staff());
-- The station desks report (admin always passes has_role). New reports start pending.
CREATE POLICY missed_car_requests_insert ON public.missed_car_requests
    FOR INSERT TO authenticated
    WITH CHECK (
        public.has_role(ARRAY['cashier', 'manager'])
        AND (status = 'pending' OR public.has_role(ARRAY['admin']))
    );
-- Only the Admin approves / rejects.
CREATE POLICY missed_car_requests_admin_update ON public.missed_car_requests
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin']))
    WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY missed_car_requests_admin_delete ON public.missed_car_requests
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));
