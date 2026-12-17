-- ====================================================================
-- BISHE Car Wash — Storekeeper daily closing
-- Migration: 20261223_storekeeper_closings.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one new table; changes no station data.
--
-- One row per station day: what the head washer took (with the photo of the stock card
-- he signed), the Cashier's desk card status, shower soap used, deliveries signed,
-- write-offs, low items, and anything left open (the Admin is warned).
-- Rows are never deleted.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.storekeeper_closings (
    id TEXT PRIMARY KEY,
    day TEXT NOT NULL UNIQUE,
    closed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_by TEXT,
    head_washer TEXT NOT NULL DEFAULT '',
    summary JSONB NOT NULL DEFAULT '{}'::jsonb,
    issues JSONB NOT NULL DEFAULT '[]'::jsonb,
    has_sheet BOOLEAN NOT NULL DEFAULT FALSE,
    sheet_photo TEXT,
    note TEXT NOT NULL DEFAULT ''
);
CREATE INDEX IF NOT EXISTS idx_storekeeper_closings_closed_at ON public.storekeeper_closings (closed_at DESC);

ALTER TABLE public.storekeeper_closings ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.storekeeper_closings FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.storekeeper_closings TO authenticated;
REVOKE DELETE ON public.storekeeper_closings FROM authenticated;
GRANT ALL ON public.storekeeper_closings TO service_role;

DROP POLICY IF EXISTS storekeeper_closings_read ON public.storekeeper_closings;
DROP POLICY IF EXISTS storekeeper_closings_insert ON public.storekeeper_closings;
DROP POLICY IF EXISTS storekeeper_closings_update ON public.storekeeper_closings;
-- Storekeeper, Admin and Accountant see the closings.
CREATE POLICY storekeeper_closings_read ON public.storekeeper_closings
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['storekeeper', 'admin', 'accountant']));
-- The Storekeeper closes her day (the Admin can too).
CREATE POLICY storekeeper_closings_insert ON public.storekeeper_closings
    FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']));
-- She can add the signed stock card photo later.
CREATE POLICY storekeeper_closings_update ON public.storekeeper_closings
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['storekeeper', 'admin']))
    WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']));

SELECT 'storekeeper_closings' AS table_name, COUNT(*) AS rows FROM public.storekeeper_closings;
