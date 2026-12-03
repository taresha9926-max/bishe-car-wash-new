-- BISHE Car Wash — remove the old Gemini key copy from the database.
-- Run on TEST, then on LIVE, AFTER the new key is saved as the GEMINI_API_KEY
-- secret of the ai-executive function. Changes one config row only; no station data.
-- Older app versions stored the key here, where signed-in browsers could read it.

UPDATE public.staff_credentials
SET pin_hash = 'CONFIG_ROW'
WHERE username = 'app_config_tiktok_reels'
  AND pin_hash LIKE '%GEMINI_KEY:%';

-- Check: should return 0
SELECT COUNT(*) AS rows_still_holding_a_key
FROM public.staff_credentials
WHERE pin_hash LIKE '%GEMINI_KEY:%';
