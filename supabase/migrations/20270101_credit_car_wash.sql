-- ====================================================================
-- BISHE Car Wash — Credit car wash (institutions that pay later)
-- Migration: 20270101_credit_car_wash.sql
-- Run AFTER 20261201_role_based_rls.sql (uses has_role / is_staff).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Adds three tables and one view; changes no existing data.
--
--   credit_customers  institutions: name, contact, TIN, terms, plates (optional),
--                     coupon number ranges and their own price per service and car type.
--                     Only the Admin adds or changes them; every staff role reads them.
--   credit_washes     one row per credit car settled at a desk with a signed coupon.
--                     A coupon number is used once per institution (primary key).
--   credit_payments   money an institution paid (Admin or Accountant record it).
--   credit_balances   per institution: total washed, total paid, balance owed.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.credit_customers (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    contact_person TEXT NOT NULL DEFAULT '',
    phone TEXT NOT NULL DEFAULT '',
    tin TEXT NOT NULL DEFAULT '',
    terms TEXT NOT NULL DEFAULT '',
    -- Plates allowed on credit; empty = any car of the institution.
    plates JSONB NOT NULL DEFAULT '[]'::jsonb,
    -- [{"from": 1, "to": 100}, ...] coupon numbers given to the institution.
    coupon_ranges JSONB NOT NULL DEFAULT '[]'::jsonb,
    -- {"<service id>": {"automobile": 450, "minibus": 600, "truck": 900}, ...}
    prices JSONB NOT NULL DEFAULT '{}'::jsonb,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.credit_washes (
    customer_id TEXT NOT NULL REFERENCES public.credit_customers (id),
    coupon_no INTEGER NOT NULL CHECK (coupon_no > 0),
    booking_id TEXT NOT NULL,
    customer_name TEXT NOT NULL DEFAULT '',
    plate TEXT NOT NULL DEFAULT '',
    car_type TEXT NOT NULL DEFAULT 'automobile',
    services JSONB NOT NULL DEFAULT '[]'::jsonb,
    amount NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (amount >= 0),
    driver_name TEXT NOT NULL DEFAULT '',
    coupon_photo TEXT,
    desk TEXT NOT NULL DEFAULT 'cashier' CHECK (desk IN ('cashier', 'manager', 'admin')),
    recorded_by TEXT NOT NULL DEFAULT '',
    washed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (customer_id, coupon_no)
);
CREATE INDEX IF NOT EXISTS idx_credit_washes_customer_time ON public.credit_washes (customer_id, washed_at DESC);
CREATE INDEX IF NOT EXISTS idx_credit_washes_time ON public.credit_washes (washed_at DESC);

CREATE TABLE IF NOT EXISTS public.credit_payments (
    id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL REFERENCES public.credit_customers (id),
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    paid_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    -- Where the money went: 'brighten', 'owner', 'manager', 'cash' or 'bank'.
    account TEXT NOT NULL DEFAULT 'brighten',
    reference TEXT NOT NULL DEFAULT '',
    note TEXT NOT NULL DEFAULT '',
    recorded_by TEXT NOT NULL DEFAULT '',
    recorded_by_role TEXT NOT NULL DEFAULT 'admin',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_credit_payments_customer_time ON public.credit_payments (customer_id, paid_at DESC);

ALTER TABLE public.credit_customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.credit_washes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.credit_payments ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.credit_customers, public.credit_washes, public.credit_payments FROM anon;
GRANT SELECT, INSERT, UPDATE ON public.credit_customers TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.credit_washes TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.credit_payments TO authenticated;
GRANT ALL ON public.credit_customers, public.credit_washes, public.credit_payments TO service_role;

DROP POLICY IF EXISTS credit_customers_read ON public.credit_customers;
DROP POLICY IF EXISTS credit_customers_insert ON public.credit_customers;
DROP POLICY IF EXISTS credit_customers_update ON public.credit_customers;
-- Every staff role reads the institutions (the desks book their cars).
CREATE POLICY credit_customers_read ON public.credit_customers
    FOR SELECT TO authenticated USING (public.is_staff());
-- Only the Admin adds or changes an institution (prices, plates, coupons).
CREATE POLICY credit_customers_insert ON public.credit_customers
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY credit_customers_update ON public.credit_customers
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));

