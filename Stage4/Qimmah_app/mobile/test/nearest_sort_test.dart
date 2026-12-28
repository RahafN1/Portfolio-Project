import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile/features/trails/models/nearest_sort.dart';
import 'package:mobile/features/trails/models/trail.dart';

Trail trail(int id, [double? lat, double? lng]) => Trail(
      id: id,
      nameAr: '',
      nameEn: '',
      regionAr: '',
      regionEn: '',
      difficulty: 'easy',
      distance: 1,
      startLat: lat,
      startLng: lng,
    );

void main() {
  test('nearest trail first, trails without a point last', () {
    const riyadh = LatLng(24.71, 46.68);
    final sorted = sortByNearest(
      [trail(1, 21.27, 40.42), trail(2), trail(3, 24.83, 46.33)],
      riyadh,
    );
    expect(sorted.map((t) => t.id), [3, 1, 2]);
  });
}
