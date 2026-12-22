import 'package:flutter/material.dart';
import '../../core/services/adhan_service.dart';
import '../../core/services/permission_service.dart';
import '../../core/theme/app_theme.dart';

class PermissionsScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const PermissionsScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  PermissionStatusSummary? _summary;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // إعادة فحص الأذونات تلقائياً عند العودة من شاشة إعدادات النظام
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    final s = await PermissionService.checkAll();
    if (mounted) setState(() => _summary = s);
  }

  @override
  Widget build(BuildContext context) {
    final s = _summary;
    final granted = s?.grantedCount ?? 0;

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_user, color: AppTheme.gold, size: 28),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'مركز الأذونات المتقدم (Android)',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.gold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'مكتمل: $granted من 5 أذونات أساسية لضمان عمل الأذان والقبلة والبطاقة العائمة فوق التطبيقات بدقة.',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: granted / 5.0,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _permCard(
            icon: Icons.layers,
            title: 'الظهور فوق التطبيقات الأخرى',
            subtitle:
                'SYSTEM_ALERT_WINDOW — لإظهار بطاقة الأذان الأنيقة فوق التطبيقات الأخرى عند دخول وقت الصلاة.',
            granted: s?.overlay ?? false,
            onRequest: () async {
              await PermissionService.requestOverlayPermission();
            },
          ),
          _permCard(
            icon: Icons.notifications_active,
            title: 'الإشعارات (Android 13+)',
            subtitle:
                'POST_NOTIFICATIONS — لإرسال إشعارات الأذان وزر الإيقاف السريع.',
            granted: s?.notification ?? false,
            onRequest: () async {
              await PermissionService.requestNotification();
              _refresh();
            },
          ),
          _permCard(
            icon: Icons.alarm,
            title: 'المنبهات والتنبيهات الدقيقة',
            subtitle:
                'SCHEDULE_EXACT_ALARM — لضبط وقت الأذان بالثانية الدقيقة.',
            granted: s?.exactAlarm ?? false,
            onRequest: () async {
              await PermissionService.requestExactAlarmPermission();
            },
          ),
          _permCard(
            icon: Icons.battery_saver,
            title: 'استثناء تحسينات البطارية',
            subtitle:
                'REQUEST_IGNORE_BATTERY_OPTIMIZATIONS — لمنع النظام من إيقاف خدمة الأذان في الخلفية.',
            granted: s?.batteryOptimizationIgnored ?? false,
            onRequest: () async {
              await PermissionService.requestBatteryOptimization();
            },
          ),
          _permCard(
            icon: Icons.location_on,
            title: 'الموقع الجغرافي (GPS)',
            subtitle:
                'ACCESS_FINE_LOCATION — لحساب مواقيت الصلاة واتجاه القبلة بدقة.',
            granted: s?.location ?? false,
            onRequest: () async {
              await PermissionService.requestLocation();
              _refresh();
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('اختبار مباشر ومظهر التطبيق',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: AppTheme.gold)),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      final ok = await AdhanService.showNativeOverlay(
                        prayerName: 'العصر (تجربة)',
                        prayerTime: '15:30',
                      );
                      if (!ok && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'امنح إذن «الظهور فوق التطبيقات» أولاً.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('تجربة نافذة الأذان فوق التطبيقات'),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('الوضع الليلي (زمردي داكن)'),
                    value: widget.isDark,
                    onChanged: (_) => widget.onToggleTheme(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _permCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool granted,
    required VoidCallback onRequest,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          backgroundColor:
              granted ? const Color(0xFF1F6A4C) : AppTheme.gold.withOpacity(0.2),
          child: Icon(icon, color: granted ? Colors.white : AppTheme.gold),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: const TextStyle(fontSize: 12)),
        ),
        trailing: granted
            ? const Chip(
                label: Text('مفعّل'),
                backgroundColor: Color(0xFF1F6A4C),
                labelStyle: TextStyle(color: Colors.white, fontSize: 12),
              )
            : FilledButton(
                onPressed: onRequest,
                child: const Text('تفعيل'),
              ),
      ),
    );
  }
}
