-- ====================================================================
-- BISHE Car Wash — Activity log and store items in their own tables
-- Migration: 20261230_activity_log_and_store_items.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role) and 20261226_station_changes.sql.
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates two tables and one function and copies what the app
-- kept so far (the settings records) into them; changes no other station data.
--
-- 1. staff_actions: the activity log (possible mistakes, differences, spot checks reported to
--    the Admin). Was one list of the newest 60, written whole by every phone: entries were
--    lost within about an hour and phones overwrote each other. Now one row per action.
-- 2. consumables: the store items and their stock. Was one list written whole by each phone
--    from its own copy (a desk recording a shower soap could put a float back). Now one row
--    per item; stock changes are sent as "+/- this much" (adjust_consumable_stock), so two
--    phones changing stock at the same time both count.
-- ====================================================================

-- 1. Activity log --------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.staff_actions (
    id TEXT PRIMARY KEY,
    at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    staff_name TEXT NOT NULL DEFAULT '',
    role TEXT NOT NULL DEFAULT '',
    category TEXT NOT NULL DEFAULT '',
    title TEXT NOT NULL DEFAULT '',
    is_potential_mistake BOOLEAN NOT NULL DEFAULT FALSE,
    event JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_staff_actions_at ON public.staff_actions (at DESC);
CREATE INDEX IF NOT EXISTS idx_staff_actions_created ON public.staff_actions (created_at);

ALTER TABLE public.staff_actions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.staff_actions FROM anon;
GRANT SELECT, INSERT ON public.staff_actions TO authenticated;
REVOKE UPDATE, DELETE ON public.staff_actions FROM authenticated;
GRANT ALL ON public.staff_actions TO service_role;

DROP POLICY IF EXISTS staff_actions_read ON public.staff_actions;
DROP POLICY IF EXISTS staff_actions_insert ON public.staff_actions;
CREATE POLICY staff_actions_read ON public.staff_actions
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['admin', 'accountant']));
-- Every signed-in staff phone adds its own actions; rows are never changed.
CREATE POLICY staff_actions_insert ON public.staff_actions
    FOR INSERT TO authenticated WITH CHECK (public.is_staff());

DO $$
DECLARE
    raw TEXT;
    e JSONB;
    t TEXT;
BEGIN
    SELECT full_name INTO raw FROM public.staff_credentials WHERE username = 'app_config_staff_actions' LIMIT 1;
    IF raw IS NULL OR btrim(raw) = '' THEN RETURN; END IF;
    BEGIN
        FOR e IN SELECT * FROM jsonb_array_elements(raw::jsonb) LOOP
            t := coalesce(e->>'timestamp', '');
            INSERT INTO public.staff_actions (id, at, staff_name, role, category, title, is_potential_mistake, event)
            VALUES (
                e->>'id',
                CASE
                    WHEN t = '' THEN NOW()
                    WHEN t ~ '(Z|[+-][0-9]{2}:?[0-9]{2})$' THEN t::timestamptz
                    ELSE t::timestamp AT TIME ZONE 'Africa/Addis_Ababa'
                END,
                coalesce(e->>'staffName', ''),
                coalesce(e->>'role', ''),
                coalesce(e->>'category', ''),
                coalesce(e->>'title', ''),
                coalesce((e->>'isPotentialMistake')::boolean, FALSE),
                e - 'devStatePayload'
            )
            ON CONFLICT (id) DO NOTHING;
        END LOOP;
    EXCEPTION WHEN others THEN
        RAISE NOTICE 'Old activity log not copied: %', SQLERRM;
    END;
END $$;

