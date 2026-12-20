-- Shop desk cards: items a desk keeps for the next day (not a shortage).
-- 1. qty_kept: unsold items the Storekeeper counted as kept by the desk (e.g. a customer
--    promised to come back). At the desk's confirmation they move to a new line of the
--    same desk's card (carried_from = the line they came from), counted again next closing.
-- 2. A desk (Cashier / Manager) may add such a carried line to ITS OWN card only; every
--    other new line is still added by the Storekeeper or the Admin.
-- (The Storekeeper's closing reopen uses the existing closing row; no change needed.)
-- Adds two columns and changes one rule; no rows are changed.
-- Run on TEST first, then LIVE, before the push.

ALTER TABLE public.retail_desk_cards ADD COLUMN IF NOT EXISTS qty_kept INTEGER NOT NULL DEFAULT 0;
ALTER TABLE public.retail_desk_cards ADD COLUMN IF NOT EXISTS carried_from TEXT;

DROP POLICY IF EXISTS retail_desk_cards_insert ON public.retail_desk_cards;
CREATE POLICY retail_desk_cards_insert ON public.retail_desk_cards
    FOR INSERT TO authenticated WITH CHECK (
        public.has_role(ARRAY['storekeeper', 'admin'])
        OR (
            carried_from IS NOT NULL
            AND status = 'signed'
            AND (
                (public.my_role() = 'cashier' AND desk = 'cashier')
                OR (public.my_role() = 'manager' AND desk = 'manager')
            )
        )
    );

SELECT 'retail desk cards: kept items ready' AS result;
