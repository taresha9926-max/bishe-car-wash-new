-- ====================================================================
-- BISHE Car Wash — Shower tickets and soaps in batches
-- Migration: 20261228_shower_batches.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role) and 20261226_station_changes.sql.
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one table and two triggers; changes no station data.
--
-- The Admin hands out batches: red tickets to the Cashier, blue tickets to the Manager,
-- soaps to the Storekeeper (e.g. 500 / 500 / 1000). Every shower person recorded at a desk
-- uses one ticket of that desk's open batch and one soap of the Storekeeper's open batch;
-- the server keeps that count. When a batch is used up its holder reconciles it once.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.shower_batches (
    id TEXT PRIMARY KEY,
    holder TEXT NOT NULL CHECK (holder IN ('cashier', 'manager', 'storekeeper')),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    issued_by TEXT,
    status TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    used_persons INTEGER NOT NULL DEFAULT 0,
    used_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    closed_at TIMESTAMPTZ,
    closed_by TEXT,
    counted_left INTEGER,
    note TEXT
);
-- One open batch per holder.
CREATE UNIQUE INDEX IF NOT EXISTS uq_shower_batches_open ON public.shower_batches (holder) WHERE status = 'open';
CREATE INDEX IF NOT EXISTS idx_shower_batches_issued ON public.shower_batches (issued_at DESC);

ALTER TABLE public.shower_batches ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.shower_batches FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.shower_batches TO authenticated;
REVOKE DELETE ON public.shower_batches FROM authenticated;
GRANT ALL ON public.shower_batches TO service_role;

DROP POLICY IF EXISTS shower_batches_read ON public.shower_batches;
DROP POLICY IF EXISTS shower_batches_insert ON public.shower_batches;
DROP POLICY IF EXISTS shower_batches_update ON public.shower_batches;
CREATE POLICY shower_batches_read ON public.shower_batches
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin', 'accountant']));
-- Only the Admin hands out a batch.
CREATE POLICY shower_batches_insert ON public.shower_batches
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['admin']));
-- The holder (or the Admin) reconciles it.
CREATE POLICY shower_batches_update ON public.shower_batches
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin']))
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin']));

-- The count: each shower record moves its desk's open ticket batch and the open soap batch.
CREATE OR REPLACE FUNCTION public.count_shower_batch_use()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    desk TEXT;
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        desk := CASE WHEN lower(coalesce(OLD.recorded_by_role, '')) IN ('manager', 'operationalmanager')
                     THEN 'manager' ELSE 'cashier' END;
        UPDATE public.shower_batches
           SET used_persons = used_persons - coalesce(OLD.user_count, 0),
               used_amount = used_amount - coalesce(OLD.total_amount, 0)
         WHERE status = 'open' AND issued_at <= OLD.recorded_at AND holder IN (desk, 'storekeeper');
    END IF;
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        desk := CASE WHEN lower(coalesce(NEW.recorded_by_role, '')) IN ('manager', 'operationalmanager')
                     THEN 'manager' ELSE 'cashier' END;
        UPDATE public.shower_batches
           SET used_persons = used_persons + coalesce(NEW.user_count, 0),
               used_amount = used_amount + coalesce(NEW.total_amount, 0)
         WHERE status = 'open' AND issued_at <= NEW.recorded_at AND holder IN (desk, 'storekeeper');
    END IF;
    RETURN NULL;
END;
$$;
REVOKE ALL ON FUNCTION public.count_shower_batch_use() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_shower_batch_use ON public.shower_records;
CREATE TRIGGER trg_shower_batch_use
    AFTER INSERT OR UPDATE OR DELETE ON public.shower_records
    FOR EACH ROW EXECUTE FUNCTION public.count_shower_batch_use();

-- Every phone sees a new or reconciled batch at once (change signal, area 'money').
DO $$
BEGIN
    IF to_regprocedure('public.note_station_change()') IS NOT NULL THEN
        DROP TRIGGER IF EXISTS trg_station_change ON public.shower_batches;
        CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.shower_batches
            FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change('money');
    END IF;
END $$;

SELECT 'shower_batches' AS table_name, COUNT(*) AS rows FROM public.shower_batches;
