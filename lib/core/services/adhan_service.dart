import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';

class AdhanTrack {
  final String name;
  final String url;
  final String source;

  const AdhanTrack({
    required this.name,
    required this.url,
    required this.source,
  });
}

class AdhanService {
  static const MethodChannel _channel =
      MethodChannel(AppConstants.nativeChannel);

  static Future<List<AdhanTrack>> fetchCatalog() async {
    const fallback = AdhanTrack(
      name: 'الأذان الافتراضي (AlAdhan CDN)',
      url: AppConstants.adhanFallbackUrl,
      source: 'AlAdhan Audio CDN',
    );
    try {
      final res = await http
          .get(
            Uri.parse(AppConstants.adhanGithubCatalog),
            headers: {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [fallback];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final tree = (data['tree'] as List<dynamic>?) ?? [];
      final tracks = <AdhanTrack>[];
      for (final item in tree) {
        final m = item as Map<String, dynamic>;
        final path = (m['path'] ?? '').toString();
        if (m['type'] == 'blob' && path.toLowerCase().endsWith('.mp3')) {
          final encoded = path.split('/').map(Uri.encodeComponent).join('/');
          final name = Uri.decodeComponent(path.split('/').last)
              .replaceAll(RegExp(r'\.mp3$', caseSensitive: false), '')
              .replaceAll(RegExp(r'[_-]+'), ' ')
              .trim();
          tracks.add(AdhanTrack(
            name: name.isEmpty ? 'تسجيل أذان' : name,
            url: 'https://raw.githubusercontent.com/Kiwifu/adhan-mp3/main/$encoded',
            source: 'GitHub Adhan Library',
          ));
        }
      }
      return tracks.isEmpty ? [fallback] : [...tracks, fallback];
    } catch (_) {
      return [fallback];
    }
  }

  static Future<void> startNativeAdhanService({
    required String prayerName,
    required String prayerTime,
    required String audioUrl,
  }) async {
    await _channel.invokeMethod('startAdhanService', {
      'prayerName': prayerName,
      'prayerTime': prayerTime,
      'audioUrl': audioUrl,
    });
  }

  static Future<void> stopNativeAdhanService() async {
    await _channel.invokeMethod('stopAdhanService');
  }

  static Future<bool> showNativeOverlay({
    required String prayerName,
    required String prayerTime,
  }) async {
    return await _channel.invokeMethod<bool>('showOverlay', {
          'prayerName': prayerName,
          'prayerTime': prayerTime,
        }) ??
        false;
  }

  static Future<void> hideNativeOverlay() async {
    await _channel.invokeMethod('hideOverlay');
  }

  static Future<bool> scheduleExactAdhan({
    required int requestCode,
    required DateTime triggerAt,
    required String prayerName,
    required String prayerTime,
    required String audioUrl,
  }) async {
    return await _channel.invokeMethod<bool>('scheduleExactAdhan', {
          'requestCode': requestCode,
          'triggerAtMillis': triggerAt.millisecondsSinceEpoch,
          'prayerName': prayerName,
          'prayerTime': prayerTime,
          'audioUrl': audioUrl,
        }) ??
        false;
  }

  static Future<void> updateWidgets({
    required String nextName,
    required String nextTime,
    required String hijriDate,
    required String location,
    required String fajr,
    required String dhuhr,
    required String asr,
    required String maghrib,
    required String isha,
  }) async {
    try {
      await _channel.invokeMethod('updateWidgets', {
        'nextName': nextName,
        'nextTime': nextTime,
        'hijriDate': hijriDate,
        'location': location,
        'fajr': fajr,
        'dhuhr': dhuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
      });
    } catch (_) {}
  }

  static Future<void> setPrayerLockConfig({
    required bool enabled,
    required bool requireOath,
  }) async {
    try {
      await _channel.invokeMethod('setPrayerLockConfig', {
        'enabled': enabled,
        'requireOath': requireOath,
      });
    } catch (_) {}
  }

  static Future<void> launchPrayerLockTest({
    required String prayerName,
    required String prayerTime,
    required bool requireOath,
  }) async {
    try {
      await _channel.invokeMethod('launchPrayerLockTest', {
        'prayerName': prayerName,
        'prayerTime': prayerTime,
        'requireOath': requireOath,
      });
    } catch (_) {}
  }
}
