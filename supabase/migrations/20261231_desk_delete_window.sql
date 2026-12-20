-- Shower entries and shop sales: a desk (Cashier / Manager) may delete its entries only
-- while they are recent (the app also blocks it once that shift is closed). Older entries
-- can only be removed by the Admin (the Super Admin delete, with a reason and a record).
-- Changes two rules; no rows are changed. Run on TEST first, then LIVE, before the push.

DROP POLICY IF EXISTS retail_sales_delete ON public.retail_sales;
CREATE POLICY retail_sales_delete ON public.retail_sales
    FOR DELETE TO authenticated USING (
        public.my_role() IN ('admin', 'super_admin')
        OR (public.has_role(ARRAY['cashier', 'manager']) AND recorded_at > now() - interval '24 hours')
    );

DROP POLICY IF EXISTS shower_records_delete ON public.shower_records;
CREATE POLICY shower_records_delete ON public.shower_records
    FOR DELETE TO authenticated USING (
        public.my_role() IN ('admin', 'super_admin')
        OR (public.has_role(ARRAY['cashier', 'manager']) AND recorded_at > now() - interval '24 hours')
    );

SELECT 'desk delete window ready' AS result;
