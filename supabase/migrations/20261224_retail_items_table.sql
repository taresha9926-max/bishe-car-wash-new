-- ====================================================================
-- BISHE Car Wash — Shop items in their own table (out of the shared settings record)
-- Migration: 20261224_retail_items_table.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one table and one function, and copies the shop
-- items saved in the settings record into the table (existing rows are not overwritten).
--
-- Why: until now every stock change re-saved one shared settings record (prices, fees,
-- commission rate and all shop items together), so two saves at the same moment could
-- undo each other. Now each item is its own row, and stock changes are added or
-- subtracted on the server in one step (adjust_retail_stock), so they never overwrite.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.retail_items (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    name_amharic TEXT NOT NULL DEFAULT '',
    name_oromoo TEXT NOT NULL DEFAULT '',
    category TEXT NOT NULL DEFAULT 'Retail Sales',
    selling_price NUMERIC(12, 2) NOT NULL DEFAULT 0,
    unit_cost NUMERIC(12, 2) NOT NULL DEFAULT 0,
    current_stock INTEGER NOT NULL DEFAULT 0 CHECK (current_stock >= 0),
    min_threshold INTEGER NOT NULL DEFAULT 3,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.retail_items ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.retail_items FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.retail_items TO authenticated;
GRANT ALL ON public.retail_items TO service_role;

DROP POLICY IF EXISTS retail_items_read ON public.retail_items;
DROP POLICY IF EXISTS retail_items_insert ON public.retail_items;
DROP POLICY IF EXISTS retail_items_update ON public.retail_items;
DROP POLICY IF EXISTS retail_items_delete ON public.retail_items;
-- Every staff role sees the shop items (desks sell them, the Storekeeper hands them out).
CREATE POLICY retail_items_read ON public.retail_items
    FOR SELECT TO authenticated
    USING (public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin', 'accountant']));
-- Only the Admin adds, edits or removes items (name, prices, minimum, stock count).
CREATE POLICY retail_items_insert ON public.retail_items
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY retail_items_update ON public.retail_items
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY retail_items_delete ON public.retail_items
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));

-- Stock changes: added or subtracted on the server in one step, never overwritten.
-- Storekeeper / Admin may add or remove; a desk may only give items back (+).
-- Returns the new stock, or NULL when the item does not exist.
CREATE OR REPLACE FUNCTION public.adjust_retail_stock(p_item_id TEXT, p_delta INTEGER, p_unit_cost NUMERIC DEFAULT NULL)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    v_new INTEGER;
BEGIN
    IF p_delta < 0 AND NOT public.has_role(ARRAY['storekeeper', 'admin']) THEN
        RAISE EXCEPTION 'not allowed to take stock out';
    END IF;
    IF p_delta >= 0 AND NOT public.has_role(ARRAY['cashier', 'manager', 'storekeeper', 'admin']) THEN
        RAISE EXCEPTION 'not allowed';
    END IF;
    UPDATE public.retail_items
       SET current_stock = GREATEST(0, current_stock + p_delta),
           unit_cost = COALESCE(CASE WHEN p_unit_cost > 0 THEN p_unit_cost END, unit_cost),
           updated_at = NOW()
     WHERE id = p_item_id
    RETURNING current_stock INTO v_new;
    RETURN v_new;
END;
$$;
REVOKE ALL ON FUNCTION public.adjust_retail_stock(TEXT, INTEGER, NUMERIC) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.adjust_retail_stock(TEXT, INTEGER, NUMERIC) TO authenticated, service_role;

-- Copy the shop items saved in the settings record (keeps their stock); rows already in
-- the table are left as they are.
INSERT INTO public.retail_items
    (id, name, name_amharic, name_oromoo, category, selling_price, unit_cost, current_stock, min_threshold, is_active, sort_order)
SELECT e->>'id',
       COALESCE(e->>'name', 'Item'),
       COALESCE(e->>'nameAmharic', ''),
       COALESCE(e->>'nameOromoo', ''),
       COALESCE(e->>'category', 'Retail Sales'),
       COALESCE((e->>'sellingPriceEtb')::numeric, 0),
       COALESCE((e->>'unitCostEtb')::numeric, 0),
       GREATEST(0, COALESCE((e->>'currentStock')::numeric, 0)::integer),
       COALESCE((e->>'minThreshold')::numeric, 3)::integer,
       COALESCE((e->>'isActive')::boolean, TRUE),
       x.ord::integer
FROM public.staff_credentials s,
     LATERAL jsonb_array_elements(
         CASE WHEN jsonb_typeof(s.full_name::jsonb -> 'retailItems') = 'array'
              THEN s.full_name::jsonb -> 'retailItems' ELSE '[]'::jsonb END
     ) WITH ORDINALITY AS x(e, ord)
WHERE s.username = 'app_config_pricing_rules'
  AND COALESCE(e->>'id', '') <> ''
ON CONFLICT (id) DO NOTHING;

SELECT id, name, current_stock, selling_price FROM public.retail_items ORDER BY sort_order, id;
