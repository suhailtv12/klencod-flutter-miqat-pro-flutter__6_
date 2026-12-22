class HadithModel {
  final String id;
  final String category;
  final String text;
  final String narrator;
  final String source;
  final String number;
  final String grade;

  const HadithModel({
    required this.id,
    required this.category,
    required this.text,
    required this.narrator,
    required this.source,
    required this.number,
    required this.grade,
  });

  factory HadithModel.fromJson(Map<String, dynamic> json) => HadithModel(
        id: json['id'].toString(),
        category: json['category'].toString(),
        text: json['text'].toString(),
        narrator: (json['narrator'] ?? '').toString(),
        source: (json['source'] ?? '').toString(),
        number: (json['number'] ?? '').toString(),
        grade: (json['grade'] ?? '').toString(),
      );
}
