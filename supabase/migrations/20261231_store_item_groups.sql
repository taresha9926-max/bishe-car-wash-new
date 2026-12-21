-- Store items: what each one is used for (agreed 21 Dec 2026).
--   wash        = used up on the cars (shampoo, sprays...)      -> head washer exchange, 25% washers / 75% Admin
--   wear        = used in washing, replaced when worn or lost   -> head washer exchange, 25% washers / 75% Admin
--   maintenance = not for washing (generator oil, welding...)   -> issued on request, Admin only
--   shower      = shower soap                                   -> its own batches, never a washer expense
-- 1. Adds the column (every item starts as 'wash').
-- 2. Puts the items the owner named into their group (master list only; no stock or sales change).
-- The Storekeeper / Admin can change an item's group later on its edit screen.
-- Run on TEST first, then LIVE, before the push.

ALTER TABLE public.consumables ADD COLUMN IF NOT EXISTS usage_group TEXT NOT NULL DEFAULT 'wash';

UPDATE public.consumables SET usage_group = 'wear'
 WHERE name ILIKE 'Brushes (Detailing%'
    OR name ILIKE 'Grinder Polish Pad%'
    OR name ILIKE '%2-Color Polishing Cloth%'
    OR name ILIKE '%Microfiber Towels%'
    OR name ILIKE 'Wax Drag Car Wash Brush%';

UPDATE public.consumables SET usage_group = 'maintenance'
 WHERE name ILIKE 'Diesel Engine Oil%'
    OR name ILIKE 'Electrodes%'
    OR name ILIKE 'Fisher%'
    OR name ILIKE 'Grinder Disc%'
    OR name ILIKE 'Self Screws%';

UPDATE public.consumables SET usage_group = 'shower'
 WHERE id = 'CS-018' OR name ILIKE 'Soap for Shower%';

-- Check: every item with its group.
SELECT usage_group, name FROM public.consumables ORDER BY usage_group, name;
