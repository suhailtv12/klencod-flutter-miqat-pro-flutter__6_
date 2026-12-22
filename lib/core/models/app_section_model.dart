import 'dart:convert';

class AppSectionModel {
  final String id;
  final String slug;
  final String title;
  final String subtitle;
  final String iconName;
  final int sortOrder;
  final List<Map<String, dynamic>> blocks;

  const AppSectionModel({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.iconName,
    required this.sortOrder,
    required this.blocks,
  });

  factory AppSectionModel.fromJson(Map<String, dynamic> json) {
    final rawBlocks = json['blocks'];
    List<Map<String, dynamic>> parsed = [];
    if (rawBlocks is List) {
      parsed = rawBlocks
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } else if (rawBlocks is String && rawBlocks.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBlocks);
        if (decoded is List) {
          parsed = decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      } catch (_) {}
    }

    return AppSectionModel(
      id: (json['id'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      iconName: (json['icon_name'] ?? 'star').toString(),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      blocks: parsed,
    );
  }
}
