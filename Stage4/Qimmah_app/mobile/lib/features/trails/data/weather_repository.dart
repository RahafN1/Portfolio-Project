import 'dart:convert';

import 'package:http/http.dart' as http;

// الطقس الحالي عند نقطة معينة
class Weather {
  final int code; // رمز حالة الجو
  final bool isDay;

  const Weather({required this.code, required this.isDay});
}

// يجيب الطقس من Open-Meteo (للاستخدام غير التجاري، بدون مفتاح)
class WeatherRepository {
  // نحتفظ بالطقس ربع ساعة عشان ما نطلبه كل مرة
  static const Duration _maxAge = Duration(minutes: 30);
  static final Map<String, (DateTime, Weather)> _cache = {};

  // يرجّع null لو ما قدرنا (مثلاً ما فيه نت)
  static Future<Weather?> current(double lat, double lng) async {
    final key = '$lat,$lng';
    final cached = _cache[key];
    if (cached != null && DateTime.now().difference(cached.$1) < _maxAge) {
      return cached.$2;
    }

    try {
      final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '$lat',
        'longitude': '$lng',
        'current': 'weather_code,is_day',
      });
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final current = jsonDecode(response.body)['current'];
      final weather = Weather(
        code: (current['weather_code'] as num).toInt(),
        isDay: current['is_day'] == 1,
      );
      _cache[key] = (DateTime.now(), weather);
      return weather;
    } catch (_) {
      return null;
    }
  }
}
