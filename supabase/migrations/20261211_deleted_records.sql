-- ====================================================================
-- BISHE Car Wash — deletion notes for records the Super Admin deletes by mistake
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_super_admin).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- When the Super Admin deletes a car, carpet, shower entry or retail sale that was
-- recorded by mistake, the record itself is removed from the app and every total.
-- A short note stays here (who, when, what, how much, why, what was undone), so the
-- Admin and the Accountant can always see that money was removed and why.
-- Notes can be added (Super Admin only) and read; never edited or deleted.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.deleted_records (
    id TEXT PRIMARY KEY,
    deleted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_by TEXT NOT NULL,
    record_kind TEXT NOT NULL CHECK (record_kind IN ('car', 'carpet', 'retail', 'shower')),
    record_id TEXT NOT NULL,
    label TEXT,
    amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    payment_method TEXT,
    collected_by_role TEXT,
    record_at TIMESTAMPTZ,
    reason TEXT NOT NULL CHECK (length(trim(reason)) > 0),
    undone TEXT,
    snapshot JSONB
);
CREATE INDEX IF NOT EXISTS idx_deleted_records_deleted ON public.deleted_records (deleted_at DESC);

ALTER TABLE public.deleted_records ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.deleted_records FROM anon;
GRANT SELECT, INSERT ON public.deleted_records TO authenticated;
REVOKE UPDATE, DELETE ON public.deleted_records FROM authenticated;
GRANT ALL ON public.deleted_records TO service_role;

DROP POLICY IF EXISTS deleted_records_read ON public.deleted_records;
DROP POLICY IF EXISTS deleted_records_insert ON public.deleted_records;
-- Admin (super admin passes) and Accountant read the notes.
CREATE POLICY deleted_records_read ON public.deleted_records
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['accountant']));
-- Only the Super Admin deletes records, so only the Super Admin writes notes.
CREATE POLICY deleted_records_insert ON public.deleted_records
    FOR INSERT TO authenticated WITH CHECK (public.is_super_admin());

SELECT 'deleted_records' AS table_name, COUNT(*) AS rows FROM public.deleted_records;
