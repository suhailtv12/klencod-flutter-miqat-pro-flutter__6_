class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String category;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json['id'].toString(),
        title: (json['title'] ?? '').toString(),
        body: (json['body'] ?? '').toString(),
        category: (json['category'] ?? 'general').toString(),
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString())
            : null,
      );
}