-- 2. Store items ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.consumables (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    name_amharic TEXT NOT NULL DEFAULT '',
    category TEXT NOT NULL DEFAULT '',
    unit TEXT NOT NULL DEFAULT 'Units',
    current_stock NUMERIC(14, 3) NOT NULL DEFAULT 0 CHECK (current_stock >= 0),
    min_threshold NUMERIC(14, 3) NOT NULL DEFAULT 0,
    unit_cost NUMERIC(12, 2) NOT NULL DEFAULT 0,
    is_daily_handover_item BOOLEAN NOT NULL DEFAULT FALSE,
    is_decommissioned BOOLEAN NOT NULL DEFAULT FALSE,
    decommission_reason TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.consumables ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.consumables FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.consumables TO authenticated;
GRANT ALL ON public.consumables TO service_role;

DROP POLICY IF EXISTS consumables_read ON public.consumables;
DROP POLICY IF EXISTS consumables_insert ON public.consumables;
DROP POLICY IF EXISTS consumables_update ON public.consumables;
DROP POLICY IF EXISTS consumables_delete ON public.consumables;
CREATE POLICY consumables_read ON public.consumables
    FOR SELECT TO authenticated USING (public.is_staff());
-- Items are added and edited by the Admin and the Storekeeper; stock moves through the
-- function below (desks too: one soap per shower person).
CREATE POLICY consumables_insert ON public.consumables
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']));
CREATE POLICY consumables_update ON public.consumables
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['storekeeper', 'admin'])) WITH CHECK (public.has_role(ARRAY['storekeeper', 'admin']));
CREATE POLICY consumables_delete ON public.consumables
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));

-- Stock goes up or down by p_delta in one step on the server (never below 0).
-- Returns the new stock, or NULL when the item does not exist.
CREATE OR REPLACE FUNCTION public.adjust_consumable_stock(p_id TEXT, p_delta NUMERIC)
RETURNS NUMERIC
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    n NUMERIC;
BEGIN
    IF NOT public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin']) THEN
        RAISE EXCEPTION 'not allowed';
    END IF;
    UPDATE public.consumables
       SET current_stock = GREATEST(0, current_stock + coalesce(p_delta, 0)),
           updated_at = NOW()
     WHERE id = p_id
    RETURNING current_stock INTO n;
    RETURN n;
END;
$$;
REVOKE ALL ON FUNCTION public.adjust_consumable_stock(TEXT, NUMERIC) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.adjust_consumable_stock(TEXT, NUMERIC) TO authenticated;

-- Copy the store list kept so far (only items not in the table yet).
DO $$
DECLARE
    raw TEXT;
    e JSONB;
BEGIN
    SELECT full_name INTO raw FROM public.staff_credentials WHERE username = 'app_config_consumables' LIMIT 1;
    IF raw IS NULL OR btrim(raw) = '' THEN RETURN; END IF;
    BEGIN
        FOR e IN SELECT * FROM jsonb_array_elements(raw::jsonb) LOOP
            INSERT INTO public.consumables
                (id, name, name_amharic, category, unit, current_stock, min_threshold, unit_cost,
                 is_daily_handover_item, is_decommissioned, decommission_reason)
            VALUES (
                e->>'id',
                coalesce(e->>'name', 'Item'),
                coalesce(e->>'nameAmharic', ''),
                coalesce(e->>'category', ''),
                coalesce(e->>'unit', 'Units'),
                GREATEST(0, coalesce((e->>'currentStock')::numeric, 0)),
                coalesce((e->>'minThreshold')::numeric, 0),
                coalesce((e->>'unitCostEtb')::numeric, 0),
                coalesce((e->>'isDailyHandoverItem')::boolean, FALSE),
                coalesce((e->>'isDecommissioned')::boolean, FALSE),
                e->>'decommissionReason'
            )
            ON CONFLICT (id) DO NOTHING;
        END LOOP;
    EXCEPTION WHEN others THEN
        RAISE NOTICE 'Old store items not copied: %', SQLERRM;
    END;
END $$;

-- Change signal: store items move the 'store' area; the activity log its own 'activity' area
-- (only the Admin and the Accountant read it).
DO $$
BEGIN
    IF to_regprocedure('public.note_station_change()') IS NOT NULL THEN
        DROP TRIGGER IF EXISTS trg_station_change ON public.consumables;
        CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.consumables
            FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change('store');
        DROP TRIGGER IF EXISTS trg_station_change ON public.staff_actions;
        CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.staff_actions
            FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change('activity');
        INSERT INTO public.station_changes (area) VALUES ('activity') ON CONFLICT (area) DO NOTHING;
    END IF;
END $$;

SELECT 'staff_actions' AS table_name, COUNT(*) AS rows FROM public.staff_actions
UNION ALL
SELECT 'consumables', COUNT(*) FROM public.consumables;
