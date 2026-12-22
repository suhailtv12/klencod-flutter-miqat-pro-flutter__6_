package com.miqat.pro

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class MiqatFullWidgetProvider : AppWidgetProvider() {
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
        fun updateAll(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(
                ComponentName(context, MiqatFullWidgetProvider::class.java)
            )
            for (id in ids) updateWidget(context, mgr, id)
        }

        private fun updateWidget(
            context: Context,
            mgr: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(
                MiqatCompactWidgetProvider.PREFS_NAME,
                Context.MODE_PRIVATE
            )
            val views = RemoteViews(context.packageName, R.layout.widget_prayer_full)
            views.setTextViewText(R.id.wf_hijri, prefs.getString("hijri_date", "—"))
            views.setTextViewText(R.id.wf_fajr, prefs.getString("fajr", "--:--"))
            views.setTextViewText(R.id.wf_dhuhr, prefs.getString("dhuhr", "--:--"))
            views.setTextViewText(R.id.wf_asr, prefs.getString("asr", "--:--"))
            views.setTextViewText(R.id.wf_maghrib, prefs.getString("maghrib", "--:--"))
            views.setTextViewText(R.id.wf_isha, prefs.getString("isha", "--:--"))
            views.setTextViewText(
                R.id.wf_location,
                prefs.getString("location", "اضغط لفتح ميقات وتحديث المواقيت")
            )

            val launchIntent = Intent(context, MainActivity::class.java)
            val pi = PendingIntent.getActivity(
                context,
                11,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_full_root, pi)
            mgr.updateAppWidget(appWidgetId, views)
        }
    }
}
