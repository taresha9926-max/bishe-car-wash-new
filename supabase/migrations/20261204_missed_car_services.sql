-- ====================================================================
-- BISHE Car Wash — missed cars: full service details
-- Run AFTER 20261203_missed_car_requests.sql. Safe to run more than once.
-- Adds columns only; changes no existing data.
--
-- The missed-car form now mirrors the booking screen: car type, delivery mode,
-- custom detailing services or a preset package, and for carpets the type and size.
-- ====================================================================

ALTER TABLE public.missed_car_requests
    ADD COLUMN IF NOT EXISTS service_type TEXT NOT NULL DEFAULT 'walkInStation',
    ADD COLUMN IF NOT EXISTS selected_services JSONB,
    ADD COLUMN IF NOT EXISTS carpet_type TEXT,
    ADD COLUMN IF NOT EXISTS carpet_area NUMERIC(10, 2),
    ADD COLUMN IF NOT EXISTS carpet_dimensions TEXT;
