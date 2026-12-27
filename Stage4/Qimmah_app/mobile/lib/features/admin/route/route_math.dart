// حسابات المسار (بدون واجهة، عشان نقدر نختبرها)
import 'package:latlong2/latlong.dart';

const _distance = Distance();

// طول الخط بالمتر
double routeLengthMeters(List<LatLng> points) {
  var total = 0.0;
  for (var i = 1; i < points.length; i++) {
    total += _distance.distance(points[i - 1], points[i]);
  }
  return total;
}

// المسافة بالكيلومتر بخانتين عشريتين (مثل عمود distance في القاعدة)
double routeKm(List<LatLng> points) {
  final km = double.parse((routeLengthMeters(points) / 1000).toStringAsFixed(2));
  return km < 0.01 ? 0.01 : km;
}

// 6 خانات = دقة حوالي 10 سم
double _round(double value) => double.parse(value.toStringAsFixed(6));

LatLng roundPoint(double lat, double lng) => LatLng(_round(lat), _round(lng));

// نفس الشكل اللي يتوقعه الباك اند: [lng, lat]
Map<String, dynamic> routeGeoJson(List<LatLng> points, String source) => {
      'type': 'FeatureCollection',
      'features': [
        {
          'type': 'Feature',
          'properties': {'source': source}, // gps أو manual
          'geometry': {
            'type': 'LineString',
            'coordinates': [
              for (final p in points) [_round(p.longitude), _round(p.latitude)],
            ],
          },
        },
      ],
    };

String formatDuration(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

// يقرر أي قراءة GPS نقبلها
class GpsFilter {
  static const double maxAccuracy = 30; // أضعف من كذا (بالمتر) نتجاهلها
  static const double minStep = 3; // أقل من كذا = واقف مكانه
  static const double maxSpeed = 8; // م/ث، أسرع من كذا = قفزة

  DateTime? _lastAt;
  int _jumps = 0;

  // بعد الإيقاف المؤقت أو فتح التسجيل من جديد
  void reset() {
    _lastAt = null;
    _jumps = 0;
  }

  bool accept(LatLng? last, LatLng next, double accuracy, DateTime at) {
    if (accuracy > maxAccuracy) return false;
    if (last == null) {
      _lastAt = at;
      return true;
    }
    final meters = _distance.distance(last, next);
    if (meters < minStep) return false;

    final lastAt = _lastAt;
    if (lastAt != null) {
      final seconds = at.difference(lastAt).inMilliseconds / 1000;
      // قفزة مستحيلة: نتجاهلها، ولو تكررت 3 مرات نصدّقها
      if (meters > 40 && meters / (seconds < 1 ? 1 : seconds) > maxSpeed) {
        if (++_jumps < 3) return false;
      }
    }
    _jumps = 0;
    _lastAt = at;
    return true;
  }
}
