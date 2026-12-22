package com.miqat.pro

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView

class AdhanOverlayService : Service() {
    companion object {
        const val CHANNEL_ID = "miqat_overlay_channel"
        const val NOTIFICATION_ID = 7702
    }

    private var windowManager: WindowManager? = null
    private var overlayView: View? = null

    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel(
                CHANNEL_ID,
                "بطاقة الأذان العائمة",
                NotificationManager.IMPORTANCE_LOW
            )
            getSystemService(NotificationManager::class.java).createNotificationChannel(ch)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
            stopSelf()
            return START_NOT_STICKY
        }

        val notifBuilder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        startForeground(
            NOTIFICATION_ID,
            notifBuilder
                .setContentTitle("ميقات — شاشة الأذان")
                .setContentText("تظهر بطاقة الأذان فوق التطبيقات")
                .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
                .build()
        )

        val prayerName = intent?.getStringExtra(AdhanForegroundService.EXTRA_PRAYER_NAME) ?: "الصلاة"
        val prayerTime = intent?.getStringExtra(AdhanForegroundService.EXTRA_PRAYER_TIME) ?: ""
        showOverlayCard(prayerName, prayerTime)
        return START_NOT_STICKY
    }

    private fun showOverlayCard(prayerName: String, prayerTime: String) {
        removeOverlay()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager

        val density = resources.displayMetrics.density
        val pad = (22 * density).toInt()

        val cardBg = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = 24f * density
            colors = intArrayOf(Color.parseColor("#1D513C"), Color.parseColor("#081D16"))
            orientation = GradientDrawable.Orientation.TOP_BOTTOM
            setStroke((1.5f * density).toInt(), Color.parseColor("#D9B66F"))
        }

        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            background = cardBg
            setPadding(pad, pad, pad, pad)
            layoutDirection = View.LAYOUT_DIRECTION_RTL
        }

        val emblem = TextView(this).apply {
            text = "☾"
            textSize = 36f
            setTextColor(Color.parseColor("#F0D99F"))
            gravity = Gravity.CENTER
        }

        val title = TextView(this).apply {
            text = "حان الآن وقت صلاة $prayerName"
            textSize = 22f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.parseColor("#F8F3E7"))
            gravity = Gravity.CENTER
            setPadding(0, (8 * density).toInt(), 0, (4 * density).toInt())
        }

        val subtitle = TextView(this).apply {
            text = if (prayerTime.isNotBlank()) "الوقت: $prayerTime  ·  حيَّ على الصلاة" else "حيَّ على الصلاة · حيَّ على الفلاح"
            textSize = 15f
            setTextColor(Color.parseColor("#D9B66F"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, (18 * density).toInt())
        }

        val btnRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
        }

        val openBg = GradientDrawable().apply {
            cornerRadius = 14f * density
            setColor(Color.parseColor("#D9B66F"))
        }
        val stopBg = GradientDrawable().apply {
            cornerRadius = 14f * density
            setColor(Color.parseColor("#6E2D24"))
            setStroke((1 * density).toInt(), Color.parseColor("#E58C7E"))
        }

        val openBtn = Button(this).apply {
            text = "فتح ميقات"
            setTextColor(Color.parseColor("#14231A"))
            typeface = Typeface.DEFAULT_BOLD
            background = openBg
            setPadding((18 * density).toInt(), (10 * density).toInt(), (18 * density).toInt(), (10 * density).toInt())
            setOnClickListener {
                val i = Intent(this@AdhanOverlayService, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                startActivity(i)
                stopSelf()
            }
        }

        val spacer = View(this).apply {
            layoutParams = LinearLayout.LayoutParams((12 * density).toInt(), 1)
        }

        val stopBtn = Button(this).apply {
            text = "إيقاف وإغلاق"
            setTextColor(Color.parseColor("#FFF4F2"))
            typeface = Typeface.DEFAULT_BOLD
            background = stopBg
            setPadding((18 * density).toInt(), (10 * density).toInt(), (18 * density).toInt(), (10 * density).toInt())
            setOnClickListener {
                stopService(Intent(this@AdhanOverlayService, AdhanForegroundService::class.java))
                stopSelf()
            }
        }

        btnRow.addView(openBtn)
        btnRow.addView(spacer)
        btnRow.addView(stopBtn)

        container.addView(emblem)
        container.addView(title)
        container.addView(subtitle)
        container.addView(btnRow)

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            (resources.displayMetrics.widthPixels * 0.90).toInt(),
            WindowManager.LayoutParams.WRAP_CONTENT,
            type,
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.CENTER
        }

        overlayView = container
        try {
            windowManager?.addView(container, params)
        } catch (_: Exception) {
            overlayView = null
            stopSelf()
        }
    }

    private fun removeOverlay() {
        overlayView?.let { v ->
            try {
                windowManager?.removeView(v)
            } catch (_: Exception) {}
        }
        overlayView = null
    }

    override fun onDestroy() {
        removeOverlay()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
