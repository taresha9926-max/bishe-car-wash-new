-- ====================================================================
-- BISHE Car Wash — Store movements in their own table (one row each, never overwritten)
-- Migration: 20261229_stock_movements.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role) and 20261226_station_changes.sql.
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one table and copies the movements the app kept so
-- far (the last 120 in the settings record) into it; changes no other station data.
--
-- Why: all store movements (floats to the head washer, empty-for-full exchanges, counted
-- purchases, shower soaps, write-offs) were kept as one list of the newest 120 entries,
-- saved whole by each phone. Shower soaps filled it in about two days (the month's
-- chemicals expense lost exchanges) and two phones saving at once could wipe each other's
-- entries. Here every movement is its own row; a mistaken exchange is undone by a new row
-- that points at it (reverses_id), so nothing is ever deleted.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.stock_movements (
    id TEXT PRIMARY KEY,
    moved_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    item_id TEXT NOT NULL DEFAULT '',
    item_name TEXT NOT NULL DEFAULT 'Item',
    type TEXT NOT NULL,
    quantity NUMERIC(14, 3) NOT NULL DEFAULT 0,
    unit TEXT NOT NULL DEFAULT 'Units',
    unit_cost NUMERIC(12, 2) NOT NULL DEFAULT 0,
    total_cost NUMERIC(14, 2) NOT NULL DEFAULT 0,
    -- Supplier of a purchase, or who received the items (the head washer).
    supplier TEXT NOT NULL DEFAULT '',
    recorded_by TEXT NOT NULL DEFAULT '',
    notes TEXT NOT NULL DEFAULT '',
    invoice_screenshot TEXT,
    -- An undo row: the id of the movement it cancels.
    reverses_id TEXT,
    -- When the server received it (phones read only the rows added since their last read).
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
ALTER TABLE public.stock_movements ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
CREATE INDEX IF NOT EXISTS idx_stock_movements_moved ON public.stock_movements (moved_at DESC);
CREATE INDEX IF NOT EXISTS idx_stock_movements_type ON public.stock_movements (type, moved_at DESC);
CREATE INDEX IF NOT EXISTS idx_stock_movements_item ON public.stock_movements (item_id, moved_at DESC);
CREATE INDEX IF NOT EXISTS idx_stock_movements_created ON public.stock_movements (created_at);

ALTER TABLE public.stock_movements ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.stock_movements FROM anon;
GRANT SELECT, INSERT ON public.stock_movements TO authenticated;
REVOKE UPDATE, DELETE ON public.stock_movements FROM authenticated;
GRANT ALL ON public.stock_movements TO service_role;

DROP POLICY IF EXISTS stock_movements_read ON public.stock_movements;
DROP POLICY IF EXISTS stock_movements_insert ON public.stock_movements;
CREATE POLICY stock_movements_read ON public.stock_movements
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin', 'accountant']));
-- Desks add shower soaps; the Storekeeper and the Admin add the rest. Rows are never changed.
CREATE POLICY stock_movements_insert ON public.stock_movements
    FOR INSERT TO authenticated
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin']));

-- Copy the movements kept so far in the settings record (a JSON list). Times without a zone
-- were saved by station devices (Bishoftu time).
DO $$
DECLARE
    raw TEXT;
    e JSONB;
    t TEXT;
BEGIN
    SELECT full_name INTO raw FROM public.staff_credentials
     WHERE username = 'app_config_stock_transactions' LIMIT 1;
    IF raw IS NULL OR btrim(raw) = '' THEN
        RETURN;
    END IF;
    BEGIN
        FOR e IN SELECT * FROM jsonb_array_elements(raw::jsonb) LOOP
            t := coalesce(e->>'date', '');
            INSERT INTO public.stock_movements
                (id, moved_at, item_id, item_name, type, quantity, unit, unit_cost, total_cost,
                 supplier, recorded_by, notes, invoice_screenshot)
            VALUES (
                e->>'id',
                CASE
                    WHEN t = '' THEN NOW()
                    WHEN t ~ '(Z|[+-][0-9]{2}:?[0-9]{2})$' THEN t::timestamptz
                    ELSE t::timestamp AT TIME ZONE 'Africa/Addis_Ababa'
                END,
                coalesce(e->>'itemId', ''),
                coalesce(e->>'itemName', 'Item'),
                coalesce(e->>'type', 'receiveStock'),
                coalesce((e->>'quantity')::numeric, 0),
                coalesce(e->>'unit', 'Units'),
                coalesce((e->>'unitCostEtb')::numeric, 0),
                coalesce((e->>'totalCostEtb')::numeric, 0),
                coalesce(e->>'supplier', ''),
                coalesce(e->>'recordedBy', ''),
                coalesce(e->>'notes', ''),
                e->>'invoice_screenshot'
            )
            ON CONFLICT (id) DO NOTHING;
        END LOOP;
    EXCEPTION WHEN others THEN
        RAISE NOTICE 'Old store movements not copied: %', SQLERRM;
    END;
END $$;

-- Every phone sees a new movement at once (change signal, area 'store').
DO $$
BEGIN
    IF to_regprocedure('public.note_station_change()') IS NOT NULL THEN
        DROP TRIGGER IF EXISTS trg_station_change ON public.stock_movements;
        CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.stock_movements
            FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change('store');
    END IF;
END $$;

SELECT type, COUNT(*) AS movements, MIN(moved_at) AS first, MAX(moved_at) AS last
  FROM public.stock_movements GROUP BY type ORDER BY type;
