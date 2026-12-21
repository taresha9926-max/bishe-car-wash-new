-- ====================================================================
-- BISHE Car Wash — Low stock requests from the Storekeeper to the Admin
-- Migration: 20261231_store_requests.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role) and 20261226_station_changes.sql.
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds one new table; changes no other station data.
-- (Clearing kept empties needs no change: it is a new movement type in stock_movements.)
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.store_requests (
    id TEXT PRIMARY KEY,
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    requested_by TEXT NOT NULL DEFAULT '',
    -- [{id, name, unit, stock, min}] at the time of the request.
    items JSONB NOT NULL DEFAULT '[]'::jsonb,
    note TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'done')),
    done_by TEXT,
    done_at TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_store_requests_open ON public.store_requests (status, requested_at DESC);

ALTER TABLE public.store_requests ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.store_requests FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.store_requests TO authenticated;
REVOKE DELETE ON public.store_requests FROM authenticated;
GRANT ALL ON public.store_requests TO service_role;

DROP POLICY IF EXISTS store_requests_read ON public.store_requests;
DROP POLICY IF EXISTS store_requests_insert ON public.store_requests;
DROP POLICY IF EXISTS store_requests_update ON public.store_requests;
CREATE POLICY store_requests_read ON public.store_requests
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['storekeeper', 'admin', 'accountant']));
-- The Storekeeper (or the Admin) sends a request.
CREATE POLICY store_requests_insert ON public.store_requests
    FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']));
-- Only the Admin marks it done.
CREATE POLICY store_requests_update ON public.store_requests
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin']))
    WITH CHECK (public.has_role(ARRAY['admin']));

-- Devices reload the store when a request is sent or closed (only where the station change
-- signal, 20261226_station_changes.sql, is installed; skipped otherwise).
DO $$
BEGIN
    IF to_regprocedure('public.note_station_change()') IS NOT NULL THEN
        DROP TRIGGER IF EXISTS trg_station_change ON public.store_requests;
        CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.store_requests
            FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change('store');
    END IF;
END $$;

-- Check: the table is there, and whether the change signal is installed on this project.
SELECT
    (SELECT COUNT(*) FROM public.store_requests) AS store_requests_rows,
    to_regclass('public.station_changes') IS NOT NULL AS station_changes_table,
    to_regprocedure('public.note_station_change()') IS NOT NULL AS change_function,
    EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_station_change'
            AND tgrelid = 'public.store_requests'::regclass) AS store_requests_trigger;
