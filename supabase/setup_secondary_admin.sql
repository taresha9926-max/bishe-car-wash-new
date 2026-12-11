-- ====================================================================
-- BISHE Car Wash — link the Secondary Admin login
-- Run on TEST first, check, then on LIVE. Safe to run more than once.
-- Contains no password / PIN.
--
-- Step 1 (Supabase dashboard -> Authentication -> Users -> Add user -> Create new user):
--   Email:    admin2@staff.bishe.app
--   Password: the Secondary Admin's 6-digit PIN (must be DIFFERENT from the Super Admin's PIN)
--   Tick "Auto Confirm User".
-- Step 2: run this file. It links that user as role 'admin' (NOT 'super_admin'):
--   every change this person makes waits for the Super Admin's approval.
-- Later the Super Admin can change this PIN / name, or turn the login off, in
-- Admin -> Staff & PIN credentials, like any other staff login.
-- ====================================================================

INSERT INTO public.staff_profiles (id, username, full_name, role, is_active)
SELECT u.id, 'admin2', 'Secondary Admin', 'admin', TRUE
FROM auth.users u
WHERE lower(u.email) = 'admin2@staff.bishe.app'
ON CONFLICT (username) DO UPDATE
    SET id = EXCLUDED.id, role = 'admin', is_active = TRUE, updated_at = NOW();

-- Check: one row, role 'admin'. No row = the user of step 1 does not exist yet.
SELECT p.username, p.role, p.full_name, p.is_active, u.email
FROM public.staff_profiles p
JOIN auth.users u ON u.id = p.id
WHERE p.username = 'admin2';
