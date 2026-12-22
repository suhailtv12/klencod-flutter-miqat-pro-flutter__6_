package com.miqat.pro

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED
        ) {
            // نقطة ربط لإعادة جدولة المنبهات عند إعادة تشغيل الهاتف
            // يمكن توسيعها لقراءة مواقيت اليوم المحفوظة في SharedPreferences وإعادة ضبط AlarmManager.
        }
    }
}
