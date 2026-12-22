class AppConstants {
  static const String appName = 'ميقات | MIQAT PRO';
  static const String aladhanBase = 'https://api.aladhan.com/v1';
  static const String adhanGithubCatalog =
      'https://api.github.com/repos/Kiwifu/adhan-mp3/git/trees/main?recursive=1';
  static const String adhanFallbackUrl =
      'https://cdn.aladhan.com/audio/adhans/a1.mp3';

  // إعدادات Supabase العامة (Publishable Key آمن للاستخدام داخل التطبيق مع سياسات RLS)
  static const String supabaseUrl = 'https://hizumwhhrdnvcduvsoij.supabase.co';
  static const String supabasePublishableKey =
      'sb_publishable_-CGaaza0haaTooEGu9fi2w_OFm6qPgV';

  static const double kaabaLat = 21.422487;
  static const double kaabaLng = 39.826206;

  static const String nativeChannel = 'com.miqat.pro/native';

  static const Map<String, String> prayerLabels = {
    'Fajr': 'الفجر',
    'Sunrise': 'الشروق',
    'Dhuhr': 'الظهر',
    'Asr': 'العصر',
    'Maghrib': 'المغرب',
    'Isha': 'العشاء',
  };

  static const List<String> fardKeys = [
    'Fajr',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];

  static const Map<int, String> calculationMethods = {
    3: 'رابطة العالم الإسلامي (MWL)',
    4: 'أم القرى – مكة المكرمة',
    5: 'الهيئة المصرية العامة للمساحة',
    2: 'الجمعية الإسلامية لأمريكا الشمالية (ISNA)',
    13: 'ديانت – تركيا',
    1: 'جامعة العلوم الإسلامية – كراتشي',
    15: 'اتحاد المنظمات الإسلامية في فرنسا',
  };

  static const List<Map<String, String>> verses = [
    {
      'text': '﴿إِنَّ الصَّلَاةَ كَانَتْ عَلَى الْمُؤْمِنِينَ كِتَابًا مَوْقُوتًا﴾',
      'ref': 'سورة النساء · الآية 103',
    },
    {
      'text': '﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾',
      'ref': 'سورة الرعد · الآية 28',
    },
    {
      'text': '﴿حَافِظُوا عَلَى الصَّلَوَاتِ وَالصَّلَاةِ الْوُسْطَىٰ وَقُومُوا لِلَّهِ قَانِتِينَ﴾',
      'ref': 'سورة البقرة · الآية 238',
    },
    {
      'text': '﴿فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ﴾',
      'ref': 'سورة البقرة · الآية 152',
    },
  ];
}
