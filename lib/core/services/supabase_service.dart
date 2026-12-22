import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../models/app_section_model.dart';
import '../models/dhikr_model.dart';
import '../models/hadith_model.dart';
import '../models/notification_model.dart';
import 'storage_service.dart';

class SupabaseService {
  static const Map<String, String> _headers = {
    'apikey': AppConstants.supabasePublishableKey,
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Uri _restUri(String table, [Map<String, String>? query]) {
    final uri = Uri.parse('${AppConstants.supabaseUrl}/rest/v1/$table');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  static Future<List<NotificationModel>> fetchNotifications(
      {int limit = 30}) async {
    try {
      final res = await http
          .get(
            _restUri('notifications', {
              'select': 'id,title,body,category,created_at',
              'is_active': 'eq.true',
              'order': 'created_at.desc',
              'limit': '$limit',
            }),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      return list
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<DhikrModel>> fetchAdhkar() async {
    try {
      final res = await http
          .get(
            _restUri('adhkar', {
              'select': 'id,category,title,text,repeat,source,grade',
              'is_active': 'eq.true',
              'order': 'created_at.desc',
            }),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      return list
          .map((e) => DhikrModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<HadithModel>> fetchHadith() async {
    try {
      final res = await http
          .get(
            _restUri('hadith', {
              'select': 'id,category,text,narrator,source,number,grade',
              'is_active': 'eq.true',
              'order': 'created_at.desc',
            }),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      return list
          .map((e) => HadithModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<AppSectionModel>> fetchSections() async {
    try {
      final res = await http
          .get(
            _restUri('app_sections', {
              'select': 'id,slug,title,subtitle,icon_name,sort_order,blocks',
              'is_active': 'eq.true',
              'order': 'sort_order.asc,created_at.asc',
            }),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      return list
          .map((e) => AppSectionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, String>> fetchAppConfig() async {
    try {
      final res = await http
          .get(
            _restUri('app_config', {'select': 'key,value'}),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return {};
      final list = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      final map = <String, String>{};
      for (final item in list) {
        final row = item as Map<String, dynamic>;
        map[row['key'].toString()] = (row['value'] ?? '').toString();
      }
      if (map.isNotEmpty) {
        await StorageService.saveCachedConfig(map);
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  /// تسجيل حدث إحصائي مجهول (app_open / notification_open / section_open)
  static Future<void> logEvent(String eventType, {String targetId = ''}) async {
    try {
      final deviceId = StorageService.getOrCreateDeviceId();
      await http
          .post(
            _restUri('app_events'),
            headers: _headers,
            body: jsonEncode({
              'event_type': eventType,
              'target_id': targetId,
              'device_id': deviceId,
            }),
          )
          .timeout(const Duration(seconds: 6));
    } catch (_) {
      // لا نؤثر على تجربة المستخدم عند انقطاع الإنترنت
    }
  }
}
