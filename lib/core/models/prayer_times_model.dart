class PrayerTimesModel {
  final Map<String, String> timings;
  final String timezone;
  final String locationLabel;
  final String fetchedAt;
  final bool isCached;

  const PrayerTimesModel({
    required this.timings,
    required this.timezone,
    required this.locationLabel,
    required this.fetchedAt,
    this.isCached = false,
  });

  String clean(String key) {
    final raw = timings[key] ?? '--:--';
    return raw.length >= 5 ? raw.substring(0, 5) : raw;
  }

  Map<String, dynamic> toJson() => {
        'timings': timings,
        'timezone': timezone,
        'locationLabel': locationLabel,
        'fetchedAt': fetchedAt,
      };

  factory PrayerTimesModel.fromJson(
    Map<String, dynamic> json, {
    bool isCached = false,
  }) {
    final rawTimings = (json['timings'] as Map<String, dynamic>?) ?? {};
    return PrayerTimesModel(
      timings: rawTimings.map((k, v) => MapEntry(k, v.toString())),
      timezone: (json['timezone'] ?? 'توقيت الجهاز').toString(),
      locationLabel: (json['locationLabel'] ?? '').toString(),
      fetchedAt: (json['fetchedAt'] ?? DateTime.now().toIso8601String()).toString(),
      isCached: isCached,
    );
  }
}
