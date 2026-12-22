import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/services/storage_service.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const MiqatProApp());
}

class MiqatProApp extends StatefulWidget {
  const MiqatProApp({super.key});

  @override
  State<MiqatProApp> createState() => _MiqatProAppState();
}

class _MiqatProAppState extends State<MiqatProApp> {
  bool _isDark = StorageService.isDarkMode;
  Map<String, String> _remoteConfig = StorageService.getCachedConfig();

  @override
  void initState() {
    super.initState();
    _syncRemote();
  }

  Future<void> _syncRemote() async {
    SupabaseService.logEvent('app_open');
    final cfg = await SupabaseService.fetchAppConfig();
    if (!mounted || cfg.isEmpty) return;
    setState(() {
      _remoteConfig = cfg;
      final mode = (cfg['default_theme_mode'] ?? 'auto').toLowerCase();
      if (mode == 'dark') _isDark = true;
      if (mode == 'light') _isDark = false;
    });
  }

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
    StorageService.setDarkMode(_isDark);
  }

  @override
  Widget build(BuildContext context) {
    final appTitle = (_remoteConfig['app_title']?.trim().isNotEmpty ?? false)
        ? _remoteConfig['app_title']!.trim()
        : 'ميقات | MIQAT PRO';

    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme(cfg: _remoteConfig),
      darkTheme: AppTheme.darkTheme(cfg: _remoteConfig),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: MainShell(
        isDark: _isDark,
        onToggleTheme: _toggleTheme,
        remoteConfig: _remoteConfig,
        onRefreshRemote: _syncRemote,
      ),
    );
  }
}