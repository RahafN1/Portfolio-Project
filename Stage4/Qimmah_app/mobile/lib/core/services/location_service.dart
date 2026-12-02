import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../l10n/l10n.dart';

// كل شي يخص موقع المستخدم
// الموقع يبقى على الجهاز، وما نرسله لأي سيرفر
class LocationService {
  // يرجّع موقع المستخدم الحالي، أو null لو ما قدرنا
  Future<Position?> getCurrentLocation() async {
    // 1) هل خدمة الموقع (GPS) شغّالة في الجهاز؟
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    // 2) هل عندنا إذن؟ لو لا، نطلبه (هنا تطلع نافذة النظام)
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // 3) لو رفض، أو رفض نهائياً، نوقف
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    // 4) نجيب الموقع بأعلى دقة، ومعه مهلة عشان ما يعلّق للأبد
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (e) {
      // انتهت المهلة أو صار خطأ: نجرّب آخر موقع معروف بدل ما نوقف
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (e) {
        return null;
      }
    }
  }

  // موقع مستمر أثناء المسار: تحديث كل ما تحرّك المستخدم مترين
  Stream<Position> positionStream() {
    return Geolocator.getPositionStream(locationSettings: _trackingSettings());
  }

  // إعدادات التتبّع حسب الجهاز
  LocationSettings _trackingSettings() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AndroidSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 2,
          intervalDuration: const Duration(seconds: 1),
          // إشعار دائم يخلّي أندرويد ما يوقف الموقع لما تنطفي الشاشة
          // أو يروح التطبيق للخلفية (وهذا أكثر سبب لتعليق التتبّع)
          foregroundNotificationConfig: ForegroundNotificationConfig(
            notificationTitle: L10n.isEnglish ? 'Qimmah' : 'قمة',
            notificationText:
                L10n.isEnglish ? 'Tracking your hike' : 'جارٍ تتبّع مسارك',
            enableWakeLock: true,
          ),
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return AppleSettings(
          accuracy: LocationAccuracy.best,
          activityType: ActivityType.fitness, // مشي: نظام iOS يتعامل معه صح
          distanceFilter: 2,
          pauseLocationUpdatesAutomatically: false, // لا توقف التحديث لحالها
          allowBackgroundLocationUpdates: false,
        );
      default:
        return const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 2,
        );
    }
  }
}