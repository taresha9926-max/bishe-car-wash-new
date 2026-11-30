# BISHE Car Wash — Fix Prompts for Antigravity

Prepared 30 Nov 2026 from Claude's code review and live screen-by-screen test.
Paste the prompts **one at a time, in order**. After each one:

1. Read Antigravity's summary of changed files.
2. Run `flutter test` — it must pass.
3. Try the affected screens on the TEST project (`run_dev.bat`).
4. Only then go to the next prompt. Push/deploy only when YOU decide.

---

## Step 0 — Do these yourself first (not in Antigravity)

- [ ] **Revoke the GitHub token** saved in `.git\config` (GitHub → Settings → Developer settings → Personal access tokens → delete it). Then sign in again with Git Credential Manager.
- [ ] **Replace the Gemini AI key**: create a new one in Google AI Studio, delete the old one.
- [ ] **Back up the live database**: Supabase → Database → Backups (or ask Claude for an export script).
- [ ] **Tell cashiers/manager**: don't refresh or close the browser between logging petty cash / a bank deposit and closing the shift; keep paper vouchers.
- [ ] **Count the drawer by hand** before any deposit — the app's drawer figure (e.g. 3,504 ETB) can be wrong.
- [ ] Use the TEST project (`bishe-v2-test`) for all development. Never test against the live project.

---

## Prompt 1 — Working rules (run once)

```
Update AGENTS.md only (no code changes):
- Replace rule 8 (auto git push) with: "Never git push or deploy unless the user explicitly asks in that same message."
- Add: "All development and testing use the TEST Supabase project (https://zqruekctbxsbqqfijfbv.supabase.co). Never connect to or modify the live project (siioobajphmwzwwarlrr) unless the user explicitly asks."
- Add: "Never store secrets (API keys, tokens, PINs, service_role keys) in code, in the database as plain text, in browser storage, or in git config."
Keep all other rules. Show me the new AGENTS.md.
```

---

## Prompt 2 — Security: staff login and database rules

```
Do NOT git push or deploy. Work only against the TEST Supabase project. Keep every existing feature.

Goal: make staff login and database access secure.

1. Config: remove supabaseUrl, supabaseAnonKey and supabasePublishableKey from lib/core/constants/app_constants.dart. Read them at build time with String.fromEnvironment('SUPABASE_URL') and String.fromEnvironment('SUPABASE_ANON_KEY'). Create run_dev.bat:
   flutter run -d chrome --web-port 7357 --dart-define=SUPABASE_URL=https://zqruekctbxsbqqfijfbv.supabase.co --dart-define=SUPABASE_ANON_KEY=sb_publishable_sH0nQNyK8ia6CIxj2ZrboQ_90RavOFT
   If the values are empty, show a clear "not configured" screen — never fall back to a hard-coded project.

2. Staff login with Supabase Auth: add supabase_flutter. Each staff member is an Auth user with email "<username>@staff.bishe.app" and a 6-digit PIN as password. Create table staff_profiles (id uuid references auth.users, username, full_name, role, is_active). After sign-in, load the role from staff_profiles. Keep the existing role dialog UI and roles: customer, cashier, manager, storekeeper, accountant, admin, super_admin.
   - Delete all default PINs (4450, 2233, 7788, 3344) from staff_authenticator.dart and supabase_wash_repository_impl.dart.
   - Remove every read of staff_credentials.pin_hash from the app, and the get_staff_credentials RPC.
   - The admin "Staff PINs" screen lists staff from staff_profiles; PIN changes go through a Supabase Edge Function that uses the service role key on the server only.
   - Customers must never see the staff roles menu. Staff enter via a discreet "Staff" link or 1.5-second long-press on the logo, then sign in.

3. Database rules — new migration supabase/migrations/20261201_role_based_rls.sql (safe to run twice: DROP POLICY IF EXISTS before each CREATE):
   - Security-definer functions my_role() and has_role(text[]) reading staff_profiles for auth.uid().
   - Remove every policy that allows anon with USING (true) / WITH CHECK (true) on: wash_bookings, daily_closings, commission_logs, cash_handovers, bank_deposits, urgent_cash_expenses, bank_incoming_transactions, station_bays, staff_members, staff_credentials and any petty cash, retail, shower, inventory tables.
   - Access by job: cashier and manager read/insert/update bookings, closings, deposits, petty cash; accountant reads all money tables and can mark verified; storekeeper reads/writes inventory; admin everything. No DELETE for anyone except super_admin.
   - Anonymous customers get NO direct access to bookings. Add security-definer RPCs: station_status() (queue counts only), create_customer_booking(...) (price taken from wash_packages on the server; phone required), track_booking(plate_or_phone) (status and cars ahead only). wash_packages stays readable by anon.

4. Hermetic tests (MockClient, no network): the app contains no hard-coded PIN and no hard-coded Supabase URL; a cashier cannot read admin-only data.

When done, list every changed file and every manual step I must do in the Supabase dashboard.
```

