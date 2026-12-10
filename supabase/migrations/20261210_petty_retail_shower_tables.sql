-- ====================================================================
-- BISHE Car Wash — petty cash, retail sales and shower entries in their own tables
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_staff).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates three tables and COPIES the retail-sale and
-- shower history that the app kept in the settings storage (staff_credentials
-- rows 'app_config_retail_sales' / 'app_config_shower_records'). Nothing is
-- deleted or changed in those settings rows or anywhere else.
--
-- Why: the settings storage keeps each list as one JSON text, so two desks saving
-- at the same time could overwrite each other's new entries, and petty cash was
-- never saved to the server at all. One row per entry fixes both.
-- ====================================================================

-- 1. Petty cash paid out of a desk's cash drawer -------------------------
CREATE TABLE IF NOT EXISTS public.petty_cash_expenses (
    id TEXT PRIMARY KEY,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    category TEXT NOT NULL DEFAULT 'General Expense',
    reason TEXT NOT NULL DEFAULT '',
    receipt_screenshot TEXT,
    logged_by TEXT NOT NULL DEFAULT 'Cashier',
    logged_by_role TEXT NOT NULL DEFAULT 'cashier' CHECK (logged_by_role IN ('cashier', 'manager')),
    logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_petty_cash_expenses_logged ON public.petty_cash_expenses (logged_at DESC);

-- 2. Retail item sales ---------------------------------------------------
CREATE TABLE IF NOT EXISTS public.retail_sales (
    id TEXT PRIMARY KEY,
    item_id TEXT NOT NULL,
    item_name TEXT NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price NUMERIC(12, 2) NOT NULL DEFAULT 0,
    unit_cost NUMERIC(12, 2) NOT NULL DEFAULT 0,
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    payment_method TEXT NOT NULL DEFAULT 'cash',
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    recorded_by TEXT NOT NULL DEFAULT 'Cashier',
    recorded_by_role TEXT NOT NULL DEFAULT 'cashier',
    customer_name TEXT,
    customer_phone TEXT,
    transaction_ref TEXT,
    receipt_screenshot TEXT,
    notes TEXT,
    paid_to_phone TEXT,
    confirm_status TEXT,
    confirmed_by TEXT,
    confirmed_at TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_retail_sales_recorded ON public.retail_sales (recorded_at DESC);

-- 3. Station shower entries ------------------------------------------------
CREATE TABLE IF NOT EXISTS public.shower_records (
    id TEXT PRIMARY KEY,
    user_count INTEGER NOT NULL DEFAULT 1 CHECK (user_count > 0),
    unit_price NUMERIC(12, 2) NOT NULL DEFAULT 0,
    total_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    payment_method TEXT NOT NULL DEFAULT 'cash',
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    recorded_by TEXT NOT NULL DEFAULT 'Cashier',
    recorded_by_role TEXT NOT NULL DEFAULT 'cashier',
    receipt_screenshot TEXT,
    transaction_ref TEXT,
    notes TEXT,
    paid_to_phone TEXT,
    confirm_status TEXT,
    confirmed_by TEXT,
    confirmed_at TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_shower_records_recorded ON public.shower_records (recorded_at DESC);

-- 4. Access rules -----------------------------------------------------------
ALTER TABLE public.petty_cash_expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.retail_sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shower_records ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.petty_cash_expenses FROM anon;
REVOKE ALL ON public.retail_sales FROM anon;
REVOKE ALL ON public.shower_records FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.petty_cash_expenses TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.retail_sales TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.shower_records TO authenticated;
GRANT ALL ON public.petty_cash_expenses TO service_role;
GRANT ALL ON public.retail_sales TO service_role;
GRANT ALL ON public.shower_records TO service_role;

DROP POLICY IF EXISTS petty_cash_read ON public.petty_cash_expenses;
DROP POLICY IF EXISTS petty_cash_insert ON public.petty_cash_expenses;
DROP POLICY IF EXISTS petty_cash_admin_update ON public.petty_cash_expenses;
DROP POLICY IF EXISTS petty_cash_admin_delete ON public.petty_cash_expenses;
-- Every staff role reads (desks, Admin, Accountant). Desks add; only the Admin corrects or removes.
CREATE POLICY petty_cash_read ON public.petty_cash_expenses
    FOR SELECT TO authenticated USING (public.is_staff());
CREATE POLICY petty_cash_insert ON public.petty_cash_expenses
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
CREATE POLICY petty_cash_admin_update ON public.petty_cash_expenses
    FOR UPDATE TO authenticated USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY petty_cash_admin_delete ON public.petty_cash_expenses
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));

-- Retail and shower keep what the desks could already do: add, edit, delete,
-- and the account owner's manual payment check (an update). Admin passes has_role.
DROP POLICY IF EXISTS retail_sales_read ON public.retail_sales;
DROP POLICY IF EXISTS retail_sales_insert ON public.retail_sales;
DROP POLICY IF EXISTS retail_sales_update ON public.retail_sales;
DROP POLICY IF EXISTS retail_sales_delete ON public.retail_sales;
CREATE POLICY retail_sales_read ON public.retail_sales
    FOR SELECT TO authenticated USING (public.is_staff());
CREATE POLICY retail_sales_insert ON public.retail_sales
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
CREATE POLICY retail_sales_update ON public.retail_sales
    FOR UPDATE TO authenticated USING (public.has_role(ARRAY['cashier', 'manager']))
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
CREATE POLICY retail_sales_delete ON public.retail_sales
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['cashier', 'manager']));

