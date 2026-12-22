import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/prayer_times_model.dart';
import '../../core/services/prayer_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';
import '../hadith/hadith_screen.dart';
import '../qibla/qibla_screen.dart';
import '../calendar/calendar_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();
  PrayerTimesModel? _times;
  int _verseIdx = 0;

  @override
  void initState() {
    super.initState();
    _times = StorageService.getPrayerCache();
    _verseIdx = DateTime.now().day % AppConstants.verses.length;
    _refreshTimes();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refreshTimes() async {
    try {
      final t = await PrayerService.fetchTimes();
      if (mounted) setState(() => _times = t);
    } catch (_) {}
  }

  String _fmtDuration(Duration d) {
    final s = d.inSeconds.clamp(0, 86400 * 2);
    final h = (s ~/ 3600).toString().padLeft(2, '0');
    final m = ((s % 3600) ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$h:$m:$r';
  }

  @override
  Widget build(BuildContext context) {
    final hDate = HijriCalendar.fromDate(
      _now.add(Duration(days: StorageService.hijriOffset)),
    );
    final next = PrayerService.computeNextPrayer(_times);
    final hour12 = _now.hour % 12 == 0 ? 12 : _now.hour % 12;
    final clockText =
        '${hour12.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}:${_now.second.toString().padLeft(2, '0')}';
    final ampm = _now.hour < 12 ? 'ص' : 'م';
    final verse = AppConstants.verses[_verseIdx];

    return RefreshIndicator(
      onRefresh: _refreshTimes,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // بطاقة المحراب
          Container(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [Color(0xFF1E5740), Color(0xFF0A271C), Color(0xFF061912)],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(110),
                bottom: Radius.circular(26),
              ),
              border: Border.all(color: AppTheme.gold.withOpacity(0.55)),
            ),
            child: Column(
              children: [
                const Text('☾', style: TextStyle(fontSize: 30, color: AppTheme.goldBright)),
                const SizedBox(height: 4),
                const Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  style: TextStyle(
                      fontSize: 20,
                      color: AppTheme.goldBright,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        clockText,
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFFFBF6EB),
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(ampm,
                          style: const TextStyle(
                              fontSize: 18, color: AppTheme.gold)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${hDate.hDay} ${hDate.longMonthName} ${hDate.hYear} هـ  ·  ${_now.day}/${_now.month}/${_now.year} م',
                  style: const TextStyle(color: Color(0xFFBDD0C3), fontSize: 14),
                ),
                if (_times != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${_times!.locationLabel} · ${_times!.timezone}${_times!.isCached ? ' (محفوظ)' : ''}',
                    style: const TextStyle(color: AppTheme.gold, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('الصلاة القادمة',
                              style: TextStyle(color: Color(0xFFBDD0C3), fontSize: 12)),
                          Text(
                            next != null ? '${next.name} (${next.time})' : '—',
                            style: const TextStyle(
                              color: AppTheme.goldBright,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          next != null ? _fmtDuration(next.remaining) : '--:--:--',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // الصلوات الخمس
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الصلوات الخمس اليوم',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.gold)),
                  const SizedBox(height: 10),
                  Row(
                    children: AppConstants.fardKeys.map((k) {
                      final isNext = next?.key == k;
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isNext
                                ? AppTheme.gold.withOpacity(0.20)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isNext
                                  ? AppTheme.gold
                                  : AppTheme.gold.withOpacity(0.18),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(AppConstants.prayerLabels[k] ?? k,
                                  style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(
                                _times?.clean(k) ?? '--:--',
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // الآية
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    verse['text'] ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.8,
                      color: AppTheme.goldBright,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(verse['ref'] ?? '',
                      style: const TextStyle(fontSize: 12, color: AppTheme.mutedDark)),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => setState(
                      () => _verseIdx = (_verseIdx + 1) % AppConstants.verses.length,
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('آية أخرى'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // اختصارات سريعة
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: [
              _quickCard(Icons.explore, 'اتجاه القبلة', () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const QiblaScreen()));
              }),
              _quickCard(Icons.menu_book, 'الأحاديث النبوية', () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const HadithScreen()));
              }),
              _quickCard(Icons.calendar_month, 'التقويم الهجري', () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen()));
              }),
              _quickCard(Icons.shield, 'الأذونات وفوق التطبيقات', () {
                widget.onNavigateTab(4);
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickCard(IconData icon, String title, VoidCallback onTap) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
