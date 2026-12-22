import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/models/hadith_model.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';

class HadithScreen extends StatefulWidget {
  const HadithScreen({super.key});

  @override
  State<HadithScreen> createState() => _HadithScreenState();
}

class _HadithScreenState extends State<HadithScreen> {
  List<HadithModel> _all = [];
  String _query = '';
  Set<String> _favs = {};

  @override
  void initState() {
    super.initState();
    _favs = StorageService.favHadith.toSet();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/data/hadith.json');
    final local = (jsonDecode(raw) as List<dynamic>)
        .map((e) => HadithModel.fromJson(e as Map<String, dynamic>))
        .toList();
    if (mounted) setState(() => _all = local);

    final remote = await SupabaseService.fetchHadith();
    if (mounted && remote.isNotEmpty) {
      final seen = local.map((e) => e.id).toSet();
      final merged = [...remote.where((e) => !seen.contains(e.id)), ...local];
      setState(() => _all = merged);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _all.where((h) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return h.text.toLowerCase().contains(q) ||
          h.narrator.toLowerCase().contains(q) ||
          h.source.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('الأحاديث النبوية')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ابحث في الحديث أو الراوي أو المصدر…',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final h = filtered[i];
                final isFav = _favs.contains(h.id);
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
                            Chip(label: Text(h.grade)),
                            IconButton(
                              icon: Icon(
                                  isFav ? Icons.star : Icons.star_border),
                              color: isFav ? AppTheme.gold : null,
                              onPressed: () async {
                                setState(() {
                                  if (isFav) {
                                    _favs.remove(h.id);
                                  } else {
                                    _favs.add(h.id);
                                  }
                                });
                                await StorageService.setFavHadith(
                                    _favs.toList());
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('«${h.text}»',
                            style: const TextStyle(fontSize: 18, height: 1.8)),
                        const SizedBox(height: 8),
                        Text('الراوي: ${h.narrator}',
                            style: const TextStyle(fontSize: 13)),
                        Text('المصدر: ${h.source}',
                            style: const TextStyle(
                                fontSize: 12, color: AppTheme.gold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(
                                  text:
                                      '«${h.text}»\nالراوي: ${h.narrator}\nالمصدر: ${h.source}',
                                ));
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('تم نسخ الحديث')));
                              },
                              icon: const Icon(Icons.copy, size: 18),
                              label: const Text('نسخ'),
                            ),
                            TextButton.icon(
                              onPressed: () => Share.share(
                                  '«${h.text}»\nالراوي: ${h.narrator}\nالمصدر: ${h.source}'),
                              icon: const Icon(Icons.share, size: 18),
                              label: const Text('مشاركة'),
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
      ),
    );
  }
}
