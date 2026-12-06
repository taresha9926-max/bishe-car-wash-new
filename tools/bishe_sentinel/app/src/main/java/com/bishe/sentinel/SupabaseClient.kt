package com.bishe.sentinel

import android.content.Context
import android.util.Log
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONObject
import java.util.concurrent.TimeUnit

object SupabaseClient {
    private const val TAG = "BisheSentinel"

    // Project URL and public anon key come from the build (see app/build.gradle).
    // The per-phone token comes from Settings (PayGuardPrefs), never from code.
    private val supabaseUrl: String get() = BuildConfig.SUPABASE_URL
    private val anonKey: String get() = BuildConfig.SUPABASE_ANON_KEY

    private val httpClient = OkHttpClient.Builder()
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(15, TimeUnit.SECONDS)
        .build()

    private val jsonMediaType = "application/json; charset=utf-8".toMediaType()

    private fun rpcRequest(fn: String, payload: JSONObject): Request =
        Request.Builder()
            .url("$supabaseUrl/rest/v1/rpc/$fn")
            .header("apikey", anonKey)
            .header("Authorization", "Bearer $anonKey")
            .header("Content-Type", "application/json")
            .post(payload.toString().toRequestBody(jsonMediaType))
            .build()

    /** The server answers {"success": false, "error": "..."} with HTTP 200 for a bad token. */
    private fun serverError(body: String?): String? = try {
        val json = JSONObject(body ?: "")
        if (json.optBoolean("success", true)) null else json.optString("error", "Refused")
    } catch (ignored: Exception) {
        null
    }

    /**
     * Ingest bank SMS by calling Supabase RPC `ingest_bank_sms`. The server works out
     * which phone sent it from this phone's token.
     */
    fun ingestBankSms(
        context: Context,
        rawSms: String,
        provider: String,
        callback: (Boolean, String?) -> Unit
    ) {
        val token = PayGuardPrefs.token(context)
        if (token.isBlank()) {
            val msg = "No token set. Open Settings and enter this phone's token."
            Log.e(TAG, "SMS not sent: $msg")
            PayGuardPrefs.recordError(context, msg)
            callback(false, msg)
            return
        }
        try {
            val payload = JSONObject().apply {
                put("p_raw_sms", rawSms)
                put("p_provider", provider)
                put("p_secret_token", token)
            }
            httpClient.newCall(rpcRequest("ingest_bank_sms", payload)).enqueue(object : okhttp3.Callback {
                override fun onFailure(call: okhttp3.Call, e: java.io.IOException) {
                    val msg = if (e is java.net.UnknownHostException) {
                        "No Internet access on phone! Check Mobile Data or Wi-Fi."
                    } else {
                        e.message ?: "Network error"
                    }
                    Log.e(TAG, "Failed to send bank SMS to Supabase: $msg", e)
                    callback(false, msg)
                }

                override fun onResponse(call: okhttp3.Call, response: okhttp3.Response) {
                    val body = response.body?.string()
                    val refused = serverError(body)
                    val ok = response.isSuccessful && refused == null
                    Log.i(TAG, "Supabase ingest_bank_sms response [${response.code}]: $body")
                    if (refused != null) PayGuardPrefs.recordError(context, refused)
                    callback(ok, body)
                }
            })
        } catch (e: Exception) {
            Log.e(TAG, "Exception during ingestBankSms: ${e.message}", e)
            callback(false, e.message)
        }
    }

    /**
     * Report this phone's heartbeat (battery, name, app version) to Supabase RPC
     * `update_sentinel_heartbeat`. The result is saved so the main screen shows
     * whether the server really accepted it.
     */
    fun sendHeartbeat(
        context: Context,
        batteryLevel: Int,
        status: String = "online",
        callback: ((Boolean) -> Unit)? = null
    ) {
        val token = PayGuardPrefs.token(context)
        if (token.isBlank()) {
            PayGuardPrefs.recordError(context, "No token set. Open Settings and enter this phone's token.")
            callback?.invoke(false)
            return
        }
        try {
            val payload = JSONObject().apply {
                put("p_battery", batteryLevel)
                put("p_status", status)
                put("p_secret_token", token)
                put("p_device_name", PayGuardPrefs.deviceName(context))
                put("p_app_version", BuildConfig.VERSION_NAME)
            }
            httpClient.newCall(rpcRequest("update_sentinel_heartbeat", payload)).enqueue(object : okhttp3.Callback {
                override fun onFailure(call: okhttp3.Call, e: java.io.IOException) {
                    Log.e(TAG, "Heartbeat error: ${e.message}")
                    PayGuardPrefs.recordError(context, "No connection: ${e.message ?: "network error"}")
                    callback?.invoke(false)
                }

                override fun onResponse(call: okhttp3.Call, response: okhttp3.Response) {
                    val body = response.body?.string()
                    val refused = serverError(body)
                    if (response.isSuccessful && refused == null) {
                        val name = try { JSONObject(body ?: "").optString("display_name", "") } catch (ignored: Exception) { "" }
                        PayGuardPrefs.recordOk(context, name)
                        Log.d(TAG, "Heartbeat ok [${response.code}] as '$name'")
                        callback?.invoke(true)
                    } else {
                        val msg = refused ?: "Server error ${response.code}"
                        PayGuardPrefs.recordError(context, msg)
                        Log.e(TAG, "Heartbeat refused [${response.code}]: $body")
                        callback?.invoke(false)
                    }
                }
            })
        } catch (e: Exception) {
            Log.e(TAG, "Heartbeat exception: ${e.message}")
            PayGuardPrefs.recordError(context, e.message ?: "Heartbeat failed")
            callback?.invoke(false)
        }
    }
}
