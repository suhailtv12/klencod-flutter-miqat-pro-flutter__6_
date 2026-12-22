import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/prayer_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? _qiblaAngle;
  double? _distanceKm;
  String _status = 'اضغط تحديد الموقع لحساب زاوية القبلة الحقيقية.';

  double _toRad(double deg) => deg * math.pi / 180.0;
  double _toDeg(double rad) => rad * 180.0 / math.pi;

  void _compute(double lat, double lng) {
    final phi1 = _toRad(lat);
    final phi2 = _toRad(AppConstants.kaabaLat);
    final dLng = _toRad(AppConstants.kaabaLng - lng);
    final y = math.sin(dLng);
    final x = math.cos(phi1) * math.tan(phi2) - math.sin(phi1) * math.cos(dLng);
    final bearing = (_toDeg(math.atan2(y, x)) + 360.0) % 360.0;

    const r = 6371.0;
    final dLat = _toRad(AppConstants.kaabaLat - lat);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(phi1) * math.cos(phi2) * math.pow(math.sin(dLng / 2), 2);
    final dist = r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    setState(() {
      _qiblaAngle = bearing;
      _distanceKm = dist;
      _status = 'تم حساب القبلة من موقعك (${lat.toStringAsFixed(3)}, ${lng.toStringAsFixed(3)}).';
    });
  }

  Future<void> _locate() async {
    setState(() => _status = 'جارٍ تحديد موقعك عبر GPS…');
    try {
      final pos = await PrayerService.getCurrentPosition();
      await StorageService.setCoords(pos.latitude, pos.longitude);
      _compute(pos.latitude, pos.longitude);
    } catch (e) {
      setState(() => _status = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  void initState() {
    super.initState();
    if (StorageService.lat != null && StorageService.lng != null) {
      _compute(StorageService.lat!, StorageService.lng!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اتجاه القبلة')),
      body: StreamBuilder<CompassEvent>(
        stream: FlutterCompass.events,
        builder: (context, snapshot) {
          final heading = snapshot.data?.heading;
          final angleRad = (_qiblaAngle != null)
              ? _toRad((_qiblaAngle! - (heading ?? 0)))
              : 0.0;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.gold, width: 2),
                    gradient: const RadialGradient(
                      colors: [Color(0xFF143C2E), Color(0xFF071A13)],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Positioned(
                        top: 10,
                        child: Text('ش',
                            style: TextStyle(
                                color: AppTheme.gold,
                                fontWeight: FontWeight.bold)),
                      ),
                      Transform.rotate(
                        angle: angleRad,
                        child: const Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: EdgeInsets.only(top: 28),
                            child: Icon(Icons.navigation,
                                size: 64, color: AppTheme.goldBright),
                          ),
                        ),
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.gold, width: 2),
                        ),
                        child: const Center(
                          child: Text('🕋', style: TextStyle(fontSize: 22)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat('زاوية القبلة',
                          _qiblaAngle != null ? '${_qiblaAngle!.toStringAsFixed(1)}°' : '—'),
                      _stat('المسافة',
                          _distanceKm != null ? '${_distanceKm!.round()} كم' : '—'),
                      _stat('البوصلة',
                          heading != null ? '${heading.round()}°' : 'غير متاح'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _locate,
                icon: const Icon(Icons.my_location),
                label: const Text('تحديد موقعي (GPS)'),
              ),
              const SizedBox(height: 10),
              Text(_status, textAlign: TextAlign.center),
              if (heading == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'ملاحظة: إذا لم يدعم الجهاز مستشعر البوصلة فسيعرض السهم الزاوية الجغرافية الدقيقة للقبلة من الشمال الحقيقي.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppTheme.mutedDark),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String label, String val) => Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text(val,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold)),
        ],
      );
}
