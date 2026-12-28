import 'package:latlong2/latlong.dart';

import 'trail.dart';

// يرتب المسارات من الأقرب للمستخدم (بالمسافة لمدخل المسار أو بدايته)
// واللي ما لها نقطة تجي آخر شي
List<Trail> sortByNearest(List<Trail> trails, LatLng from) {
  double meters(Trail t) {
    final lat = t.accessLat ?? t.startLat;
    final lng = t.accessLng ?? t.startLng;
    if (lat == null || lng == null) return double.infinity;
    return const Distance().distance(from, LatLng(lat, lng));
  }

  final distances = {for (final t in trails) t.id: meters(t)};
  return [...trails]..sort((a, b) {
      final order = distances[a.id]!.compareTo(distances[b.id]!);
      return order != 0 ? order : a.id.compareTo(b.id);
    });
}
