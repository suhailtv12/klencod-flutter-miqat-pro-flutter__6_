import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/dhikr_model.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  static const Map<String, String> _cats = {
    'morning': 'الصباح',
    'evening': 'المساء',
    'sleep': 'النوم',
    'wakeup': 'الاستيقاظ',
    'prayer': 'بعد الصلاة',
    'duas': 'الأدعية',
    'fav': 'المفضلة',
  };

  List<DhikrModel> _all = [];
  String _cat = 'morning';
  String _query = '';
  final Map<String, int> _counts = {};
  Set<String> _favs = {};

  @override
  void initState() {
    super.initState();
    _favs = StorageService.favAdhkar.toSet();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/adhkar.json');
    final local = (jsonDecode(raw) as List<dynamic>)
        .map((e) => DhikrModel.fromJson(e as Map<String, dynamic>))
        .toList();
    if (mounted) setState(() => _all = local);

    final remote = await SupabaseService.fetchAdhkar();
    if (mounted && remote.isNotEmpty) {
      final seen = local.map((e) => e.id).toSet();
      final merged = [...remote.where((e) => !seen.contains(e.id)), ...local];
      setState(() => _all = merged);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _all.where((d) {
      if (_cat == 'fav' && !_favs.contains(d.id)) return false;
      if (_cat != 'fav' && d.category != _cat) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return d.title.toLowerCase().contains(q) ||
            d.text.toLowerCase().contains(q) ||
            d.source.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'ابحث في الأذكار والأدعية…',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: _cats.entries
                .map((e) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(e.value),
                        selected: _cat == e.key,
                        onSelected: (_) => setState(() => _cat = e.key),
                      ),
                    ))
                .toList(),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('لا توجد أذكار مطابقة.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final d = filtered[i];
                    final cur = _counts[d.id] ?? 0;
                    final done = cur >= d.repeat;
                    final isFav = _favs.contains(d.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(d.title,
                                    style: const TextStyle(
                                        color: AppTheme.gold,
                                        fontWeight: FontWeight.bold)),
                                Chip(label: Text(d.grade)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(d.text,
                                style: const TextStyle(
                                    fontSize: 18, height: 1.8)),
                            const SizedBox(height: 8),
                            Text('المصدر: ${d.source}',
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    FilledButton.tonal(
                                      style: done
                                          ? FilledButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFF1F6A4C),
                                              foregroundColor: Colors.white)
                                          : null,
                                      onPressed: () => setState(() {
                                        if (cur < d.repeat) {
                                          _counts[d.id] = cur + 1;
                                        }
                                      }),
                                      child: Text(done
                                          ? '✓ اكتمل ($cur/${d.repeat})'
                                          : 'تسبيح $cur / ${d.repeat}'),
                                    ),
                                    IconButton(
                                      tooltip: 'إعادة العداد',
                                      icon: const Icon(Icons.refresh),
                                      onPressed: () =>
                                          setState(() => _counts[d.id] = 0),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(isFav
                                          ? Icons.star
                                          : Icons.star_border),
                                      color: isFav ? AppTheme.gold : null,
                                      onPressed: () async {
                                        setState(() {
                                          if (isFav) {
                                            _favs.remove(d.id);
                                          } else {
                                            _favs.add(d.id);
                                          }
                                        });
                                        await StorageService.setFavAdhkar(
                                            _favs.toList());
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.copy),
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(
                                            text: '${d.text}\n(${d.source})'));
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(
                                                content: Text('تم النسخ')));
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
