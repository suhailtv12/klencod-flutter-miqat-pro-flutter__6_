# ميقات | MIQAT PRO — تطبيق أندرويد (Flutter)

نسخة Android أصلية مبنية بـ **Flutter + Kotlin** مستندة إلى مشروع الويب «ميقات | MIQAT PRO»، مع **مركز أذونات احترافي** يشمل إذن **الظهور فوق التطبيقات الأخرى (`SYSTEM_ALERT_WINDOW`)** وخدمة **Foreground Service** لتشغيل الأذان في الخلفية والمنبهات الدقيقة `AlarmManager`.

## الأذونات المفعّلة في `AndroidManifest.xml`
- `SYSTEM_ALERT_WINDOW`: الظهور فوق التطبيقات الأخرى لإظهار بطاقة الأذان العائمة (`AdhanOverlayService`).
- `FOREGROUND_SERVICE` و `FOREGROUND_SERVICE_MEDIA_PLAYBACK`: تشغيل الأذان الصوتي في الخلفية (`AdhanForegroundService`).
- `USE_FULL_SCREEN_INTENT`: عرض تنبيه الأذان على شاشة القفل.
- `SCHEDULE_EXACT_ALARM` و `USE_EXACT_ALARM`: جدولة الأذان بالدقيقة/الثانية عبر `AlarmManager`.
- `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`: منع النظام من قتل خدمة الأذان.
- `POST_NOTIFICATIONS`: إشعارات Android 13+.
- `ACCESS_FINE_LOCATION` و `ACCESS_COARSE_LOCATION`: GPS للمواقيت والقبلة.
- `RECEIVE_BOOT_COMPLETED`: إعادة الربط بعد إعادة تشغيل الهاتف (`BootReceiver`).
- `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `VIBRATE`.

## كيفية البناء على جهازك (Android Studio / VS Code)
```bash
cd miqat_pro_flutter
flutter pub get
flutter run
# أو لإنتاج ملف APK:
flutter build apk --release
```

> ملاحظة: إذا ظهر أي فرق في إصدار Gradle أو Android Gradle Plugin على جهازك، يمكنك تشغيل `flutter create .` داخل المجلد مع الحفاظ على `lib/` و`assets/` و`AndroidManifest.xml` وملفات Kotlin.

## الشاشات المضمنة
- الرئيسية (`HomeScreen`): ساعة المحراب، التاريخ الهجري والميلادي، الصلاة القادمة، العداد التنازلي، الصلوات الخمس، الآية المتغيرة.
- مواقيت الصلاة (`PrayerTimesScreen`): AlAdhan API، GPS، المدينة/الدولة، طريقة الحساب، المذهب، وجدولة الأذان الدقيق.
- الأذان (`AdhanScreen`): مكتبة GitHub + AlAdhan CDN، اختيار ملف محلي، اختبار `Foreground Service`، واختبار البطاقة العائمة فوق التطبيقات.
- الأذكار (`AdhkarScreen`): عداد تكرار، إعادة تعيين، بحث، مفضلة، نسخ (يعمل بالكامل دون إنترنت).
- الأحاديث (`HadithScreen`): بحث، مفضلة، نسخ ومشاركة (يعمل بالكامل دون إنترنت).
- القبلة (`QiblaScreen`): حساب كروي دقيق + `GPS` + بوصلة `flutter_compass`.
- التقويم (`CalendarScreen`): هجري/ميلادي + تصحيح يدوي + المناسبات الإسلامية.
- مركز الأذونات (`PermissionsScreen`): فحص حي وتفعيل مباشر لجميع الأذونات الخمسة مع تحديث تلقائي عند العودة من إعدادات النظام (`WidgetsBindingObserver`).
