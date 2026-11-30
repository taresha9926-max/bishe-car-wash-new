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

## Prompt 2 — Security: staff login and database rules — ✅ DONE BY CLAUDE (30 Nov)

Do not send this prompt to Antigravity. Claude finished it in this folder (see "Prompt 2 — what was done" at the end of this file). What is left are the manual steps in that section.

---

## Prompt 3 — Money correctness — ✅ DONE BY CLAUDE (30 Nov)

Do not send to Antigravity. What was done:

- **Root cause found** in the Sentinel's copy of the live data: the old app saved times like `completed_at` as local time without a time zone, so Postgres stored them 3 hours late. A car finished at 21:39 on 29 Nov was stored as 00:39 on 30 Nov, so on 30 Nov the screens showed "33 cars today" but the money (paid 29 Nov) as 0. The app now saves UTC and reads back in local time. Old rows: `supabase/optional_fix_shifted_times.sql` (preview first; run once; take a backup).
- `lib/core/utils/station_time.dart` — "today" = Bishoftu day (UTC+3) on every device.
- `lib/core/services/financial_totals_service.dart` — the only place money is added up. Used by the notifier getters, the daily closing, Cashier Money tab (cards and payment-method buttons — the buttons were all-time totals before), Wash History, Admin overview, Accountant audits and P&L, Financial reports, the commission pool for any period, the weekly matrix and the monthly payout.
- Drawer remaining = cash collected − petty cash − bank deposits (− cash handed over). Night custody = cash received from the day cashier + night cash − night petty cash − night deposits. Petty cash and deposits now record who paid them (cashier or manager); old records are assigned by time (after the day closing = manager). The closing screen shows every line of that sum, including tips (cash tips are in the drawer until they are paid to the washers — the most likely reason the 29/30 Nov closing showed 3,504 instead of 3,045).
- Commission: pool = rate (default 15%) × net revenue after VAT (car wash − 15% VAT + carpet); tips on top, to the washer who served the car. When the on-duty shares are not 100%, admin/accountant see a red warning and the shares are scaled (this already happened in the code, now it is visible).
- After a shift is closed, its paid cars can only be changed by the admin, with a reason saved to the activity log.
- Tests: `test/financial_totals_service_test.dart`.

---

## Prompt 4 — Data saving and sharing across devices

```
Do NOT git push or deploy. Do NOT delete live data. Work against the TEST Supabase project.

Goal: every device shows the same data within 2 seconds, and no record is ever lost or overwritten.

1. Save what is currently memory-only: petty cash (recordPettyCashExpense), bank deposits (recordBankDeposit) and washer attendance (recordWasherDailyAttendance) in app_state_notifier.dart are kept only in memory — lost on refresh and invisible to other devices. Save each immediately: petty cash → urgent_cash_expenses, deposits → bank_deposits (both tables exist and are empty), attendance → new table washer_attendance. Daily closing reads petty cash and deposits from these tables.

2. Proper tables instead of text blobs: stop storing lists as one JSON text in staff_credentials (app_config_shower_records, app_config_retail_sales, app_config_stock_transactions, app_config_consumables, app_config_customer_feedback, app_config_staff_actions). Create tables shower_records, retail_sales, stock_transactions, consumables, customer_feedback, staff_actions — one row per record, with created_at/updated_at. Insert/update single rows; never overwrite a whole list. Keep every record permanently (remove the 120 retail-sales and 60 staff-actions caps). One-time migration copies existing blob contents into the new tables WITHOUT deleting the old rows.

3. Live updates: replace the 7-second check in startStationSync / checkStationSyncTimestamps (it only looks at the newest booking by created_at, so changes to older bookings never reach other devices) with Supabase Realtime on wash_bookings, station_bays, daily_closings, commission_logs, urgent_cash_expenses, bank_deposits and the new tables — for SIGNED-IN STAFF ONLY (cashier, manager, accountant, storekeeper, admin). Customers never open Realtime connections: they keep using the station_status and track_my_bookings RPCs (free tier: 200 connections, 2 million messages/month). Use one Realtime channel per device, not one per table. Add updated_at + trigger to wash_bookings. Fallback poll every 30 s compares max(updated_at).

4. Bays: write Postgres function finish_booking(booking_id) (security definer) that completes/cancels/postpones the booking AND frees its bay in one step; use it from the app. Admin action "Release stuck bay" with a required reason, logged. Trim plates and remove tab/newline characters on save.

5. No silent fallbacks: Prompt 2 already added the outbox (lib/features/auth_roles/data/pending_write_queue.dart): staff saves that fail for network reasons are queued in browser storage, sent in order when online (SupabaseWashRepositoryImpl.flushPendingWrites), and an amber banner shows the count. Extend it: block shift closing while the outbox is not empty, and show saves the server refused (bishe_failed_writes_v1) to the admin. Do not add a second queue.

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
3. Booking: phone number required (Ethiopian format validation); rename "Full Name or Car Type" to "Your name"; nothing pre-selected. Pricing = one base package + optional add-on services (e.g. Body & Underwash + Engine Degreasing). The total shows the package and each add-on on its own line, so nothing is counted twice. A customer may also choose add-ons only, with no package.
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
5. Sentinel console — ALREADY DONE by Claude on 30 Nov (keep it, do not undo): password login, no cross-site access, no delete/clear/prune of events or anomalies, CSV export, Bishoftu local time, "Record / Staff / What changed" columns, missing-event restore, local-day totals (files: sentinel/web_studio/app.py, templates/index.html, core/event_view.py, core/station_time.py, storage/db.py, tests/test_audit_and_console.py). Only ADD: switch the feed to activity_log, show real staff names from it, and add filters by staff / role / date / action / risk plus a "Per staff" view.
6. Keep the existing offline tests in sentinel/tests passing (python -m unittest discover -s sentinel/tests -t .).
7. Alerts: Telegram + Windows toast for risk_score >= 2 immediately, and a daily summary at 21:00 (cars, revenue, cash vs drawer, anomalies, top/bottom washer).
8. Unit tests (python -m unittest, no network): a price change produces an event with old/new values and the staff name; events cannot be deleted through the console API; console rejects requests without the password.
Run the tests and list changed files.
```

