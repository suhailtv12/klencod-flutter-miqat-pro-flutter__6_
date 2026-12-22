package com.miqat.pro

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings

class AdhanAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val prayerName = intent.getStringExtra(AdhanForegroundService.EXTRA_PRAYER_NAME) ?: "الصلاة"
        val prayerTime = intent.getStringExtra(AdhanForegroundService.EXTRA_PRAYER_TIME) ?: ""
        val audioUrl = intent.getStringExtra(AdhanForegroundService.EXTRA_AUDIO_URL) ?: ""

        val serviceIntent = Intent(context, AdhanForegroundService::class.java).apply {
            action = AdhanForegroundService.ACTION_START
            putExtra(AdhanForegroundService.EXTRA_PRAYER_NAME, prayerName)
            putExtra(AdhanForegroundService.EXTRA_PRAYER_TIME, prayerTime)
            putExtra(AdhanForegroundService.EXTRA_AUDIO_URL, audioUrl)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(serviceIntent)
        } else {
            context.startService(serviceIntent)
        }

        val prefs = context.getSharedPreferences(
            MiqatCompactWidgetProvider.PREFS_NAME,
            Context.MODE_PRIVATE
        )
        val lockEnabled = prefs.getBoolean("prayer_lock_enabled", false)
        val requireOath = prefs.getBoolean("prayer_lock_require_oath", true)

        if (lockEnabled) {
            val lockIntent = Intent(context, PrayerLockActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra(PrayerLockActivity.EXTRA_PRAYER_NAME, prayerName)
                putExtra(PrayerLockActivity.EXTRA_PRAYER_TIME, prayerTime)
                putExtra(PrayerLockActivity.EXTRA_REQUIRE_OATH, requireOath)
                putExtra(PrayerLockActivity.EXTRA_IS_TEST, false)
            }
            context.startActivity(lockIntent)
            return
        }

        val canOverlay = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(context)
        } else true

        if (canOverlay) {
            val overlayIntent = Intent(context, AdhanOverlayService::class.java).apply {
                putExtra(AdhanForegroundService.EXTRA_PRAYER_NAME, prayerName)
                putExtra(AdhanForegroundService.EXTRA_PRAYER_TIME, prayerTime)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(overlayIntent)
            } else {
                context.startService(overlayIntent)
            }
        }
    }
}
