package com.miqat.pro

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.CheckBox
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

class PrayerLockActivity : Activity() {
    companion object {
        const val EXTRA_PRAYER_NAME = "lock_prayer_name"
        const val EXTRA_PRAYER_TIME = "lock_prayer_time"
        const val EXTRA_REQUIRE_OATH = "lock_require_oath"
        const val EXTRA_IS_TEST = "lock_is_test"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // إظهار الشاشة فوق شاشة القفل وإيقاظ الإضاءة
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        }
        window.addFlags(
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_FULLSCREEN
        )

        val prayerName = intent.getStringExtra(EXTRA_PRAYER_NAME) ?: "الصلاة"
        val prayerTime = intent.getStringExtra(EXTRA_PRAYER_TIME) ?: "--:--"
        val requireOath = intent.getBooleanExtra(EXTRA_REQUIRE_OATH, true)
        val isTest = intent.getBooleanExtra(EXTRA_IS_TEST, false)

        setContentView(buildLuxuryUi(prayerName, prayerTime, requireOath, isTest))
    }

    private fun buildLuxuryUi(
        prayerName: String,
        prayerTime: String,
        requireOath: Boolean,
        isTest: Boolean
    ): View {
        val d = resources.displayMetrics.density
        val px = { dp: Int -> (dp * d).toInt() }

        val bg = GradientDrawable(
            GradientDrawable.Orientation.TOP_BOTTOM,
            intArrayOf(
                Color.parseColor("#1D523D"),
                Color.parseColor("#0A251B"),
                Color.parseColor("#04120D")
            )
        )

        val root = ScrollView(this).apply {
            background = bg
            isFillViewport = true
            layoutDirection = View.LAYOUT_DIRECTION_RTL
        }

        val col = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(px(26), px(42), px(26), px(36))
        }

        if (isTest) {
            val badgeBg = GradientDrawable().apply {
                cornerRadius = 99f * d
                setColor(Color.parseColor("#33D9B66F"))
                setStroke(px(1), Color.parseColor("#D9B66F"))
            }
            val testBadge = TextView(this).apply {
                text = "وضع التجربة — لن يُقفل الهاتف فعلياً"
                textSize = 12f
                setTextColor(Color.parseColor("#F2DC9F"))
                background = badgeBg
                setPadding(px(14), px(6), px(14), px(6))
                gravity = Gravity.CENTER
            }
            col.addView(testBadge)
            col.addView(space(px(18)))
        }

        val crescent = TextView(this).apply {
            text = "☾"
            textSize = 54f
            setTextColor(Color.parseColor("#F2DC9F"))
            gravity = Gravity.CENTER
        }
        col.addView(crescent)

        val title = TextView(this).apply {
            text = "حان الآن وقت صلاة $prayerName"
            textSize = 27f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.parseColor("#FBF6EB"))
            gravity = Gravity.CENTER
            setPadding(0, px(12), 0, px(6))
        }
        col.addView(title)

        val timeText = TextView(this).apply {
            text = prayerTime
            textSize = 44f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.parseColor("#E8C97F"))
            gravity = Gravity.CENTER
        }
        col.addView(timeText)

        val verse = TextView(this).apply {
            text = "﴿إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَوْقُوتًا﴾"
            textSize = 16f
            setTextColor(Color.parseColor("#C7D8CD"))
            gravity = Gravity.CENTER
            setPadding(0, px(14), 0, px(26))
        }
        col.addView(verse)

        val cardBg = GradientDrawable().apply {
            cornerRadius = 22f * d
            setColor(Color.parseColor("#1DFFFFFF"))
            setStroke(px(1), Color.parseColor("#66D9B66F"))
        }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            background = cardBg
            setPadding(px(18), px(18), px(18), px(18))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
        }

        val oathBox = CheckBox(this).apply {
            text = "أُقسم بالله العظيم أنني قد أدّيت صلاة $prayerName أو سأقوم إليها الآن"
            textSize = 15f
            setTextColor(Color.parseColor("#F8F3E7"))
            setPadding(px(8), px(8), px(8), px(8))
            isChecked = false
        }

        val confirmBtn = Button(this).apply {
            text = "✓ تأكيد أداء الصلاة وإغلاق"
            textSize = 16f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.parseColor("#14231A"))
            background = resources.getDrawable(R.drawable.widget_btn_gold, theme)
            setPadding(px(18), px(14), px(18), px(14))
            isEnabled = !requireOath
            alpha = if (requireOath) 0.45f else 1f
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = px(14)
            }
            setOnClickListener {
                stopService(Intent(this@PrayerLockActivity, AdhanForegroundService::class.java))
                stopService(Intent(this@PrayerLockActivity, AdhanOverlayService::class.java))
                finish()
            }
        }

        if (requireOath) {
            card.addView(oathBox)
            oathBox.setOnCheckedChangeListener { _, checked ->
                confirmBtn.isEnabled = checked
                confirmBtn.alpha = if (checked) 1f else 0.45f
            }
        }

        card.addView(confirmBtn)
        col.addView(card)

        // زر الإلغاء الآمن (دائماً متاح حتى لا يعلق المستخدم أبداً)
        val cancelBtn = Button(this).apply {
            text = "إلغاء / تأجيل"
            textSize = 14f
            setTextColor(Color.parseColor("#FFD2C9"))
            background = resources.getDrawable(R.drawable.widget_btn_cancel, theme)
            setPadding(px(22), px(12), px(22), px(12))
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = px(14)
            }
            setOnClickListener {
                stopService(Intent(this@PrayerLockActivity, AdhanForegroundService::class.java))
                stopService(Intent(this@PrayerLockActivity, AdhanOverlayService::class.java))
                finish()
            }
        }
        col.addView(cancelBtn)

        root.addView(col)
        return root
    }

    private fun space(heightPx: Int): View = View(this).apply {
        layoutParams = LinearLayout.LayoutParams(1, heightPx)
    }
}
