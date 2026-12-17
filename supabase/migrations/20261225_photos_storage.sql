-- ====================================================================
-- BISHE Car Wash — Photos in Supabase Storage (private bucket "photos")
-- Migration: 20261225_photos_storage.sql
-- Run AFTER 20261201_role_based_rls.sql (uses is_staff).
-- Run on TEST first, check, then on LIVE before the app that uses it is pushed.
-- Safe to run more than once. Creates one private bucket and its access rules;
-- changes no station data.
--
-- From this app version, a photo saved by a staff device (receipts, invoices, deposit
-- slips, signed sheets...) is uploaded to this bucket and the record keeps only a short
-- reference. Photos already inside records keep working as they are. Signed-in staff can
-- add and view photos; nobody can change or delete them from the app; customers and
-- people without a login cannot see them.
-- ====================================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('photos', 'photos', FALSE, 5242880,
        ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/heic'])
ON CONFLICT (id) DO UPDATE
    SET public = FALSE,
        file_size_limit = EXCLUDED.file_size_limit,
        allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS photos_staff_read ON storage.objects;
DROP POLICY IF EXISTS photos_staff_insert ON storage.objects;
-- Signed-in staff see the photos.
CREATE POLICY photos_staff_read ON storage.objects
    FOR SELECT TO authenticated
    USING (bucket_id = 'photos' AND public.is_staff());
-- Signed-in staff add photos (no update, no delete).
CREATE POLICY photos_staff_insert ON storage.objects
    FOR INSERT TO authenticated
    WITH CHECK (bucket_id = 'photos' AND public.is_staff());

SELECT id, public, file_size_limit FROM storage.buckets WHERE id = 'photos';
