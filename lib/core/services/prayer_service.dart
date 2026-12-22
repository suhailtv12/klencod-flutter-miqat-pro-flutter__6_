import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/prayer_times_model.dart';
import 'storage_service.dart';

class NextPrayerInfo {
  final String key;
  final String name;
  final String time;
  final Duration remaining;

  const NextPrayerInfo({
    required this.key,
    required this.name,
    required this.time,
    required this.remaining,
  });
}

class PrayerService {
  static String _apiDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  static Future<PrayerTimesModel> fetchTimes({
    String? city,
    String? country,
    int? method,
    int? school,
    bool? useCoords,
    double? lat,
    double? lng,
  }) async {
    final m = method ?? StorageService.method;
    final sc = school ?? StorageService.school;
    final coordsMode = useCoords ?? StorageService.useCoords;
    final latitude = lat ?? StorageService.lat;
    final longitude = lng ?? StorageService.lng;
    final c = (city ?? StorageService.city).trim();
    final co = (country ?? StorageService.country).trim();

    Uri uri;
    String label;
    if (coordsMode && latitude != null && longitude != null) {
      uri = Uri.parse(
        '${AppConstants.aladhanBase}/timings/${_apiDate(DateTime.now())}?latitude=$latitude&longitude=$longitude&method=$m&school=$sc',
      );
      label = 'موقعك الحالي (${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)})';
    } else {
      uri = Uri.parse(
        '${AppConstants.aladhanBase}/timingsByCity/${_apiDate(DateTime.now())}?city=${Uri.encodeComponent(c)}&country=${Uri.encodeComponent(co)}&method=$m&school=$sc',
      );
      label = '$c، $co';
    }

    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      if (json['code'] != 200 || json['data'] == null) {
        throw Exception('API error');
      }
      final data = json['data'] as Map<String, dynamic>;
      final timings = (data['timings'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v.toString()));
      final tz = ((data['meta'] as Map<String, dynamic>?)?['timezone'] ??
              'توقيت الجهاز')
          .toString();

      final model = PrayerTimesModel(
        timings: timings,
        timezone: tz,
        locationLabel: label,
        fetchedAt: DateTime.now().toIso8601String(),
        isCached: false,
      );
      await StorageService.savePrayerCache(model);
      return model;
    } catch (_) {
      final cached = StorageService.getPrayerCache();
      if (cached != null) return cached;
      rethrow;
    }
  }

  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('خدمة تحديد الموقع (GPS) غير مفعلة على الجهاز.');
    }
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      throw Exception('تم رفض إذن الموقع الجغرافي.');
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    );
  }

  static NextPrayerInfo? computeNextPrayer(PrayerTimesModel? model) {
    if (model == null) return null;
    final now = DateTime.now();
    for (final k in AppConstants.fardKeys) {
      final t = model.clean(k);
      final parts = t.split(':');
      if (parts.length != 2) continue;
      final dt = DateTime(
        now.year,
        now.month,
        now.day,
        int.tryParse(parts[0]) ?? 0,
        int.tryParse(parts[1]) ?? 0,
      );
      if (dt.isAfter(now)) {
        return NextPrayerInfo(
          key: k,
          name: AppConstants.prayerLabels[k] ?? k,
          time: t,
          remaining: dt.difference(now),
        );
      }
    }
    final ft = model.clean('Fajr').split(':');
    final nextFajr = DateTime(
      now.year,
      now.month,
      now.day + 1,
      int.tryParse(ft[0]) ?? 4,
      int.tryParse(ft[1]) ?? 30,
    );
    return NextPrayerInfo(
      key: 'Fajr',
      name: 'الفجر',
      time: model.clean('Fajr'),
      remaining: nextFajr.difference(now),
    );
  }
}
