package com.miqat.pro

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class MiqatCompactWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            updateWidget(context, appWidgetManager, id)
        }
    }

    companion object {
        const val PREFS_NAME = "miqat_widget_prefs"

        fun updateAll(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(
                ComponentName(context, MiqatCompactWidgetProvider::class.java)
            )
            for (id in ids) updateWidget(context, mgr, id)
        }

        private fun updateWidget(
            context: Context,
            mgr: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val nextName = prefs.getString("next_name", "الصلاة القادمة") ?: "الصلاة القادمة"
            val nextTime = prefs.getString("next_time", "--:--") ?: "--:--"
            val hijri = prefs.getString("hijri_date", "مِيقَات") ?: "مِيقَات"
            val location = prefs.getString("location", "افتح التطبيق لتحديث المواقيت")
                ?: "افتح التطبيق لتحديث المواقيت"

            val views = RemoteViews(context.packageName, R.layout.widget_prayer_compact)
            views.setTextViewText(R.id.wc_hijri, hijri)
            views.setTextViewText(R.id.wc_next_name, nextName)
            views.setTextViewText(R.id.wc_next_time, nextTime)
            views.setTextViewText(R.id.wc_location, location)

            val launchIntent = Intent(context, MainActivity::class.java)
            val pi = PendingIntent.getActivity(
                context,
                10,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_compact_root, pi)
            mgr.updateAppWidget(appWidgetId, views)
        }
    }
}