---

## Prompt 10 — App reports its own errors, speed and devices to the Sentinel (run after Prompts 2–4)

```
Do NOT git push or deploy. Do NOT delete live data. Work against the TEST Supabase project. Keep all features.

Goal: the app reports what it experiences so the Sentinel can show Errors & Crashes, Response & Speed and Devices & Sync tabs.

1. Table app_events (id bigserial, at timestamptz default now(), device_id text, app_version text, actor_id uuid, actor_role text, screen text, kind text, name text, duration_ms int, ok boolean, message text, details jsonb). Insert via RPC log_app_events(events jsonb) (security definer) that fills actor_id/actor_role from auth.uid() + staff_profiles (never trusted from the client) and accepts at most 50 events per call. Anon (customers) may insert only kind in ('error','timing','funnel'). Read access: roles 'sentinel' and 'super_admin' only. No UPDATE/DELETE.

2. lib/core/services/app_telemetry.dart — one small service:
   - device_id: random id created once and kept in browser storage; app_version from a build-time --dart-define=APP_VERSION (fallback 'dev').
   - Errors: hook FlutterError.onError, PlatformDispatcher.instance.onError and the ErrorWidget builder; record message, first 15 lines of stack, screen and the last 5 user actions (breadcrumbs).
   - Failed Supabase calls: wrap the repository's _get/_post/_patch so every failure records endpoint (without query values), HTTP status, error text and duration. Never record keys, PINs, phone numbers or receipt images.
   - Timings: measure tap-to-saved for New walk-in, Assign bay, each status change, Collect payment, Daily closing, Deposit, Petty cash; and first-screen load time.
   - Heartbeat: every 5 minutes while the screen is visible: kind 'heartbeat' with screen, signed-in role, Realtime connected yes/no, outbox pending count.
   - Customer funnel: kind 'funnel' for opened booking, chose service, submitted, tracked a car (no personal data).
   - Batch in memory, send every 30 seconds or 50 events, drop oldest beyond 500 if offline, pause when the screen is hidden.
3. Show the version and device id in small text in the staff header (helps support).
4. Sentinel (Python, sentinel/): add tabs "Errors & Crashes" (grouped by message+screen with count, first/last seen, devices, versions; button "Diagnose & fix" using sentinel/core/ai_fix.py), "Response & Speed" (median and slowest per action today vs last 7 days), "Devices & Sync" (each device: last seen, version, role, screen, Realtime, outbox; offline if no heartbeat for 15 min). Read app_events incrementally (id > last id) into the local SQLite. Keep the existing tests in sentinel/tests passing and add tests for grouping and offline detection.
5. Hermetic Flutter tests: an error is queued and sent in a batch; no phone numbers or keys appear in queued events; telemetry is paused when hidden.
Run flutter test and python -m unittest discover -s sentinel/tests -t . and list changed files.
```

