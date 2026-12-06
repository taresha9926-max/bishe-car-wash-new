package com.bishe.sentinel

import android.content.Context

/**
 * This phone's PayGuard settings, typed by the Admin in the Settings screen.
 * The token identifies this phone (Manager, Brighten, ...) to the server; it is
 * never built into the APK. Kept only in this app's private storage.
 */
object PayGuardPrefs {
    private const val FILE = "payguard_settings"
    private const val KEY_NAME = "device_name"
    private const val KEY_TOKEN = "secret_token"
    private const val KEY_LAST_OK_AT = "last_ok_at"
    private const val KEY_LAST_PHONE = "last_phone_name"
    private const val KEY_LAST_ERROR = "last_error"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    fun deviceName(context: Context): String = prefs(context).getString(KEY_NAME, "") ?: ""
    fun token(context: Context): String = prefs(context).getString(KEY_TOKEN, "") ?: ""
    fun hasToken(context: Context): Boolean = token(context).isNotBlank()

    fun save(context: Context, deviceName: String, token: String) {
        prefs(context).edit()
            .putString(KEY_NAME, deviceName.trim())
            .putString(KEY_TOKEN, token.trim())
            // New settings: forget the old result so the screen does not show a stale "connected".
            .remove(KEY_LAST_OK_AT)
            .remove(KEY_LAST_PHONE)
            .remove(KEY_LAST_ERROR)
            .apply()
    }

    /** Result of the last heartbeat, shown on the main screen. */
    fun recordOk(context: Context, phoneName: String?) {
        prefs(context).edit()
            .putLong(KEY_LAST_OK_AT, System.currentTimeMillis())
            .putString(KEY_LAST_PHONE, phoneName ?: "")
            .remove(KEY_LAST_ERROR)
            .apply()
    }

    fun recordError(context: Context, error: String) {
        prefs(context).edit().putString(KEY_LAST_ERROR, error).apply()
    }

    fun lastOkAt(context: Context): Long = prefs(context).getLong(KEY_LAST_OK_AT, 0L)
    fun lastPhoneName(context: Context): String = prefs(context).getString(KEY_LAST_PHONE, "") ?: ""
    fun lastError(context: Context): String = prefs(context).getString(KEY_LAST_ERROR, "") ?: ""
}
