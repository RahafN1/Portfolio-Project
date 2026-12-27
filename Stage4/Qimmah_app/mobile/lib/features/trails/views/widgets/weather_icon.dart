import 'dart:async';
import 'package:flutter/material.dart';

import '../../data/weather_repository.dart';

// أيقونة الطقس الحالي جنب اسم المنطقة
class WeatherIcon extends StatefulWidget {
  final double lat;
  final double lng;

  const WeatherIcon({super.key, required this.lat, required this.lng});

  @override
  State<WeatherIcon> createState() => _WeatherIconState();
}

class _WeatherIconState extends State<WeatherIcon> {
  Weather? _weather;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    // نشيّك كل دقيقة، والـ repository ما يطلب جديد إلا بعد نص ساعة
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final weather = await WeatherRepository.current(widget.lat, widget.lng);
    // لو فشل (ما فيه نت) نخلي آخر طقس عرضناه
    if (weather != null && mounted) setState(() => _weather = weather);
  }

  // رمز الحالة ← أيقونة ولون
  static (IconData, Color) _look(Weather w) {
    const sun = Color(0xFFFFCC00);
    const cloud = Color(0xFF90A4AE);
    const water = Color(0xFF42A5F5);

    final code = w.code;
    if (code <= 1) {
      return w.isDay
          ? (Icons.wb_sunny_rounded, sun)
          : (Icons.nightlight_round, const Color(0xFF7986CB));
    }
    if (code <= 3) return (Icons.cloud, cloud);
    if (code <= 48) return (Icons.foggy, cloud);
    if (code >= 95) return (Icons.thunderstorm, water);
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return (Icons.ac_unit, water);
    }
    return (Icons.water_drop, water);
  }

  @override
  Widget build(BuildContext context) {
    final weather = _weather;
    if (weather == null) return const SizedBox.shrink();

    final (icon, color) = _look(weather);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: Icon(icon, size: 24, color: color),
    );
  }
}
