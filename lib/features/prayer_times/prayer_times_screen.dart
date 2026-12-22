import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/prayer_times_model.dart';
import '../../core/services/adhan_service.dart';
import '../../core/services/prayer_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  final _cityCtrl = TextEditingController(text: StorageService.city);
  final _countryCtrl = TextEditingController(text: StorageService.country);
  int _method = StorageService.method;
  int _school = StorageService.school;
  bool _loading = false;
  String _status = 'يتم جلب المواقيت من AlAdhan API';
  PrayerTimesModel? _model;

  @override
  void initState() {
    super.initState();
    _model = StorageService.getPrayerCache();
    _loadTimes();
  }

  @override
  void dispose() {
    _cityCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTimes({bool forceCoords = false}) async {
    setState(() {
      _loading = true;
      _status = 'جارٍ جلب مواقيت الصلاة…';
    });
    try {
      final result = await PrayerService.fetchTimes(
        city: _cityCtrl.text.trim(),
        country: _countryCtrl.text.trim(),
        method: _method,
        school: _school,
        useCoords: forceCoords ? true : StorageService.useCoords,
      );
      setState(() {
        _model = result;
        _status = result.isCached
            ? 'تعذر الاتصال — يتم عرض آخر مواقيت محفوظة محلياً.'
            : 'تم التحديث بنجاح · المنطقة الزمنية: ${result.timezone}';
      });
    } catch (_) {
      setState(() => _status =
          'تعذر جلب المواقيت. تحقق من الإنترنت واسم المدينة والدولة.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _locateAndLoad() async {
    setState(() {
      _loading = true;
      _status = 'بانتظار إذن الموقع (GPS)…';
    });
    try {
      final pos = await PrayerService.getCurrentPosition();
      await StorageService.setCoords(pos.latitude, pos.longitude);
      await StorageService.setMethod(_method);
      await StorageService.setSchool(_school);
      await _loadTimes(forceCoords: true);
    } catch (e) {
      setState(() {
        _loading = false;
        _status = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _scheduleAllToday() async {
    if (_model == null) return;
    final now = DateTime.now();
    int scheduled = 0;
    for (int i = 0; i < AppConstants.fardKeys.length; i++) {
      final k = AppConstants.fardKeys[i];
      final parts = _model!.clean(k).split(':');
      if (parts.length != 2) continue;
      final dt = DateTime(
        now.year,
        now.month,
        now.day,
        int.tryParse(parts[0]) ?? 0,
        int.tryParse(parts[1]) ?? 0,
      );
      if (dt.isAfter(now)) {
        final ok = await AdhanService.scheduleExactAdhan(
          requestCode: 2000 + i,
          triggerAt: dt,
          prayerName: AppConstants.prayerLabels[k] ?? k,
          prayerTime: _model!.clean(k),
          audioUrl: StorageService.selectedAdhanUrl,
        );
        if (ok) scheduled++;
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(scheduled > 0
              ? 'تمت جدولة $scheduled صلوات متبقية اليوم عبر AlarmManager.'
              : 'تأكد من تفعيل إذن المنبهات الدقيقة أو انتظر صلوات الغد.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = PrayerService.computeNextPrayer(_model);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('إعدادات الموقع وطريقة الحساب',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.gold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _cityCtrl,
                        decoration: const InputDecoration(
                          labelText: 'المدينة',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _countryCtrl,
                        decoration: const InputDecoration(
                          labelText: 'الدولة',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _method,
                  decoration: const InputDecoration(
                    labelText: 'طريقة الحساب',
                    border: OutlineInputBorder(),
                  ),
                  items: AppConstants.calculationMethods.entries
                      .map((e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _method = v ?? 4),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _school,
                  decoration: const InputDecoration(
                    labelText: 'المذهب (للعصر)',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('الجمهور')),
                    DropdownMenuItem(value: 1, child: Text('الحنفي')),
                  ],
                  onChanged: (v) => setState(() => _school = v ?? 0),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _loading
                            ? null
                            : () async {
                                await StorageService.setCity(_cityCtrl.text.trim());
                                await StorageService.setCountry(
                                    _countryCtrl.text.trim());
                                await StorageService.setMethod(_method);
                                await StorageService.setSchool(_school);
                                await StorageService.setUseCoords(false);
                                await _loadTimes();
                              },
                        child: const Text('تحديث المواقيت'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _loading ? null : _locateAndLoad,
                        icon: const Icon(Icons.my_location),
                        label: const Text('موقعي GPS'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(_status, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('مواقيت اليوم',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.gold)),
                    TextButton.icon(
                      onPressed: _scheduleAllToday,
                      icon: const Icon(Icons.alarm_add, size: 18),
                      label: const Text('جدولة الأذان'),
                    ),
                  ],
                ),
                if (_model == null)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ...['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']
                      .map((k) {
                    final isNext = next?.key == k;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      tileColor:
                          isNext ? AppTheme.gold.withOpacity(0.16) : null,
                      title: Text(
                        '${AppConstants.prayerLabels[k] ?? k}${isNext ? '  (القادمة)' : ''}',
                        style: TextStyle(
                          fontWeight:
                              isNext ? FontWeight.bold : FontWeight.normal,
                          color: isNext ? AppTheme.gold : null,
                        ),
                      ),
                      trailing: Text(
                        _model!.clean(k),
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
