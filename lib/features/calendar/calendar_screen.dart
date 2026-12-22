import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const List<Map<String, String>> _occasions = [
    {'name': 'رأس السنة الهجرية', 'date': '1 محرم'},
    {'name': 'يوم عاشوراء', 'date': '10 محرم'},
    {'name': 'ليلة الإسراء والمعراج', 'date': '27 رجب'},
    {'name': 'بداية شهر رمضان المبارك', 'date': '1 رمضان'},
    {'name': 'عيد الفطر السعيد', 'date': '1 شوال'},
    {'name': 'يوم عرفة', 'date': '9 ذو الحجة'},
    {'name': 'عيد الأضحى المبارك', 'date': '10 ذو الحجة'},
  ];

  int _offset = StorageService.hijriOffset;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final h = HijriCalendar.fromDate(now.add(Duration(days: _offset)));

    return Scaffold(
      appBar: AppBar(title: const Text('التقويم الهجري والميلادي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('${h.hDay} ${h.longMonthName} ${h.hYear} هـ',
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.gold)),
                  const SizedBox(height: 6),
                  Text('الموافق: ${now.day} / ${now.month} / ${now.year} م',
                      style: const TextStyle(fontSize: 15)),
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
                  const Text('تصحيح التاريخ الهجري يدوياً (حسب رؤية الهلال)',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: AppTheme.gold)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton.outlined(
                        onPressed: () async {
                          if (_offset > -3) {
                            setState(() => _offset--);
                            await StorageService.setHijriOffset(_offset);
                          }
                        },
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text('$_offset يوم',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      IconButton.outlined(
                        onPressed: () async {
                          if (_offset < 3) {
                            setState(() => _offset++);
                            await StorageService.setHijriOffset(_offset);
                          }
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('المناسبات الإسلامية السنوية',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.gold)),
                  const SizedBox(height: 8),
                  ..._occasions.map((o) => ListTile(
                        dense: true,
                        title: Text(o['name']!),
                        trailing: Chip(label: Text(o['date']!)),
                      )),
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'قد تختلف بعض التواريخ الهجرية بيوم واحد حسب رؤية الهلال في كل بلد.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
