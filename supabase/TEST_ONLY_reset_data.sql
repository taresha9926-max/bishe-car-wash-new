-- ============================================================================
-- TEST ONLY: clears all recorded data in the TEST project (zqruekctbxsbqqfijfbv)
-- so testing can start fresh.  NEVER run this on LIVE (siioobajphmwzwwarlrr).
--
-- Clears:  bookings, payments, closings, handovers, deposits, bank SMS, commission,
--          salary payments, approvals, showers, retail, petty cash, missed cars,
--          attendance, deleted records, SMS outbox, audit ledger, staff action log,
--          stock movements, customer feedback.
-- Keeps:   staff and their rates/salaries, logins and PINs, packages and prices,
--          bays (set free), settings, supply recipes, consumables, fixed assets,
--          PayGuard phones.
-- ============================================================================

DO $$
DECLARE
  t text;
  tables text[] := ARRAY[
    'wash_bookings', 'daily_closings', 'daily_handovers', 'cash_handovers',
    'bank_deposits', 'bank_incoming_transactions', 'commission_logs',
    'commission_disbursements', 'salary_payments', 'pending_approvals',
    'shower_records', 'retail_sales', 'petty_cash_expenses', 'urgent_cash_expenses',
    'missed_car_requests', 'washer_shift_attendance', 'deleted_records',
    'sms_outbox', 'track_lookup_attempts', 'sentinel_audit_ledger',
    'account_transfers', 'monthly_expenses', 'tip_payout_sheets', 'held_cash',
    'retail_desk_cards', 'stock_purchases', 'stock_write_offs', 'storekeeper_closings'
  ];
BEGIN
  FOREACH t IN ARRAY tables LOOP
    IF to_regclass('public.' || t) IS NOT NULL THEN
      EXECUTE format('TRUNCATE TABLE public.%I RESTART IDENTITY CASCADE', t);
      RAISE NOTICE 'cleared %', t;
    END IF;
  END LOOP;
END $$;

-- Activity logs kept inside staff_credentials (not the settings):
DELETE FROM public.staff_credentials
WHERE username IN (
  'app_config_staff_actions', 'app_config_stock_transactions',
  'app_config_store_handovers', 'app_config_supply_real_use',
  'app_config_customer_feedback'
);

-- All bays free.
UPDATE public.station_bays SET is_occupied = false, current_booking_id = NULL;

-- Check: every count should be 0.
SELECT 'wash_bookings' AS table_name, COUNT(*) FROM public.wash_bookings
UNION ALL SELECT 'daily_closings', COUNT(*) FROM public.daily_closings
UNION ALL SELECT 'commission_disbursements', COUNT(*) FROM public.commission_disbursements
UNION ALL SELECT 'salary_payments', COUNT(*) FROM public.salary_payments
UNION ALL SELECT 'bank_incoming_transactions', COUNT(*) FROM public.bank_incoming_transactions
UNION ALL SELECT 'bank_deposits', COUNT(*) FROM public.bank_deposits
UNION ALL SELECT 'tip_payout_sheets', COUNT(*) FROM public.tip_payout_sheets
UNION ALL SELECT 'held_cash', COUNT(*) FROM public.held_cash
UNION ALL SELECT 'account_transfers', COUNT(*) FROM public.account_transfers
UNION ALL SELECT 'monthly_expenses', COUNT(*) FROM public.monthly_expenses
UNION ALL SELECT 'retail_desk_cards', COUNT(*) FROM public.retail_desk_cards
UNION ALL SELECT 'stock_purchases', COUNT(*) FROM public.stock_purchases
UNION ALL SELECT 'stock_write_offs', COUNT(*) FROM public.stock_write_offs
UNION ALL SELECT 'storekeeper_closings', COUNT(*) FROM public.storekeeper_closings
UNION ALL SELECT 'occupied_bays', COUNT(*) FROM public.station_bays WHERE is_occupied;
