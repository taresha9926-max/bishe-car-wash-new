-- ====================================================================
-- BISHE Car Wash — link staff logins to roles (run AFTER 20261201_role_based_rls.sql)
--
-- Step 1 (Supabase dashboard -> Authentication -> Users -> Add user -> Create new user):
--   create one user per role. Tick "Auto Confirm User".
--     email                          password
--     admin@staff.bishe.app          <6-digit PIN only the owner knows>  (Super Admin)
--     cashier@staff.bishe.app        <6-digit PIN>
--     manager@staff.bishe.app        <6-digit PIN>
--     accountant@staff.bishe.app     <6-digit PIN>
--     storekeeper@staff.bishe.app    <6-digit PIN>
--   Use different PINs. Never reuse the old 4-digit PINs (4450, 2233, 7788, 3344).
--   The app signs in as  <role>@staff.bishe.app  with the PIN typed on the keypad.
--   The "admin" login is the owner (Super Admin): only it can delete records or
--   change another admin's PIN.
--
-- Step 2: run this file in the SQL editor. It only links the users above to their
-- role. It contains no passwords and is safe to run again.
-- ====================================================================

INSERT INTO public.staff_profiles (id, username, full_name, role, is_active)
SELECT u.id, x.username, x.full_name, x.role, TRUE
FROM (VALUES
    ('admin@staff.bishe.app',       'admin',       'Bishe Super Admin',      'super_admin'),
    ('cashier@staff.bishe.app',     'cashier',     'Station Cashier',        'cashier'),
    ('manager@staff.bishe.app',     'manager',     'Operational Manager',    'manager'),
    ('accountant@staff.bishe.app',  'accountant',  'Station Accountant',     'accountant'),
    ('storekeeper@staff.bishe.app', 'storekeeper', 'Inventory Storekeeper',  'storekeeper')
) AS x(email, username, full_name, role)
JOIN auth.users u ON lower(u.email) = x.email
ON CONFLICT (username) DO UPDATE
    SET id = EXCLUDED.id, role = EXCLUDED.role, is_active = TRUE, updated_at = NOW();

-- Check: you should see one row per user you created.
SELECT p.username, p.role, p.full_name, u.email
FROM public.staff_profiles p JOIN auth.users u ON u.id = p.id
ORDER BY p.role;
