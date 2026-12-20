-- Shower entries and shop sales, server rule tightened (replaces 20261231_desk_delete_window):
-- a desk may delete only ITS OWN entry (Cashier the Cashier's, Manager the Manager's),
-- only within 24 hours, and never once that desk has confirmed the closing that covers it.
-- The Admin (Super Admin delete, with a reason and a record) is not limited.
-- Changes two rules; no rows are changed. Run on TEST first, then LIVE, before the push.

DROP POLICY IF EXISTS retail_sales_delete ON public.retail_sales;
CREATE POLICY retail_sales_delete ON public.retail_sales
    FOR DELETE TO authenticated USING (
        public.my_role() IN ('admin', 'super_admin')
        OR (
            recorded_at > now() - interval '24 hours'
            AND (
                (public.my_role() = 'cashier' AND recorded_by_role = 'cashier')
                OR (public.my_role() = 'manager' AND recorded_by_role IN ('operationalManager', 'manager'))
            )
            AND NOT EXISTS (
                SELECT 1 FROM public.daily_closings c
                 WHERE c.is_confirmed = TRUE
                   AND c.closed_at >= retail_sales.recorded_at
                   AND c.id = 'closing-' || to_char(retail_sales.recorded_at AT TIME ZONE 'Africa/Addis_Ababa', 'YYYY-MM-DD')
                              || CASE WHEN retail_sales.recorded_by_role IN ('operationalManager', 'manager')
                                      THEN '-night' ELSE '-day' END
            )
        )
    );

DROP POLICY IF EXISTS shower_records_delete ON public.shower_records;
CREATE POLICY shower_records_delete ON public.shower_records
    FOR DELETE TO authenticated USING (
        public.my_role() IN ('admin', 'super_admin')
        OR (
            recorded_at > now() - interval '24 hours'
            AND (
                (public.my_role() = 'cashier' AND recorded_by_role = 'cashier')
                OR (public.my_role() = 'manager' AND recorded_by_role IN ('operationalManager', 'manager'))
            )
            AND NOT EXISTS (
                SELECT 1 FROM public.daily_closings c
                 WHERE c.is_confirmed = TRUE
                   AND c.closed_at >= shower_records.recorded_at
                   AND c.id = 'closing-' || to_char(shower_records.recorded_at AT TIME ZONE 'Africa/Addis_Ababa', 'YYYY-MM-DD')
                              || CASE WHEN shower_records.recorded_by_role IN ('operationalManager', 'manager')
                                      THEN '-night' ELSE '-day' END
            )
        )
    );

SELECT 'desk delete: own entries, open shift only' AS result;
