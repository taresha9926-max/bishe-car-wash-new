package com.bishe.sentinel

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.text.InputType
import android.widget.Button
import android.widget.CheckBox
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity

/**
 * Settings for this phone: a name (e.g. "Manager phone", "Brighten phone") and the
 * token the Admin set for this phone in the BISHE app (PayGuard card → Set token).
 */
class SettingsActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_settings)

        val etName = findViewById<EditText>(R.id.etDeviceName)
        val etToken = findViewById<EditText>(R.id.etToken)
        val cbShow = findViewById<CheckBox>(R.id.cbShowToken)
        val btnSave = findViewById<Button>(R.id.btnSaveSettings)

        etName.setText(PayGuardPrefs.deviceName(this))
        etToken.setText(PayGuardPrefs.token(this))

        cbShow.setOnCheckedChangeListener { _, show ->
            etToken.inputType = if (show) {
                InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD
            } else {
                InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
            }
            etToken.setSelection(etToken.text.length)
        }

        btnSave.setOnClickListener {
            val name = etName.text.toString().trim()
            val token = etToken.text.toString().trim()
            if (name.isEmpty()) {
                etName.error = "Enter a name for this phone"
                return@setOnClickListener
            }
            if (token.length < 12) {
                etToken.error = "The token has at least 12 characters"
                return@setOnClickListener
            }
            PayGuardPrefs.save(this, name, token)
            // Report straight away so the BISHE app shows this phone within seconds.
            SupabaseClient.sendHeartbeat(context = applicationContext, batteryLevel = currentBattery())
            restartService()
            Toast.makeText(this, "Saved. Checking with the server…", Toast.LENGTH_SHORT).show()
            finish()
        }
    }

    private fun currentBattery(): Int {
        val bm = getSystemService(BATTERY_SERVICE) as? android.os.BatteryManager ?: return -1
        return bm.getIntProperty(android.os.BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }

    private fun restartService() {
        val intent = Intent(this, SentinelService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(intent) else startService(intent)
    }
}
