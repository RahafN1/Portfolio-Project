import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile/features/admin/route/route_math.dart';
import 'package:mobile/features/admin/route/route_store.dart';

void main() {
  const a = LatLng(24.0, 46.0);
  const b = LatLng(24.001, 46.0); // حوالي 111 متر

  test('distance and GeoJSON order', () {
    expect(routeLengthMeters([a, b]), closeTo(111, 2));
    expect(routeKm([a, b]), 0.11);
    final geometry = routeGeoJson([a, b], 'gps')['features'][0]['geometry'];
    expect(geometry['coordinates'], [
      [46.0, 24.0],
      [46.0, 24.001],
    ]);
  });

  test('GPS filter drops weak, still and jumping readings', () {
    final filter = GpsFilter();
    final start = DateTime(2026);
    DateTime at(int s) => start.add(Duration(seconds: s));

    expect(filter.accept(null, a, 80, at(0)), isFalse); // دقة ضعيفة
    expect(filter.accept(null, a, 10, at(0)), isTrue);
    expect(filter.accept(a, a, 10, at(2)), isFalse); // واقف
    const far = LatLng(24.01, 46.0); // أكثر من كيلو بثانيتين
    expect(filter.accept(a, far, 10, at(2)), isFalse);
    expect(filter.accept(a, b, 10, at(90)), isTrue);
  });

  test('draft and queue survive a restart without duplicates', () async {
    final dir = await Directory.systemTemp.createTemp('route');
    var store = RouteStore(() async => dir);
    await store.saveDraft(const RouteDraft(source: 'gps', points: []));
    await store.appendPoint(a, const Duration(seconds: 1));
    await store.appendPoint(b, const Duration(seconds: 61));
    // سطر ناقص كأن التطبيق انقفل أثناء الكتابة
    await File('${dir.path}/route_draft.jsonl')
        .writeAsString('[24.0', mode: FileMode.append);

    store = RouteStore(() async => dir);
    final draft = (await store.loadDraft())!;
    expect(draft.points, [a, b]);
    expect(draft.elapsed, const Duration(seconds: 61));

    PendingUpload item(String id) => PendingUpload(
        id: id, trailId: 5, data: {'name': id}, route: {'type': 'x'});
    await store.put(item('1'));
    await store.put(item('2')); // نفس المسار: الأحدث يحل مكان القديم
    final queue = await RouteStore(() async => dir).pending();
    expect(queue.map((i) => i.id), ['2']);
    await store.remove('2');
    expect(await store.pending(), isEmpty);
    await dir.delete(recursive: true);
  });
}