---

## Prompt 3 — Money correctness: one set of numbers everywhere

```
Do NOT git push or deploy. Do NOT insert, edit or delete live data. Work against the TEST Supabase project.

Problem: money totals disagree across screens. Live example, 30 Nov 2026:
- Cashier Money tab top cards: Today Revenue 0, Cash 0, Digital 0 (33 cars washed)
- Cashier Money tab buttons: Cash Br 21,500 (32), Digital Br 31,540 (28)
- Cashier Wash History "Today": 33 cars, revenue Br 31,400, cash 8,400 / digital 23,000 — and the list shows bookings dated 29 Nov
- Admin Overview "Today": 33 cars, revenue 0 ETB, commission pool 0 ETB
- Accountant "Today": VAT 0, net revenue 0, 0 digital receipts (Admin Sentinel shows 28 digital transactions)
- Day closing 30/11: cash 3,600, petty cash 555, deposit 0 → shows "Drawer remaining 3,504" (correct: 3,045). The night manager's custody and "Deposit to bank" also show 3,504, and the manager's screen shows petty cash Br 0.

Fix:
1. Create ONE shared calculation service (lib/core/services/financial_totals_service.dart) used by every screen for: cars/carpets/showers/retail counts, gross revenue, cash, digital by provider, VAT (15% car wash only; carpet, shower, retail 0%), net revenue, commission pool, petty cash, bank deposits, cash handed over, drawer remaining. No screen calculates these itself.
2. Time: use Africa/Addis_Ababa (UTC+3) everywhere. "Today" = local calendar day 00:00–23:59. A shift view must be labelled "Current shift (since last closing)", never "Today".
3. Drawer remaining = cash collected − petty cash − bank deposits − cash handed over. Night custody amount and "Deposit Cash to Owner Bank" use this same formula. Petty cash logged by the day cashier must show on the manager's screen. Unit test: 3,600 − 555 = 3,045.
4. Commission: pool = admin-editable % (default 15%) of net revenue after VAT for car + carpet. Each on-duty washer's share = their seniority tier %. If on-duty shares don't total 100% (currently 8 washers × 25% = 200%), show a red warning to admin and split proportionally (normalise) until fixed. Labels: header "Pool: 15% of net revenue (after VAT)", per washer "Share: 25% of pool · Earned today: X ETB". The 7-day matrix and the monthly payout must use the same service so they match.
5. After a shift is closed, the cashier cannot edit paid bookings from that shift; only admin can, with a required reason saved to the audit log.
6. Hermetic tests: feed one fixed set of bookings, petty cash and deposits to every screen's data source and assert all screens show identical totals.

Run flutter test. List changed files and explain each formula in plain English.
```

---

## Prompt 4 — Data saving and sharing across devices

