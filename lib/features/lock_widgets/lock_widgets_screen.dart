import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../core/models/prayer_times_model.dart';
import '../../core/services/adhan_service.dart';
import '../../core/services/prayer_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

class LockWidgetsScreen extends StatefulWidget {
  const LockWidgetsScreen({super.key});

  @override
  State<LockWidgetsScreen> createState() => _LockWidgetsScreenState();
}

class _LockWidgetsScreenState extends State<LockWidgetsScreen> {
  bool _lockEnabled = StorageService.prayerLockEnabled;
  bool _requireOath = StorageService.prayerLockRequireOath;
  PrayerTimesModel? _times;

  @override
  void initState() {
    super.initState();
    _times = StorageService.getPrayerCache();
  }

  Future<void> _syncLockConfig() async {
    await StorageService.setPrayerLockEnabled(_lockEnabled);
    await StorageService.setPrayerLockRequireOath(_requireOath);
    await AdhanService.setPrayerLockConfig(
      enabled: _lockEnabled,
      requireOath: _requireOath,
    );
  }

  Future<void> _refreshWidgets() async {
    final t = _times ?? StorageService.getPrayerCache();
    final h = HijriCalendar.fromDate(
      DateTime.now().add(Duration(days: StorageService.hijriOffset)),
    );
    final next = PrayerService.computeNextPrayer(t);
    await AdhanService.updateWidgets(
      nextName: next?.name ?? 'الصلاة القادمة',
      nextTime: next?.time ?? '--:--',
      hijriDate: '${h.hDay} ${h.longMonthName} ${h.hYear} هـ',
      location: t?.locationLabel ?? StorageService.city,
      fajr: t?.clean('Fajr') ?? '--:--',
      dhuhr: t?.clean('Dhuhr') ?? '--:--',
      asr: t?.clean('Asr') ?? '--:--',
      maghrib: t?.clean('Maghrib') ?? '--:--',
      isha: t?.clean('Isha') ?? '--:--',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('تم تحديث الودجت الفاخرة على الشاشة الرئيسية بنجاح')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = PrayerService.computeNextPrayer(_times);
    final h = HijriCalendar.fromDate(
      DateTime.now().add(Duration(days: StorageService.hijriOffset)),
    );
    final hijriText = '${h.hDay} ${h.longMonthName} ${h.hYear} هـ';

    return Scaffold(
      appBar: AppBar(title: const Text('الودجت وقفل الصلاة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // قسم قفل الهاتف وقت الصلاة مع اليمين والإلغاء والتجربة
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.lock_clock, color: AppTheme.gold, size: 26),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'قفل الجوال عند حلول وقت الصلاة',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.gold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'عند دخول وقت الصلاة تظهر شاشة فاخرة بملء الشاشة تذكّرك بالصلاة، مع خيار يمين أداء الصلاة وزر إلغاء/تأجيل آمن.',
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('تفعيل شاشة قفل الصلاة تلقائياً'),
                    value: _lockEnabled,
                    onChanged: (v) {
                      setState(() => _lockEnabled = v);
                      _syncLockConfig();
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('طلب يمين أداء الصلاة قبل التأكيد'),
                    subtitle: const Text(
                      'يُلزم بتحديد خانة: «أُقسم بالله العظيم أنني قد أدّيت الصلاة».',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _requireOath,
                    onChanged: (v) {
                      setState(() => _requireOath = v);
                      _syncLockConfig();
                    },
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => AdhanService.launchPrayerLockTest(
                      prayerName: next?.name ?? 'المغرب',
                      prayerTime: next?.time ?? '18:05',
                      requireOath: _requireOath,
                    ),
                    icon: const Icon(Icons.play_circle_fill),
                    label: const Text('تجربة قفل الصلاة الآن (شامل اليمين والإلغاء)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // معاينة الودجت المختصر
          const Text('معاينة الودجت المختصر (الصلاة القادمة)',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF1B4D38), Color(0xFF061711)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.gold.withOpacity(0.55), width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hijriText,
                          style: const TextStyle(
                              color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(next?.name ?? 'الصلاة القادمة',
                          style: const TextStyle(
                              color: Color(0xFFF8F3E7), fontSize: 19, fontWeight: FontWeight.bold)),
                      Text(_times?.locationLabel ?? StorageService.city,
                          style: const TextStyle(color: Color(0xFFA8BDB0), fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.gold.withOpacity(0.35)),
                  ),
                  child: Column(
                    children: [
                      const Text('☾', style: TextStyle(color: AppTheme.goldBright, fontSize: 16)),
                      Text(next?.time ?? '--:--',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // معاينة الودجت الكامل
          const Text('معاينة الودجت الكامل (الصلوات الخمس)',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF1B4D38), Color(0xFF061711)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.gold.withOpacity(0.55), width: 1.5),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('☾  مِيقَات · مواقيت اليوم',
                        style: TextStyle(
                            color: AppTheme.goldBright, fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(hijriText,
                        style: const TextStyle(color: Color(0xFFB5C9BC), fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _wChip('الفجر', _times?.clean('Fajr') ?? '--:--'),
                    _wChip('الظهر', _times?.clean('Dhuhr') ?? '--:--'),
                    _wChip('العصر', _times?.clean('Asr') ?? '--:--'),
                    _wChip('المغرب', _times?.clean('Maghrib') ?? '--:--'),
                    _wChip('العشاء', _times?.clean('Isha') ?? '--:--'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: _refreshWidgets,
            icon: const Icon(Icons.widgets),
            label: const Text('تحديث الودجت على الشاشة الرئيسية الآن'),
          ),
          const SizedBox(height: 10),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'طريقة إضافة الودجت لهاتفك:\n1. اضغط مطولاً على أي مساحة فارغة في الشاشة الرئيسية.\n2. اختر «الأدوات / Widgets».\n3. ابحث عن «ميقات» واختر ويدجت «الصلاة القادمة» أو «الصلوات الخمس».',
                style: TextStyle(fontSize: 13, height: 1.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wChip(String name, String time) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: AppTheme.gold.withOpacity(0.28)),
          ),
          child: Column(
            children: [
              Text(name, style: const TextStyle(color: AppTheme.gold, fontSize: 11)),
              const SizedBox(height: 2),
              Text(time,
                  style: const TextStyle(
                      color: Color(0xFFF8F3E7), fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
}
