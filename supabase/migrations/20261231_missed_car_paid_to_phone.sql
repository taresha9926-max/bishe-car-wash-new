-- Missed car / carpet reports: remember which station phone the digital money went to
-- ('manager', 'brighten' or 'owner'), so the approved car counts in VAT and the bank check
-- the same way as a car paid at the desk. Cash reports leave it empty.
-- Adds one empty column; no rows are changed. Run on TEST first, then LIVE, before the push.

alter table public.missed_car_requests
  add column if not exists paid_to_phone text;

select 'missed_car_requests.paid_to_phone ready' as result;