```
Do NOT git push or deploy. Do NOT delete live data. Work against the TEST Supabase project.

Goal: every device shows the same data within 2 seconds, and no record is ever lost or overwritten.

1. Save what is currently memory-only: petty cash (recordPettyCashExpense), bank deposits (recordBankDeposit) and washer attendance (recordWasherDailyAttendance) in app_state_notifier.dart are kept only in memory — lost on refresh and invisible to other devices. Save each immediately: petty cash → urgent_cash_expenses, deposits → bank_deposits (both tables exist and are empty), attendance → new table washer_attendance. Daily closing reads petty cash and deposits from these tables.

2. Proper tables instead of text blobs: stop storing lists as one JSON text in staff_credentials (app_config_shower_records, app_config_retail_sales, app_config_stock_transactions, app_config_consumables, app_config_customer_feedback, app_config_staff_actions). Create tables shower_records, retail_sales, stock_transactions, consumables, customer_feedback, staff_actions — one row per record, with created_at/updated_at. Insert/update single rows; never overwrite a whole list. Keep every record permanently (remove the 120 retail-sales and 60 staff-actions caps). One-time migration copies existing blob contents into the new tables WITHOUT deleting the old rows.

3. Live updates: replace the 7-second check in startStationSync / checkStationSyncTimestamps (it only looks at the newest booking by created_at, so changes to older bookings never reach other devices) with Supabase Realtime on wash_bookings, station_bays, daily_closings, commission_logs, urgent_cash_expenses, bank_deposits and the new tables. Add updated_at + trigger to wash_bookings. Fallback poll every 30 s compares max(updated_at).

4. Bays: write Postgres function finish_booking(booking_id) (security definer) that completes/cancels/postpones the booking AND frees its bay in one step; use it from the app. Admin action "Release stuck bay" with a required reason, logged. Trim plates and remove tab/newline characters on save.

5. No silent fallbacks: when a Supabase write fails (createBooking, updateWashStatus, processPayment, assignBayAndWasher, postponeBooking, closings, deposits, petty cash), do NOT save only to the local fallback. Put it in a visible "Not saved yet — retrying" outbox persisted in browser storage, retry automatically when online, show a red banner with the count, and block shift closing while the outbox is not empty.

6. Prevent double actions: payments and status changes check the current state on the server (e.g. update … where id = X and status = 'readyForPickup' and is_paid = false). If 0 rows changed, show "Already updated on another device".

7. Hermetic tests (MockClient): device A changes an OLDER booking → device B receives it; a failed write appears in the outbox; two simultaneous retail sales are both saved; petty cash survives a reload.

Run flutter test and list changed files.
```

---

## Prompt 5 — Save the free-tier quota (5 GB egress/month)

```
Do NOT git push or deploy. Do NOT delete live data. Work against the TEST Supabase project.
Goal: keep Supabase egress under 300 MB/month without losing any stored data. (Builds on Prompt 4's Realtime and proper tables.)

1. Photos: move receipt/slip images out of table columns (wash_bookings.receipt_url, bank_deposits, urgent_cash_expenses) into a private Supabase Storage bucket "receipts" readable by staff roles only; tables keep only the file path. Compress to max 1280 px, JPEG quality 70 before upload. Download an image only when the user taps "View receipt". One-time script moves existing embedded images to Storage without deleting any booking.
2. Columns: never use select=* on growing tables. Each screen's query lists only the columns it shows; queue/history never include image columns.
3. Realtime events: apply the received row to local state (insert/update/remove that one record) — do NOT reload the whole list.
4. Delta loading: on app open or reconnect, fetch only rows with updated_at > last sync time stored on the device.
5. Default window = today (Africa/Addis_Ababa). History: "Load older" with pages of 50.
6. Reports on the server: Postgres functions (security definer, staff roles only) return totals for a date range — revenue by service, cash/digital by provider, VAT, net revenue, commission pool, petty cash, deposits, counts. Admin, accountant, P&L and closing screens call these instead of downloading all bookings. They must use the same formulas as Prompt 3's service.
7. Master data (packages, prices, service items, staff list, reels, settings): cache in browser storage with a version number; refetch only on a Realtime change for that table or once per day. Remove the 60-second full reload of config lists.
8. Pause syncing and Realtime when the screen is hidden or locked; resume with a delta fetch.
9. Audit log (sentinel_audit_ledger, now 32 MB for 855 rows): store only changed fields and money/status values — no images, no full rows. Admin view pages 50 at a time. Add a monthly CSV export button, then a nightly pg_cron job removing entries older than 90 days only after that month was exported.
10. Admin Station Health card: show "Supabase data used this month (estimate)" from a counter of response sizes, and turn the Sentinel battery orange below 30% and red below 15%.
11. Hermetic tests: queue queries never request image columns; a status change updates one record without a list reload.

Run flutter test and list changed files.
```

---

## Prompt 6 — Settings, AI key and website caching

