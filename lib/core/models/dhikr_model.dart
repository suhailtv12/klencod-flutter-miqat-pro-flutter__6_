class DhikrModel {
  final String id;
  final String category;
  final String title;
  final String text;
  final int repeat;
  final String source;
  final String grade;

  const DhikrModel({
    required this.id,
    required this.category,
    required this.title,
    required this.text,
    required this.repeat,
    required this.source,
    required this.grade,
  });

  factory DhikrModel.fromJson(Map<String, dynamic> json) => DhikrModel(
        id: json['id'].toString(),
        category: json['category'].toString(),
        title: (json['title'] ?? '').toString(),
        text: json['text'].toString(),
        repeat: (json['repeat'] as num?)?.toInt() ?? 1,
        source: (json['source'] ?? '').toString(),
        grade: (json['grade'] ?? 'موثوق').toString(),
      );
}
