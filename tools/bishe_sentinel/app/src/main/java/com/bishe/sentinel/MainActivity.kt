package com.bishe.sentinel

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.text.format.DateFormat
import android.widget.Button
import android.widget.TextView
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import java.util.Date

class MainActivity : AppCompatActivity() {

    private lateinit var statusText: TextView
    private lateinit var btnToggleService: Button
    private lateinit var btnBatteryOpt: Button
    private lateinit var btnSettings: Button
    private lateinit var infoText: TextView
    private lateinit var phoneInfoText: TextView

    companion object {
        private const val PERMISSION_REQUEST_CODE = 101
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        statusText = findViewById(R.id.tvStatus)
        btnToggleService = findViewById(R.id.btnToggleService)
        btnBatteryOpt = findViewById(R.id.btnBatteryOpt)
        btnSettings = findViewById(R.id.btnSettings)
        infoText = findViewById(R.id.tvInfo)
        phoneInfoText = findViewById(R.id.tvPhoneInfo)

        checkAndRequestPermissions()

        btnToggleService.setOnClickListener {
            startSentinelService()
        }

        btnBatteryOpt.setOnClickListener {
            requestIgnoreBatteryOptimizations()
        }

        btnSettings.setOnClickListener {
            startActivity(Intent(this, SettingsActivity::class.java))
        }

        updateUiStatus(true)
        if (!PayGuardPrefs.hasToken(this)) {
            startActivity(Intent(this, SettingsActivity::class.java))
        }
    }

    override fun onResume() {
        super.onResume()
        updateUiStatus(true)
    }

    private fun checkAndRequestPermissions() {
        val permissions = mutableListOf(
            Manifest.permission.RECEIVE_SMS,
            Manifest.permission.READ_SMS
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            permissions.add(Manifest.permission.POST_NOTIFICATIONS)
        }

        val missing = permissions.filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }

        if (missing.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, missing.toTypedArray(), PERMISSION_REQUEST_CODE)
        } else {
            startSentinelService()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == PERMISSION_REQUEST_CODE) {
            if (grantResults.all { it == PackageManager.PERMISSION_GRANTED }) {
                Toast.makeText(this, "Permissions granted! Starting Sentinel...", Toast.LENGTH_SHORT).show()
                startSentinelService()
            } else {
                Toast.makeText(this, "SMS permissions are required to capture bank payments.", Toast.LENGTH_LONG).show()
            }
        }
    }

    private fun startSentinelService() {
        val intent = Intent(this, SentinelService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
        updateUiStatus(true)
        Toast.makeText(this, "Bishe Sentinel is actively monitoring!", Toast.LENGTH_SHORT).show()
    }

    private fun requestIgnoreBatteryOptimizations() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val powerManager = getSystemService(POWER_SERVICE) as PowerManager
            if (!powerManager.isIgnoringBatteryOptimizations(packageName)) {
                val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
            } else {
                Toast.makeText(this, "Battery optimization is already unrestricted!", Toast.LENGTH_SHORT).show()
            }
        }
    }

    private fun isNetworkConnected(): Boolean {
        val cm = getSystemService(android.content.Context.CONNECTIVITY_SERVICE) as? android.net.ConnectivityManager ?: return false
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val net = cm.activeNetwork ?: return false
            val cap = cm.getNetworkCapabilities(net) ?: return false
            cap.hasCapability(android.net.NetworkCapabilities.NET_CAPABILITY_INTERNET)
        } else {
            @Suppress("DEPRECATION")
            val netInfo = cm.activeNetworkInfo
            @Suppress("DEPRECATION")
            netInfo != null && netInfo.isConnected
        }
    }

    /** Shows only what really happened: no token, last server answer, or a recent accepted report. */
    private fun updateUiStatus(isRunning: Boolean) {
        val name = PayGuardPrefs.deviceName(this)
        phoneInfoText.text = if (name.isBlank()) "This phone: (no name yet)" else "This phone: $name"

        if (!isRunning) {
            statusText.text = "BISHE PAYGUARD: STOPPED 🔴"
            statusText.setTextColor(0xFFEF4444.toInt())
            return
        }
        if (!PayGuardPrefs.hasToken(this)) {
            statusText.text = "SETUP NEEDED ⚠️"
            statusText.setTextColor(0xFFF59E0B.toInt())
            infoText.text = "No token yet. Tap Settings and enter the token the Admin set for this phone."
            return
        }
        val lastOk = PayGuardPrefs.lastOkAt(this)
        val lastError = PayGuardPrefs.lastError(this)
        val fresh = lastOk > 0 && System.currentTimeMillis() - lastOk < 15 * 60 * 1000L
        when {
            fresh && lastError.isBlank() -> {
                val server = PayGuardPrefs.lastPhoneName(this)
                statusText.text = "BISHE PAYGUARD: CONNECTED 🟢"
                statusText.setTextColor(0xFF10B981.toInt())
                infoText.text = "Server knows this phone as: ${if (server.isBlank()) "?" else server}\n" +
                    "Last report: ${DateFormat.getTimeFormat(this).format(Date(lastOk))}\n" +
                    "Monitoring CBE & Telebirr SMS."
            }
            lastError.isNotBlank() -> {
                statusText.text = "NOT CONNECTED 🔴"
                statusText.setTextColor(0xFFEF4444.toInt())
                infoText.text = "Last answer: $lastError"
            }
            else -> {
                statusText.text = "WAITING FOR FIRST REPORT ⏳"
                statusText.setTextColor(0xFF94A3B8.toInt())
                infoText.text = "The phone reports every 5 minutes. Check Mobile Data or Wi-Fi if this stays."
            }
        }
    }
}