DROP POLICY IF EXISTS credit_washes_read ON public.credit_washes;
DROP POLICY IF EXISTS credit_washes_insert ON public.credit_washes;
DROP POLICY IF EXISTS credit_washes_update ON public.credit_washes;
DROP POLICY IF EXISTS credit_washes_delete ON public.credit_washes;
CREATE POLICY credit_washes_read ON public.credit_washes
    FOR SELECT TO authenticated USING (public.is_staff());
-- The desks (and the Admin) settle a credit car with its signed coupon.
CREATE POLICY credit_washes_insert ON public.credit_washes
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['cashier', 'manager', 'admin']));
-- Corrections only by the Admin.
CREATE POLICY credit_washes_update ON public.credit_washes
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY credit_washes_delete ON public.credit_washes
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));

DROP POLICY IF EXISTS credit_payments_read ON public.credit_payments;
DROP POLICY IF EXISTS credit_payments_insert ON public.credit_payments;
DROP POLICY IF EXISTS credit_payments_update ON public.credit_payments;
DROP POLICY IF EXISTS credit_payments_delete ON public.credit_payments;
-- Institution payments: the Admin and the Accountant see and record them.
CREATE POLICY credit_payments_read ON public.credit_payments
    FOR SELECT TO authenticated USING (public.has_role(ARRAY['admin', 'accountant']));
CREATE POLICY credit_payments_insert ON public.credit_payments
    FOR INSERT TO authenticated WITH CHECK (public.has_role(ARRAY['admin', 'accountant']));
CREATE POLICY credit_payments_update ON public.credit_payments
    FOR UPDATE TO authenticated
    USING (public.has_role(ARRAY['admin'])) WITH CHECK (public.has_role(ARRAY['admin']));
CREATE POLICY credit_payments_delete ON public.credit_payments
    FOR DELETE TO authenticated USING (public.has_role(ARRAY['admin']));

-- Balance per institution (one small row each; read by the Admin and the Accountant).
CREATE OR REPLACE VIEW public.credit_balances
WITH (security_invoker = true) AS
SELECT c.id AS customer_id,
       COALESCE(w.washed, 0)::NUMERIC(14, 2) AS washed,
       COALESCE(w.cars, 0)::INTEGER AS cars,
       COALESCE(p.paid, 0)::NUMERIC(14, 2) AS paid,
       (COALESCE(w.washed, 0) - COALESCE(p.paid, 0))::NUMERIC(14, 2) AS balance
  FROM public.credit_customers c
  LEFT JOIN (SELECT customer_id, SUM(amount) AS washed, COUNT(*) AS cars
               FROM public.credit_washes GROUP BY customer_id) w ON w.customer_id = c.id
  LEFT JOIN (SELECT customer_id, SUM(amount) AS paid
               FROM public.credit_payments GROUP BY customer_id) p ON p.customer_id = c.id;
REVOKE ALL ON public.credit_balances FROM anon;
GRANT SELECT ON public.credit_balances TO authenticated;

-- Devices reload the credit data when it changes (only where the change signal is installed).
DO $$
DECLARE
    t TEXT;
BEGIN
    IF to_regprocedure('public.note_station_change()') IS NOT NULL THEN
        FOREACH t IN ARRAY ARRAY['credit_customers', 'credit_washes', 'credit_payments'] LOOP
            EXECUTE format('DROP TRIGGER IF EXISTS trg_station_change ON public.%I', t);
            EXECUTE format(
                'CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.%I '
                'FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change(%L)', t, 'credit');
        END LOOP;
        INSERT INTO public.station_changes (area) VALUES ('credit') ON CONFLICT (area) DO NOTHING;
    END IF;
END $$;

-- Check: the three tables and the view are there (all 0 on a new project).
SELECT
    (SELECT COUNT(*) FROM public.credit_customers) AS institutions,
    (SELECT COUNT(*) FROM public.credit_washes) AS credit_washes,
    (SELECT COUNT(*) FROM public.credit_payments) AS credit_payments,
    to_regclass('public.credit_balances') IS NOT NULL AS balances_view;
