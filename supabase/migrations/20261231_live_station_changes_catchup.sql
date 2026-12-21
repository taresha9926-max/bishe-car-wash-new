-- ====================================================================
-- BISHE Car Wash — LIVE catch-up: the change signal (20261226_station_changes.sql) was never
-- run on LIVE, so the triggers of the later migrations (store movements, store items,
-- activity log, store requests) were skipped there.
-- Migration: 20261231_live_station_changes_catchup.sql
-- Safe to run more than once (also on TEST, where it changes nothing). Creates one small
-- table, one function and triggers that only write to that table; changes no station data.
-- ====================================================================

CREATE TABLE IF NOT EXISTS public.station_changes (
    area TEXT PRIMARY KEY,
    seq BIGINT NOT NULL DEFAULT 0,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.station_changes ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.station_changes FROM anon;
REVOKE INSERT, UPDATE, DELETE ON public.station_changes FROM authenticated;
GRANT SELECT ON public.station_changes TO authenticated;
GRANT ALL ON public.station_changes TO service_role;

DROP POLICY IF EXISTS station_changes_read ON public.station_changes;
-- Signed-in staff read the counters; only the triggers below write them.
CREATE POLICY station_changes_read ON public.station_changes
    FOR SELECT TO authenticated USING (public.is_staff());

CREATE OR REPLACE FUNCTION public.note_station_change()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.station_changes (area, seq, changed_at)
    VALUES (TG_ARGV[0], 1, NOW())
    ON CONFLICT (area) DO UPDATE
        SET seq = public.station_changes.seq + 1,
            changed_at = NOW();
    RETURN NULL;
END;
$$;
REVOKE ALL ON FUNCTION public.note_station_change() FROM PUBLIC, anon, authenticated;

-- One trigger per table (once per statement, so a save of many rows counts once).
-- Tables that do not exist on this project are skipped.
DO $$
DECLARE
    pair TEXT[];
    pairs TEXT[][] := ARRAY[
        ['wash_bookings', 'bookings'], ['station_bays', 'bookings'],
        ['daily_closings', 'closings'], ['cash_handovers', 'closings'],
        ['retail_desk_cards', 'desk_cards'],
        ['retail_items', 'store'], ['stock_purchases', 'store'], ['stock_write_offs', 'store'],
        ['storekeeper_closings', 'store'],
        ['shower_records', 'money'], ['retail_sales', 'money'], ['petty_cash_expenses', 'money'],
        ['bank_deposits', 'money'], ['held_cash', 'money'], ['account_transfers', 'money'],
        ['monthly_expenses', 'money'], ['commission_disbursements', 'money'], ['tip_payout_sheets', 'money'],
        ['missed_car_requests', 'money'], ['washer_shift_attendance', 'money'], ['salary_payments', 'money'],
        ['staff_credentials', 'settings'], ['staff_members', 'settings'], ['wash_packages', 'settings'],
        ['pending_approvals', 'approvals'], ['deleted_records', 'approvals']
    ];
BEGIN
    FOREACH pair SLICE 1 IN ARRAY pairs LOOP
        IF to_regclass('public.' || pair[1]) IS NOT NULL THEN
            EXECUTE format('DROP TRIGGER IF EXISTS trg_station_change ON public.%I', pair[1]);
            EXECUTE format(
                'CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.%I '
                'FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change(%L)', pair[1], pair[2]);
        END IF;
    END LOOP;
END $$;

-- Start every area at 0 so the devices have a baseline.
INSERT INTO public.station_changes (area) VALUES
    ('bookings'), ('closings'), ('desk_cards'), ('store'), ('money'), ('settings'), ('approvals')
ON CONFLICT (area) DO NOTHING;

-- The triggers the later migrations skipped because the function was missing.
DO $$
DECLARE
    pair TEXT[];
    pairs TEXT[][] := ARRAY[
        ['stock_movements', 'store'], ['consumables', 'store'], ['store_requests', 'store'],
        ['staff_actions', 'activity']
    ];
BEGIN
    FOREACH pair SLICE 1 IN ARRAY pairs LOOP
        IF to_regclass('public.' || pair[1]) IS NOT NULL THEN
            EXECUTE format('DROP TRIGGER IF EXISTS trg_station_change ON public.%I', pair[1]);
            EXECUTE format(
                'CREATE TRIGGER trg_station_change AFTER INSERT OR UPDATE OR DELETE ON public.%I '
                'FOR EACH STATEMENT EXECUTE FUNCTION public.note_station_change(%L)', pair[1], pair[2]);
        END IF;
    END LOOP;
END $$;
INSERT INTO public.station_changes (area) VALUES ('activity') ON CONFLICT (area) DO NOTHING;

-- Check: the areas and which tables now raise them.
SELECT c.relname AS table_name, t.tgname
  FROM pg_trigger t JOIN pg_class c ON c.oid = t.tgrelid
 WHERE t.tgname = 'trg_station_change'
 ORDER BY c.relname;