---

## After all prompts — before going live

- [ ] Until Prompt 9 is done: don't use the Sentinel's delete / clear / prune buttons, and close other browser tabs while its console is open.
- [ ] Run `supabase/migrations/20261201_sentinel_db_stats.sql` once in Supabase (enables the Sentinel's Quota & Database tab; read-only, sizes only).
- [ ] Ask Claude to re-test every screen on the TEST project (same screen-by-screen check).
- [ ] Do the two-device test: change an older car on one device, watch it update on the other.
- [ ] Clean the live data with Claude's help: remove test car "1234", release Bay 2 (PICKUP B52547, completed 29 Nov).
- [ ] Create new staff logins (new PINs) in the live project.
- [ ] Decide yourself when to push and deploy.


---

## Prompt 2 — what was done (Claude, 30 Nov) and what you must do

### Changed or new files
- `supabase/migrations/20261201_role_based_rls.sql` — rewritten (Antigravity's draft had guessable PINs in it, created logins in a way that usually cannot sign in, and left the old "anyone can read" rules in place).
- `supabase/setup_staff_profiles.sql` — new: links the staff logins you create to their roles. No passwords in it.
- `lib/features/auth_roles/data/staff_session_store.dart` — new: sign-in session, offline unlock (salted PIN hash, never the PIN), 3-day limit, lock after 5 wrong PINs, cashier and manager only.
- `lib/features/auth_roles/data/pending_write_queue.dart` — new: saves made without internet are kept and sent later, in order.
- `lib/features/booking_service/data/repositories/supabase_wash_repository_impl.dart` — Supabase Auth sign-in, token refresh, offline queue, customer RPCs, no PIN fallbacks.
- `lib/features/booking_service/domain/repositories/i_wash_repository.dart`, `wash_repository_impl.dart` — new session/queue/customer methods.
- `lib/features/booking_service/presentation/state/app_state_notifier.dart` — sign-in, logout, customer queue, outbox sending.
- `lib/features/auth_roles/presentation/widgets/role_auth_dialog.dart`, `screens/role_shell_screen.dart` — clear sign-in errors, offline banner.
- `lib/features/admin/presentation/screens/credentials_management_screen.dart` — shows server errors for PIN changes.
- `lib/features/customer/presentation/screens/customer_home_screen.dart`, `live_tracking_screen.dart` — queue and tracking through RPCs; tracking checks every 10 s instead of 3.5 s.
- `lib/core/localization/app_strings.dart` — 5 new EN/OM/AM texts.
- `pubspec.yaml` — `crypto` (was already installed as a sub-package).
- `build_web_release.bat`, `AGENTS.md` rule 6 — release build always includes the Supabase settings.
- Tests: `test/staff_auth_offline_and_customer_rpc_test.dart` (new), `admin_staff_pin_security_test.dart`, `wash_supabase_test.dart`, `edit_booking_details_test.dart`, `payment_process_photo_test.dart`.

### Your steps (TEST project first)
1. `flutter pub get`, then `flutter test`. Send Claude any failures.
2. TEST Supabase → SQL editor → run `supabase/migrations/20261201_role_based_rls.sql`.
3. TEST Supabase → Authentication → Users → Add user, "Auto Confirm", one per role: admin@, cashier@, manager@, accountant@, storekeeper@ `staff.bishe.app`. Password = a new 6-digit PIN for that person (all different; not 4450/2233/7788/3344).
4. SQL editor → run `supabase/setup_staff_profiles.sql`. It lists the linked logins.
5. `run_dev.bat` → test: customer booking and tracking; each staff login; wrong PIN; turn Wi-Fi off after a cashier login → lock → unlock with the same PIN → register a car → Wi-Fi on → the amber banner clears and the car appears on another device.
6. Only after all of that works, the same steps 2–4 on LIVE, then put the LIVE URL and key in `.env.release` and run `build_web_release.bat`.
7. Sentinel on LIVE: put the service_role key in `sentinel/config.json` (local only, already ignored by git). Without it the Sentinel can no longer read the audit log.

### Known limits (on purpose)
- New staff logins are created in the Supabase dashboard, not in the app.
- The customer AI concierge can no longer read the Gemini key (it was readable by anyone). Prompt 6 moves AI to the server.
- The "clear all bookings / receipts / bank SMS" buttons no longer work on the server (they could wipe the station from any browser). Use the SQL editor if ever truly needed.
