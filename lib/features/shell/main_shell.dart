import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/app_section_model.dart';
import '../../core/services/supabase_service.dart';
import '../home/home_screen.dart';
import '../prayer_times/prayer_times_screen.dart';
import '../adhan/adhan_screen.dart';
import '../adhkar/adhkar_screen.dart';
import '../hadith/hadith_screen.dart';
import '../qibla/qibla_screen.dart';
import '../calendar/calendar_screen.dart';
import '../settings/permissions_screen.dart';
import '../lock_widgets/lock_widgets_screen.dart';
import '../notifications/notifications_screen.dart';
import '../dynamic_section/dynamic_section_screen.dart';

class MainShell extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;
  final Map<String, String> remoteConfig;
  final Future<void> Function()? onRefreshRemote;

  const MainShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    this.remoteConfig = const {},
    this.onRefreshRemote,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  int _notifCount = 0;
  List<AppSectionModel> _dynamicSections = [];
  Timer? _syncTimer;

  @override
  void initState() {
    super.initState();
    _syncLive();
    _syncTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => _syncLive(),
    );
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncLive() async {
    final results = await Future.wait([
      SupabaseService.fetchNotifications(limit: 20),
      SupabaseService.fetchSections(),
    ]);
    if (!mounted) return;
    final notifs = results[0] as List;
    final sections = results[1] as List<AppSectionModel>;
    setState(() {
      _notifCount = notifs.length;
      _dynamicSections = sections;
    });
  }

  bool _cfgBool(String key, {bool fallback = true}) {
    final v = widget.remoteConfig[key]?.trim().toLowerCase();
    if (v == null || v.isEmpty) return fallback;
    return v == 'true' || v == '1' || v == 'yes';
  }

  IconData _mapIcon(String name) {
    switch (name) {
      case 'menu_book':
        return Icons.menu_book;
      case 'mosque':
        return Icons.mosque;
      case 'favorite':
        return Icons.favorite;
      case 'campaign':
        return Icons.campaign;
      case 'info':
        return Icons.info_outline;
      case 'article':
        return Icons.article_outlined;
      case 'lightbulb':
        return Icons.lightbulb_outline;
      case 'explore':
        return Icons.explore;
      case 'verified':
        return Icons.verified_outlined;
      default:
        return Icons.star_outline;
    }
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final maintenanceMode = _cfgBool('maintenance_mode', fallback: false);
    if (maintenanceMode) {
      final msg = widget.remoteConfig['maintenance_message'] ??
          'التطبيق تحت الصيانة المؤقتة، نعود قريباً بإذن الله.';
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.build_circle_outlined,
                    size: 64, color: Color(0xFFD9B66F)),
                const SizedBox(height: 16),
                Text(
                  msg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, height: 1.7),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة التحقق'),
                  onPressed: () {
                    widget.onRefreshRemote?.call();
                    _syncLive();
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    final appTitle =
        (widget.remoteConfig['app_title']?.trim().isNotEmpty ?? false)
            ? widget.remoteConfig['app_title']!.trim()
            : 'مِيقَات | MIQAT PRO';
    final bannerText = (widget.remoteConfig['banner_text'] ?? '').trim();

    final pages = [
      HomeScreen(onNavigateTab: (i) => setState(() => _selectedIndex = i)),
      const PrayerTimesScreen(),
      const AdhanScreen(),
      const AdhkarScreen(),
      PermissionsScreen(
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (_cfgBool('show_notifications'))
            IconButton(
              tooltip: 'الإشعارات الحية',
              icon: Badge(
                isLabelVisible: _notifCount > 0,
                label: Text('$_notifCount'),
                child: const Icon(Icons.notifications_outlined),
              ),
              onPressed: () {
                _openPage(const NotificationsScreen());
                _syncLive();
              },
            ),
          if (_cfgBool('show_lock_widgets'))
            IconButton(
              tooltip: 'الودجت وقفل الصلاة',
              icon: const Icon(Icons.widgets_outlined),
              onPressed: () => _openPage(const LockWidgetsScreen()),
            ),
          IconButton(
            tooltip: 'تبديل المظهر',
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1D513C), Color(0xFF071C15)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('☾ مِيقَات',
                      style: TextStyle(
                          fontSize: 28,
                          color: Color(0xFFF0D99F),
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(appTitle,
                      style: const TextStyle(color: Color(0xFFA4B6AA))),
                ],
              ),
            ),
            if (_cfgBool('show_notifications'))
              ListTile(
                leading: const Icon(Icons.notifications_active,
                    color: Color(0xFFD9B66F)),
                title: const Text('الإشعارات الحية'),
                subtitle: const Text('التنبيهات المباشرة من لوحة التحكم'),
                onTap: () {
                  Navigator.pop(context);
                  _openPage(const NotificationsScreen());
                },
              ),
            if (_cfgBool('show_lock_widgets'))
              ListTile(
                leading: const Icon(Icons.widgets, color: Color(0xFFD9B66F)),
                title: const Text('الودجت وقفل الصلاة'),
                subtitle: const Text('تجربة اليمين والإلغاء والودجت الفاخرة'),
                onTap: () {
                  Navigator.pop(context);
                  _openPage(const LockWidgetsScreen());
                },
              ),
            if (_cfgBool('show_hadith'))
              ListTile(
                leading: const Icon(Icons.menu_book),
                title: const Text('الأحاديث النبوية'),
                onTap: () {
                  Navigator.pop(context);
                  _openPage(const HadithScreen());
                },
              ),
            if (_cfgBool('show_qibla'))
              ListTile(
                leading: const Icon(Icons.explore),
                title: const Text('اتجاه القبلة'),
                onTap: () {
                  Navigator.pop(context);
                  _openPage(const QiblaScreen());
                },
              ),
            if (_cfgBool('show_calendar'))
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('التقويم الهجري والميلادي'),
                onTap: () {
                  Navigator.pop(context);
                  _openPage(const CalendarScreen());
                },
              ),
            if (_dynamicSections.isNotEmpty) ...[
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  'أقسام إضافية',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD9B66F),
                  ),
                ),
              ),
              ..._dynamicSections.map(
                (sec) => ListTile(
                  leading: Icon(_mapIcon(sec.iconName),
                      color: const Color(0xFFD9B66F)),
                  title: Text(sec.title),
                  subtitle: sec.subtitle.isNotEmpty ? Text(sec.subtitle) : null,
                  onTap: () {
                    Navigator.pop(context);
                    _openPage(DynamicSectionScreen(section: sec));
                  },
                ),
              ),
            ],
            const Divider(),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text('مركز الأذونات (فوق التطبيقات)'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedIndex = 4);
              },
            ),
            ListTile(
              leading: const Icon(Icons.sync),
              title: const Text('تحديث الإعدادات عن بعد'),
              onTap: () {
                Navigator.pop(context);
                widget.onRefreshRemote?.call();
                _syncLive();
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (bannerText.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Theme.of(context).colorScheme.primary.withOpacity(0.18),
              child: Text(
                bannerText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          Expanded(
            child: IndexedStack(index: _selectedIndex, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية'),
          NavigationDestination(
              icon: Icon(Icons.access_time),
              selectedIcon: Icon(Icons.access_time_filled),
              label: 'المواقيت'),
          NavigationDestination(
              icon: Icon(Icons.volume_up_outlined),
              selectedIcon: Icon(Icons.volume_up),
              label: 'الأذان'),
          NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories),
              label: 'الأذكار'),
          NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield),
              label: 'الأذونات'),
        ],
      ),
    );
  }
}
