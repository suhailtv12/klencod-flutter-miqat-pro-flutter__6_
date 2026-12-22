import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/services/adhan_service.dart';
import '../../core/services/permission_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

class AdhanScreen extends StatefulWidget {
  const AdhanScreen({super.key});

  @override
  State<AdhanScreen> createState() => _AdhanScreenState();
}

class _AdhanScreenState extends State<AdhanScreen> {
  final AudioPlayer _player = AudioPlayer();
  List<AdhanTrack> _tracks = [];
  AdhanTrack? _selected;
  bool _loading = true;
  bool _playing = false;
  double _volume = 0.85;

  @override
  void initState() {
    super.initState();
    _loadCatalog();
    _player.onPlayerStateChanged.listen((s) {
      if (mounted) setState(() => _playing = s == PlayerState.playing);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    final list = await AdhanService.fetchCatalog();
    final savedUrl = StorageService.selectedAdhanUrl;
    final found = list.firstWhere(
      (t) => t.url == savedUrl,
      orElse: () => list.first,
    );
    if (mounted) {
      setState(() {
        _tracks = list;
        _selected = found;
        _loading = false;
      });
    }
  }

  Future<void> _pickLocalFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    final path = result?.files.single.path;
    if (path == null) return;
    final track = AdhanTrack(
      name: result!.files.single.name,
      url: path,
      source: 'ملف من جهازك',
    );
    setState(() {
      _selected = track;
      _tracks = [track, ..._tracks];
    });
    await StorageService.setSelectedAdhanUrl(path);
    await StorageService.setSelectedAdhanName(track.name);
  }

  Future<void> _playPreview() async {
    if (_selected == null) return;
    await _player.setVolume(_volume);
    if (_selected!.url.startsWith('http')) {
      await _player.play(UrlSource(_selected!.url));
    } else {
      await _player.play(DeviceFileSource(_selected!.url));
    }
  }

  Future<void> _testBackgroundAdhan() async {
    if (_selected == null) return;
    await AdhanService.startNativeAdhanService(
      prayerName: 'الظهر (اختبار)',
      prayerTime: '12:00',
      audioUrl: _selected!.url,
    );
  }

  Future<void> _testOverlayCard() async {
    final canOverlay = await PermissionService.checkOverlayPermission();
    if (!canOverlay) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى أولاً تفعيل إذن الظهور فوق التطبيقات من تبويب «الأذونات».'),
        ),
      );
      await PermissionService.requestOverlayPermission();
      return;
    }
    await AdhanService.showNativeOverlay(
      prayerName: 'المغرب (تجربة)',
      prayerTime: '18:05',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('مشغّل ومكتبة الأذان',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.gold)),
                const SizedBox(height: 12),
                if (_loading)
                  const Center(child: CircularProgressIndicator())
                else
                  DropdownButtonFormField<AdhanTrack>(
                    value: _selected,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'اختر صوت المؤذن',
                      border: OutlineInputBorder(),
                    ),
                    items: _tracks
                        .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.name, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (t) async {
                      if (t == null) return;
                      setState(() => _selected = t);
                      await StorageService.setSelectedAdhanUrl(t.url);
                      await StorageService.setSelectedAdhanName(t.name);
                    },
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('الصوت'),
                    Expanded(
                      child: Slider(
                        value: _volume,
                        onChanged: (v) {
                          setState(() => _volume = v);
                          _player.setVolume(v);
                        },
                      ),
                    ),
                    Text('${(_volume * 100).round()}%'),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _playPreview,
                        icon: Icon(_playing ? Icons.replay : Icons.play_arrow),
                        label: const Text('تشغيل / اختبار'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _player.stop();
                          AdhanService.stopNativeAdhanService();
                        },
                        icon: const Icon(Icons.stop),
                        label: const Text('إيقاف الكل'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _pickLocalFile,
                  icon: const Icon(Icons.audio_file),
                  label: const Text('إضافة ملف أذان من الهاتف'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('اختبار الخدمات الخلفية والظهور فوق التطبيقات',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.gold)),
                const SizedBox(height: 8),
                const Text(
                  'يستخدم التطبيق خدمة Foreground Service الأصلية لتشغيل الأذان في الخلفية، ونافذة Overlay فوق التطبيقات الأخرى عند منح الإذن.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: _testBackgroundAdhan,
                  icon: const Icon(Icons.notifications_active),
                  label: const Text('اختبار الأذان عبر Foreground Service'),
                ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: _testOverlayCard,
                  icon: const Icon(Icons.layers),
                  label: const Text('تجربة البطاقة العائمة فوق التطبيقات'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
