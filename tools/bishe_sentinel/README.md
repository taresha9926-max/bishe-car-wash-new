# Bishe PayGuard Sentinel: Standalone Android Companion

## Overview
A dedicated, lightweight Android service app designed to run silently on the phone with the official SIM card (or Admin's phone) to automate real-time digital payment cross-referencing for Bishe Car Wash.

---

## 🚀 How It Works

1. **Passive SMS Interception**:
   - Listens for incoming SMS from **Ethio Telecom Telebirr** (`127`, `telebirr`) and **Commercial Bank of Ethiopia** (`CBE`, `CBEMB`).
   - Runs with priority `999` using `android.provider.Telephony.SMS_RECEIVED`.

2. **Zero-Latency Ingestion into Supabase**:
   - Immediately forwards raw SMS to the Supabase backend RPC:
     `POST /rest/v1/rpc/ingest_bank_sms`
   - Supabase parses:
     - Exact Transaction Reference (e.g. `DKK0G3C37O` for Telebirr, or CBE receipt URL `mbreciept.cbe.com.et/v2-hfHCx...`).
     - Transferred Amount (ETB).
     - Payer Name & Phone.
     - Automatically matches any pending wash booking awaiting payment!

3. **Continuous Background Heartbeat**:
   - Reports battery %, phone name and app version every 5 minutes to Supabase `rpc/update_sentinel_heartbeat`.
   - The Admin's PayGuard card shows each phone separately: Online, Offline (with last report time) or **Never reported**.

4. **One token per phone (since 1.1.0)**:
   - Each receiving phone (Manager, Brighten, ...) is a row in `payguard_phones`; its token is stored only as a hash.
   - Admin: BISHE app → PayGuard card → phone → **Set token** (or Generate).
   - Phone: PayGuard app → **Settings** → phone name + the same token → Save. The main screen then shows
     CONNECTED with the name the server knows this phone by, or the server's refusal reason.
   - No token is built into the APK.

---

## 🛠 Prerequisites & Installation

### Option 1: Open in Android Studio
1. Open Android Studio -> **Open an Existing Project** -> Select `tools/bishe_sentinel`.
2. Connect your Android test phone via USB with USB Debugging enabled.
3. Click **Run 'app'** (Green play button).

### Option 2: Build APK via Terminal
```bash
cd tools/bishe_sentinel
# LIVE station project (default):
./gradlew assembleRelease
# TEST project (try new builds here first):
./gradlew assembleDebug -Ppayguard.supabaseUrl=https://zqruekctbxsbqqfijfbv.supabase.co -Ppayguard.anonKey=<TEST anon key>
# APKs: app/build/outputs/apk/<release|debug>/
```

---

## 🔋 Android Battery Optimization Settings (CRITICAL)

To ensure Android does not kill the Sentinel service when the phone screen is off or in deep sleep:

1. **In Bishe Sentinel App**:
   - Tap **"Disable Battery Optimization"** -> Select **"Allow" / "No Restrictions"**.
2. **On Xiaomi / Redmi / POCO (MIUI / HyperOS)**:
   - Go to **Settings** > **Apps** > **Manage Apps** > **Bishe Sentinel**.
   - Enable **Autostart**.
   - Under **Battery Saver**, select **No Restrictions**.
3. **On Samsung (One UI)**:
   - Go to **Settings** > **Battery and device care** > **Battery** > **Background usage limits**.
   - Add **Bishe Sentinel** to **Never sleeping apps**.
4. **On Tecno / Infinix (HiOS / XOS)**:
   - Go to **Phone Master** > **Auto-start management** > Allow **Bishe Sentinel**.

---

## 🧪 Built-in Simulation & Testing

The app includes 2 diagnostic buttons in the UI:
1. **"Test Mock Telebirr SMS (350 ETB)"**: Sends a sample Telebirr credit alert to Supabase.
2. **"Test Mock CBE SMS (1,200 ETB)"**: Sends a sample CBE credit alert with receipt link to Supabase.

You can verify instant reception in the Admin Dashboard under **"Bank SMS Feed"**!

---

## Subdirectories & Boundaries
- [app](./app/README.md): Bishe Sentinel Android Application Module

## Verification
- Run: `./gradlew test`

## Invariants
- [AndroidManifest.xml:RECEIVE_SMS] Requires high-priority SMS broadcast permission grant
- [SentinelService:lifecycle] Runs as persistent foreground service with battery optimization exclusion

## Side Effects
- [SmsReceiver:rpc] Network I/O: Posts intercepted SMS payloads to Supabase `ingest_bank_sms` RPC
- [SentinelService:heartbeat] Network I/O: Sends periodic heartbeat telemetry to Supabase `update_sentinel_heartbeat`
