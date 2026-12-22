import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/models/app_section_model.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';

class DynamicSectionScreen extends StatefulWidget {
  final AppSectionModel section;

  const DynamicSectionScreen({super.key, required this.section});

  @override
  State<DynamicSectionScreen> createState() => _DynamicSectionScreenState();
}

class _DynamicSectionScreenState extends State<DynamicSectionScreen> {
  @override
  void initState() {
    super.initState();
    SupabaseService.logEvent(
      'section_open',
      targetId: widget.section.slug.isNotEmpty
          ? widget.section.slug
          : widget.section.id,
    );
  }

  Widget _buildBlock(BuildContext context, Map<String, dynamic> b) {
    final type = (b['type'] ?? 'text').toString();
    final title = (b['title'] ?? '').toString();
    final text = (b['text'] ?? '').toString();
    final url = (b['url'] ?? '').toString();
    final ref = (b['ref'] ?? '').toString();
    final accent = AppTheme.parseHex(
      b['color']?.toString(),
      Theme.of(context).colorScheme.primary,
    );

    switch (type) {
      case 'hero':
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [accent.withOpacity(0.28), Theme.of(context).colorScheme.surface],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            border: Border.all(color: accent.withOpacity(0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title.isNotEmpty)
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              if (text.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(text, style: const TextStyle(fontSize: 15, height: 1.7)),
              ],
            ],
          ),
        );

      case 'verse':
      case 'quote':
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    height: 1.9,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                if (ref.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    ref,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.share_outlined),
                    onPressed: () => Share.share(ref.isEmpty ? text : '$text\n— $ref'),
                  ),
                ),
              ],
            ),
          ),
        );

      case 'card':
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title.isNotEmpty)
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                if (text.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(text, style: const TextStyle(fontSize: 15, height: 1.8)),
                ],
              ],
            ),
          ),
        );

      case 'image':
        if (url.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 80,
                    child: Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
                if (title.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(title, textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
        );

      case 'list':
        final items = (b['items'] is List)
            ? (b['items'] as List).map((e) => e.toString()).toList()
            : <String>[];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title.isNotEmpty) ...[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('•  ', style: TextStyle(color: accent, fontSize: 18)),
                        Expanded(
                          child: Text(item, style: const TextStyle(height: 1.6)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

      case 'copy_button':
        final copyValue = (b['value'] ?? text).toString();
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.copy),
            label: Text(title.isEmpty ? 'نسخ النص' : title),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: accent,
              foregroundColor: const Color(0xFF14231A),
            ),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: copyValue));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم النسخ إلى الحافظة')),
              );
            },
          ),
        );

      case 'divider':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Divider(),
        );

      default:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              if (text.isNotEmpty)
                Text(text, style: const TextStyle(fontSize: 15, height: 1.8)),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocks = widget.section.blocks;
    return Scaffold(
      appBar: AppBar(title: Text(widget.section.title)),
      body: blocks.isEmpty
          ? const Center(
              child: Text('هذا القسم جاهز — أضف عناصره من لوحة التحكم.'),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: blocks.map((b) => _buildBlock(context, b)).toList(),
            ),
    );
  }
}