DROP POLICY IF EXISTS shower_records_read ON public.shower_records;
DROP POLICY IF EXISTS shower_records_insert ON public.shower_records;
DROP POLICY IF EXISTS shower_records_update ON public.shower_records;
DROP POLICY IF EXISTS shower_records_delete ON public.shower_records;
CREATE POLICY shower_records_read ON public.shower_records
    FOR SELECT TO authenticated USING (public.is_staff());
CREATE POLICY shower_records_insert ON public.shower_records
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
CREATE POLICY shower_records_update ON public.shower_records
    FOR UPDATE TO authenticated USING (public.has_role(ARRAY['cashier', 'manager']))
    WITH CHECK (public.has_role(ARRAY['cashier', 'manager']));
CREATE POLICY shower_records_delete ON public.shower_records
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['cashier', 'manager']));

-- 5. Copy the history the app kept in the settings storage ------------------
-- The app wrote times without a time zone (the station's clock, UTC+3) or with "Z".
CREATE OR REPLACE FUNCTION pg_temp.bishe_ts(v TEXT)
RETURNS TIMESTAMPTZ LANGUAGE sql IMMUTABLE AS $$
    SELECT CASE
        WHEN v IS NULL OR v = '' THEN NULL
        WHEN v ~ '(Z|[+-][0-9]{2}:?[0-9]{2})$' THEN v::timestamptz
        ELSE v::timestamp AT TIME ZONE 'Africa/Addis_Ababa'
    END;
$$;

DO $$
DECLARE
    raw TEXT;
    n INTEGER;
BEGIN
    SELECT full_name INTO raw FROM public.staff_credentials WHERE username = 'app_config_retail_sales' LIMIT 1;
    IF raw IS NOT NULL AND raw <> '' THEN
        BEGIN
            INSERT INTO public.retail_sales (id, item_id, item_name, quantity, unit_price, unit_cost, total_amount,
                payment_method, recorded_at, recorded_by, recorded_by_role, customer_name, customer_phone,
                transaction_ref, receipt_screenshot, notes, paid_to_phone, confirm_status, confirmed_by, confirmed_at)
            SELECT e->>'id', COALESCE(e->>'itemId', ''), COALESCE(e->>'itemName', 'Item'),
                   GREATEST(COALESCE((e->>'quantity')::int, 1), 1),
                   COALESCE((e->>'unitPrice')::numeric, 0), COALESCE((e->>'unitCost')::numeric, 0),
                   COALESCE((e->>'totalAmount')::numeric, 0), COALESCE(e->>'paymentMethod', 'cash'),
                   COALESCE(pg_temp.bishe_ts(e->>'recordedAt'), NOW()), COALESCE(e->>'recordedBy', 'Cashier'),
                   COALESCE(e->>'recordedByRole', 'cashier'), e->>'customerName', e->>'customerPhone',
                   e->>'transactionRef', e->>'receiptScreenshot', e->>'notes', e->>'paidToPhone',
                   e->>'confirmStatus', e->>'confirmedBy', pg_temp.bishe_ts(e->>'confirmedAt')
            FROM jsonb_array_elements(raw::jsonb) AS e
            WHERE jsonb_typeof(raw::jsonb) = 'array' AND COALESCE(e->>'id', '') <> ''
            ON CONFLICT (id) DO NOTHING;
            GET DIAGNOSTICS n = ROW_COUNT;
            RAISE NOTICE 'retail_sales: copied % row(s) from settings storage', n;
        EXCEPTION WHEN others THEN
            RAISE NOTICE 'retail_sales: settings history not copied (%)', SQLERRM;
        END;
    END IF;

    SELECT full_name INTO raw FROM public.staff_credentials WHERE username = 'app_config_shower_records' LIMIT 1;
    IF raw IS NOT NULL AND raw <> '' THEN
        BEGIN
            INSERT INTO public.shower_records (id, user_count, unit_price, total_amount, payment_method, recorded_at,
                recorded_by, recorded_by_role, receipt_screenshot, transaction_ref, notes, paid_to_phone,
                confirm_status, confirmed_by, confirmed_at)
            SELECT e->>'id', GREATEST(COALESCE((e->>'userCount')::int, 1), 1),
                   COALESCE((e->>'unitPrice')::numeric, 0), COALESCE((e->>'totalAmount')::numeric, 0),
                   COALESCE(e->>'paymentMethod', 'cash'), COALESCE(pg_temp.bishe_ts(e->>'recordedAt'), NOW()),
                   COALESCE(e->>'recordedBy', 'Cashier'), COALESCE(e->>'recordedByRole', 'cashier'),
                   e->>'receiptScreenshot', e->>'transactionRef', e->>'notes', e->>'paidToPhone',
                   e->>'confirmStatus', e->>'confirmedBy', pg_temp.bishe_ts(e->>'confirmedAt')
            FROM jsonb_array_elements(raw::jsonb) AS e
            WHERE jsonb_typeof(raw::jsonb) = 'array' AND COALESCE(e->>'id', '') <> ''
            ON CONFLICT (id) DO NOTHING;
            GET DIAGNOSTICS n = ROW_COUNT;
            RAISE NOTICE 'shower_records: copied % row(s) from settings storage', n;
        EXCEPTION WHEN others THEN
            RAISE NOTICE 'shower_records: settings history not copied (%)', SQLERRM;
        END;
    END IF;
END $$;

-- 6. Check ----------------------------------------------------------------------
SELECT 'petty_cash_expenses' AS table_name, COUNT(*) AS rows FROM public.petty_cash_expenses
UNION ALL SELECT 'retail_sales', COUNT(*) FROM public.retail_sales
UNION ALL SELECT 'shower_records', COUNT(*) FROM public.shower_records;
