import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';

class PermissionStatusSummary {
  final bool location;
  final bool notification;
  final bool overlay;
  final bool exactAlarm;
  final bool batteryOptimizationIgnored;

  const PermissionStatusSummary({
    required this.location,
    required this.notification,
    required this.overlay,
    required this.exactAlarm,
    required this.batteryOptimizationIgnored,
  });

  int get grantedCount => [
        location,
        notification,
        overlay,
        exactAlarm,
        batteryOptimizationIgnored,
      ].where((e) => e).length;
}

class PermissionService {
  static const MethodChannel _channel =
      MethodChannel(AppConstants.nativeChannel);

  static Future<PermissionStatusSummary> checkAll() async {
    final loc = await Permission.locationWhenInUse.isGranted;
    final notif = await Permission.notification.isGranted;
    final overlay = await checkOverlayPermission();
    final exact = await checkExactAlarmPermission();
    final battery = await checkBatteryOptimization();
    return PermissionStatusSummary(
      location: loc,
      notification: notif,
      overlay: overlay,
      exactAlarm: exact,
      batteryOptimizationIgnored: battery,
    );
  }

  static Future<bool> requestLocation() async {
    final status = await Permission.locationWhenInUse.request();
    return status.isGranted;
  }

  static Future<bool> requestNotification() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  static Future<bool> checkOverlayPermission() async {
    try {
      return await _channel.invokeMethod<bool>('checkOverlayPermission') ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    await _channel.invokeMethod('requestOverlayPermission');
  }

  static Future<bool> checkBatteryOptimization() async {
    try {
      return await _channel.invokeMethod<bool>('checkBatteryOptimization') ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestBatteryOptimization() async {
    await _channel.invokeMethod('requestBatteryOptimization');
  }

  static Future<bool> checkExactAlarmPermission() async {
    try {
      return await _channel.invokeMethod<bool>('checkExactAlarmPermission') ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestExactAlarmPermission() async {
    await _channel.invokeMethod('requestExactAlarmPermission');
  }
}