```
Do NOT git push or deploy. Keep all existing features.

1. Create table app_settings (key text primary key, value jsonb, updated_at) — readable by staff roles, writable by admin only. Move service items, pricing rules, TikTok reels config and the customer hotline number there (they are currently stored inside staff_credentials rows). Use ONE station phone number from settings everywhere (screen shows 0930696535 while app_constants has 0910046553 / 0983948888).
2. Remove the Gemini API key from the database and from browser localStorage completely. Create a Supabase Edge Function "ai-executive" that holds the key as a secret and calls Gemini on the server. bishe_ai_executive_service.dart calls only that function.
3. vercel.json: keep "no-cache" (revalidate) for index.html, flutter_bootstrap.js, main.dart.js, flutter_service_worker.js and version.json; cache images and fonts for 30 days; keep the SPA rewrite to index.html.
4. Load the Amharic font only once (currently both the asset NotoSansEthiopic and Google Fonts load); remove emoji usage so the ~250 KB emoji font is not downloaded; compress bishe_logo.jpg (375 KB) to under 80 KB.
5. main.dart ErrorWidget: make "Refresh Screen" actually reload (web: window.location.reload via conditional import; other platforms: rebuild app root).
6. Remove the "Clear All Bookings" tile from the admin Pricing & Team tab (the database function was already dropped).

Run flutter test and list changed files.
```

---

## Prompt 7 — Screens, wording and readability

```
Do NOT git push or deploy. Keep all features; only fix display, wording and permissions listed here. All text via state.tr with EN / OM / AM.

Customer side:
1. Customer header: logo, short title "BISHE", language button only — remove logout and the AI button from the customer header (AI concierge can be a card on the Station tab). Title must never truncate at 360 px width.
2. Feedback: 1–5 stars with honest labels (1 Very poor, 2 Poor, 3 Okay, 4 Good, 5 Excellent) and optional comment.
3. Booking: phone number required (Ethiopian format validation); rename "Full Name or Car Type" to "Your name"; nothing pre-selected; the customer picks EITHER a preset package OR custom items, and only the chosen one appears in the total.
4. Move TikTok reels from the Track tab to the Station tab.
5. Truncated labels ("At Customer Home (Van Was…", Amharic service names, tracking hint): allow 2 lines.

Staff side:
6. Replace raw key "onDutyWashers" with a translated string. Fix plurals everywhere ("1 car", "1 exchange", "1 car ahead").
7. Use "ETB" consistently, never "Br".
8. Contrast (minimum 4.5:1): Accountant "Drawer Remaining" (black on dark), roles drawer (white on white), disabled buttons (grey on grey), selected "At Station" card (blue on blue), queue price text.
9. Tab bars: scrollable with a visible fade/arrow so the Accountant's 4th tab (P&L) is discoverable; tab text never below 13 px.
10. Short titles: "Cashier", "Manager", "Admin", "Accountant", "Storekeeper" instead of "Cashier Station Operatio…", "Operations Manager Hub…", "Executive Administration …", "Car Wash & Carpet Consolidated Fi…".
11. Admin: fix missing tile images (Retail, Payroll, Staff PINs). Reduce the three stacked headers (title + desk banner + profile card) to one.
12. Money & Closing: one neutral style for Deposit / Petty cash / Closing buttons; reserve orange and red for warnings only.
13. Storekeeper: English mode shows English-only labels (no Amharic in brackets); stock gauges show the real % against the minimum level; header says "X items low" when any item is low; remove the delete (bin) button for storekeeper (admin only); make Rapid Refill items compact (2 per row on tablets).
14. Remove empty brackets after names ("Vitz A11614 ()").

Run flutter test and list changed files.
```

---

## Prompt 8 — Clean-up (last)

```
Do NOT git push or deploy. Pure refactor: no behaviour or UI change.

1. Split lib/features/booking_service/presentation/state/app_state_notifier.dart (200+ KB) into focused notifiers/services: queue & bays, payments & closings, commissions & payroll, inventory & retail, settings & AI. Keep the public API used by screens working (add a facade if needed).
2. Split the largest screens (admin_dashboard_screen, accountant_dashboard_screen, pricing_management_screen, storekeeper_dashboard_screen, bishe_ai_executive_sheet) so each tab and dialog is its own file under 800 lines.
3. Replace deprecated withOpacity(...) with withValues(alpha: ...).
4. Delete lib/features/prototypes and its tests if no screen uses them (check first and tell me).
5. List unused tables (user_profiles, cash_handovers) for me to drop later — do NOT drop them.

Run flutter analyze and flutter test; both must be clean. List changed files.
```

