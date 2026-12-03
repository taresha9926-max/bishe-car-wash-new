-- ====================================================================
-- BISHE Car Wash — washer attendance per shift
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_staff).
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- Who is at work right now, marked by the Cashier / Manager when a washer leaves
-- or comes back. Start Wash copies this list onto the car (inside the booking's
-- details), and that car's commission is shared by those washers only.
-- One row per station day per washer; the app always writes shift = 'day'
-- ('night' is allowed but no longer used). A washer with no row counts as present.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.washer_shift_attendance (
    id TEXT PRIMARY KEY,                              -- e.g. 2026-12-01-day-w3
    shift_date DATE NOT NULL,                         -- station day
    shift TEXT NOT NULL CHECK (shift IN ('day', 'night')),
    washer_id TEXT NOT NULL,
    is_present BOOLEAN NOT NULL DEFAULT TRUE,
    updated_by TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS washer_shift_attendance_day_shift_washer_uidx
    ON public.washer_shift_attendance (shift_date, shift, washer_id);
CREATE INDEX IF NOT EXISTS idx_washer_shift_attendance_date
    ON public.washer_shift_attendance (shift_date DESC);

ALTER TABLE public.washer_shift_attendance ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.washer_shift_attendance FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.washer_shift_attendance TO authenticated;
GRANT ALL ON public.washer_shift_attendance TO service_role;

DROP POLICY IF EXISTS washer_shift_attendance_read ON public.washer_shift_attendance;
DROP POLICY IF EXISTS washer_shift_attendance_insert ON public.washer_shift_attendance;
DROP POLICY IF EXISTS washer_shift_attendance_update ON public.washer_shift_attendance;
DROP POLICY IF EXISTS washer_shift_attendance_admin_delete ON public.washer_shift_attendance;

-- Every staff role can see attendance (Accountant / Admin pay commission on payroll).
CREATE POLICY washer_shift_attendance_read ON public.washer_shift_attendance
    FOR SELECT TO authenticated USING (public.is_staff());
-- The station desks mark attendance (admin always passes has_role).
CREATE POLICY washer_shift_attendance_insert ON public.washer_shift_attendance
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
CREATE POLICY washer_shift_attendance_update ON public.washer_shift_attendance
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager']))
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
-- Only admin can remove an attendance record.
CREATE POLICY washer_shift_attendance_admin_delete ON public.washer_shift_attendance
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));