---

## Prompt 9 — Super AI Sentinel: see every action (run after Prompts 2–5)

```
Do NOT git push or deploy. Do NOT delete live data. Work against the TEST Supabase project. Python changes are in sentinel/, Flutter changes in lib/, SQL in supabase/migrations/.

Goal: the Sentinel shows EVERY action in the app — who, what, when, on which record — and cannot be tampered with.

1. One central activity log: create table activity_log (id bigserial, at timestamptz default now(), actor_id uuid, actor_name text, actor_role text, device_id text, action text, entity text, entity_id text, summary text, changes jsonb, risk_score int default 0, flags text[]). Insert-only for staff and anon via an RPC log_activity(...) (security definer) that fills actor_id/name/role from auth.uid() + staff_profiles — never trusted from the client. No UPDATE or DELETE for anyone.
2. Database triggers: attach an audit trigger to ALL operational tables — wash_bookings, station_bays, daily_closings, commission_logs, urgent_cash_expenses, bank_deposits, washer_attendance, shower_records, retail_sales, stock_transactions, consumables, customer_feedback, wash_packages, app_settings, staff_profiles, bank_incoming_transactions. Store only CHANGED fields with old/new values (no images, no full rows) and a readable summary, e.g. "Status Drying → Ready", "Price 500 → 350 ETB". Keep the existing fraud rules (price cut after payment, downgrade, voided wash, duplicate ref, VAT change, commission out of range) and add: petty cash over a limit, deposit amount ≠ drawer remaining, edit of a closed-shift booking, PIN changed, price changed.
3. App events: from the Flutter app call log_activity for actions that don't change a table — staff login/logout/failed PIN, screen opened, receipt printed, CSV exported, customer started/abandoned a booking, customer tracked a car. Batch them (send at most every 30 s) to save egress.
4. Sentinel ingestion: read activity_log incrementally (id > last id) instead of sentinel_audit_ledger. Authenticate as a dedicated read-only staff account with role 'sentinel' (credentials only in sentinel/config.json, which stays git-ignored). Add an RLS policy so only 'sentinel' and 'super_admin' can read activity_log; remove anon read from sentinel_audit_ledger.
5. Sentinel console:
   - Columns: Time (Africa/Addis_Ababa), Staff (name + role), Device, Action, Record (plate/tag/item), What changed, Risk.
   - Filters: by staff, role, date, action type, risk level; search by plate/phone.
   - "Per staff" view: everything one person did today/this week.
   - Remove all delete/clear/prune buttons for events. Local SQLite keeps everything; add "Export CSV" instead.
   - Show the true event count (server max id vs local count) and warn if they differ.
   - Today's revenue and totals must come from the same server report functions as the app (Prompt 5), not its own calculation.
6. Console security: remove Access-Control-Allow-Origin: * ; accept requests only from http://127.0.0.1:<port>; require a local password set in config.json (session cookie) for the console and every POST.
7. Alerts: Telegram + Windows toast for risk_score >= 2 immediately, and a daily summary at 21:00 (cars, revenue, cash vs drawer, anomalies, top/bottom washer).
8. Unit tests (python -m unittest, no network): a price change produces an event with old/new values and the staff name; events cannot be deleted through the console API; console rejects requests without the password.
Run the tests and list changed files.
```

---

## After all prompts — before going live

- [ ] Until Prompt 9 is done: don't use the Sentinel's delete / clear / prune buttons, and close other browser tabs while its console is open.
- [ ] Ask Claude to re-test every screen on the TEST project (same screen-by-screen check).
- [ ] Do the two-device test: change an older car on one device, watch it update on the other.
- [ ] Clean the live data with Claude's help: remove test car "1234", release Bay 2 (PICKUP B52547, completed 29 Nov).
- [ ] Create new staff logins (new PINs) in the live project.
- [ ] Decide yourself when to push and deploy.
