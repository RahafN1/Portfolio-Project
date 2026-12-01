import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

// وين المستخدم بالنسبة لخط المسار
class RouteProgress {
  final int segmentIndex; // القطعة اللي هو عليها: من النقطة i إلى i+1
  final LatLng snapped; // أقرب نقطة على الخط (مو بس أقرب رأس)
  final double distanceFromRoute; // كم متر بعيد عن الخط
  final double coveredMeters; // كم قطع من المسار
  final double maxCoveredMeters; // أبعد نقطة وصلها (للتمييز بين الذهاب والعودة)
  final double totalMeters; // طول المسار كامل
  final bool isOffRoute; // هل طلع عن المسار؟ (حسب دقة الـ GPS)

  const RouteProgress({
    required this.segmentIndex,
    required this.snapped,
    required this.distanceFromRoute,
    required this.coveredMeters,
    required this.maxCoveredMeters,
    required this.totalMeters,
    required this.isOffRoute,
  });

  // أبعد من كذا = طلع عن المسار (لو الـ GPS دقته أضعف، الحد يكبر معها)
  static const double offRouteMeters = 40;

  // للتوافق مع الكود القديم
  int get nearestIndex => segmentIndex;

  double get remainingMeters =>
      (totalMeters - coveredMeters).clamp(0, totalMeters).toDouble();
  double get fraction =>
      totalMeters == 0 ? 0 : (coveredMeters / totalMeters).clamp(0, 1).toDouble();
}

// أفضل تطابق بين موقع المستخدم وقطعة من الخط
class _Match {
  final int segment;
  final double t; // مكان النقطة داخل القطعة: 0 = أولها، 1 = آخرها
  final double distance; // المسافة بالمتر بين المستخدم وهذي النقطة

  const _Match(this.segment, this.t, this.distance);
}

// يحسب تقدّم المستخدم على المسار
//
// الفكرة: نقيس البعد عن "الخط" نفسه (القطع المستقيمة بين النقاط)،
// مو عن النقاط. لو النقاط متباعدة (100 متر مثلاً) والمستخدم واقف على الخط
// في النص، المسافة تطلع 0 مو 50.
class RouteTracker {
  final List<LatLng> points;

  static const double _earthRadius = 6371008.8;
  static const double _deg2rad = math.pi / 180;

  // نبحث قريب من آخر مكان: شوي وراه، وكثير قدامه (بالمتر، مو بعدد النقاط)
  static const double _searchBackMeters = 100;
  static const double _searchAheadMeters = 500;

  // لو أقرب نقطة ضمن النطاق أبعد من كذا، نبحث في المسار كامل
  static const double _localAcceptMeters = 80;

  // لو المسار يمر على نفسه (أو ذهاب وإياب على نفس الخط)، نفضّل الجزء المتصل
  // بأبعد نقطة وصلها المستخدم، ونفضّل الأمام على الخلف:
  //  - كل متر قدام أبعد نقطة = 2 سم زيادة في "التكلفة"
  //  - الرجوع للخلف أكثر من 25 متر (فوق ضجيج الـ GPS) = 30 سم لكل متر
  static const double _forwardWeight = 0.02;
  static const double _backwardWeight = 0.3;
  static const double _backwardFreeMeters = 25;

  // المسافة التراكمية عند كل نقطة (من البداية)
  late final List<double> _cumulative;

  RouteTracker(this.points) {
    _cumulative = List<double>.filled(points.length, 0);
    for (var i = 1; i < points.length; i++) {
      _cumulative[i] = _cumulative[i - 1] + _haversine(points[i - 1], points[i]);
    }
  }

  double get totalMeters => _cumulative.isEmpty ? 0 : _cumulative.last;

  // accuracyMeters: دقة قراءة الـ GPS (لو ضعيفة نتساهل في الحكم على الخروج)
  RouteProgress? locate(
    LatLng position, {
    RouteProgress? previous,
    double accuracyMeters = 0,
  }) {
    if (points.length < 2) return null;

    final offRouteLimit = math.max(
      RouteProgress.offRouteMeters,
      math.min(accuracyMeters, 100.0),
    );
    final lastSegment = points.length - 2;

    // 1) نبحث قريب من آخر مكان (يمنع القفز لو المسار يرجع لنفس المكان)
    if (previous != null) {
      final from = _segmentAt(previous.coveredMeters - _searchBackMeters);
      final to = _segmentAt(previous.coveredMeters + _searchAheadMeters);
      final near = _bestMatch(
        position,
        from,
        to,
        expectedCovered: previous.maxCoveredMeters,
      );
      if (near.distance <= _localAcceptMeters) {
        return _build(near, offRouteLimit, previous.maxCoveredMeters);
      }
    }

    // 2) أول قراءة: لو المستخدم عند بداية المسار، نبدأ من أوله
    // (مهم للمسارات الدائرية اللي نهايتها نفس بدايتها، وإلا نحسبه عند النهاية)
    if (previous == null) {
      final start = _bestMatch(
        position,
        0,
        _segmentAt(_searchAheadMeters),
        expectedCovered: 0,
      );
      if (start.distance <= _localAcceptMeters) {
        return _build(start, offRouteLimit, 0);
      }
    }

    // 3) وإلا نبحث في المسار كامل
    final all = _bestMatch(
      position,
      0,
      lastSegment,
      expectedCovered: previous?.maxCoveredMeters,
    );
    if (previous == null || all.distance <= _localAcceptMeters) {
      return _build(all, offRouteLimit, previous?.maxCoveredMeters ?? 0);
    }

    // 4) بعيد عن الخط كله: ما نقفز بالتقدّم لمكان ثاني،
    // نخلّيه مكانه ونبلّغ بالمسافة الحقيقية عن الخط
    return RouteProgress(
      segmentIndex: previous.segmentIndex,
      snapped: previous.snapped,
      distanceFromRoute: all.distance,
      coveredMeters: previous.coveredMeters,
      maxCoveredMeters: previous.maxCoveredMeters,
      totalMeters: totalMeters,
      isOffRoute: true,
    );
  }

  // رقم القطعة اللي فيها هذي المسافة التراكمية (بحث ثنائي)
  int _segmentAt(double meters) {
    final lastSegment = points.length - 2;
    if (meters <= 0) return 0;
    if (meters >= totalMeters) return lastSegment;

    var low = 0;
    var high = lastSegment;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (_cumulative[mid] <= meters) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low;
  }

  // أقرب نقطة على الخط ضمن القطع من fromSeg إلى toSeg
  // expectedCovered: التقدّم المتوقع (للمفاضلة لما المسار يمر على نفسه)
  _Match _bestMatch(
    LatLng p,
    int fromSeg,
    int toSeg, {
    double? expectedCovered,
  }) {
    // نحوّل الدرجات لأمتار حول موقع المستخدم (دقيق جداً للمسافات القصيرة)
    const metersPerDegLat = _earthRadius * _deg2rad;
    final metersPerDegLng = metersPerDegLat * math.cos(p.latitude * _deg2rad);

    var bestSegment = fromSeg;
    var bestT = 0.0;
    var bestDistance = double.infinity;
    var bestCost = double.infinity;

    for (var i = fromSeg; i <= toSeg; i++) {
      final a = points[i];
      final b = points[i + 1];

      // القطعة بالأمتار، والمستخدم عند (0, 0)
      final ax = (a.longitude - p.longitude) * metersPerDegLng;
      final ay = (a.latitude - p.latitude) * metersPerDegLat;
      final bx = (b.longitude - p.longitude) * metersPerDegLng;
      final by = (b.latitude - p.latitude) * metersPerDegLat;

      final dx = bx - ax;
      final dy = by - ay;
      final lengthSquared = dx * dx + dy * dy;

      // مسقط المستخدم على القطعة، محصور بين طرفيها
      var t = lengthSquared == 0 ? 0.0 : (-ax * dx - ay * dy) / lengthSquared;
      t = t.clamp(0.0, 1.0).toDouble();

      final px = ax + t * dx;
      final py = ay + t * dy;
      final distance = math.sqrt(px * px + py * py);

      // التكلفة = البعد الحقيقي + عقوبة على الابتعاد عن التقدّم المتوقع
      var cost = distance;
      if (expectedCovered != null) {
        final covered =
            _cumulative[i] + (_cumulative[i + 1] - _cumulative[i]) * t;
        final delta = covered - expectedCovered;
        cost += delta >= 0
            ? _forwardWeight * delta
            : _backwardWeight * math.max(0.0, -delta - _backwardFreeMeters);
      }

      if (cost < bestCost) {
        bestCost = cost;
        bestDistance = distance;
        bestSegment = i;
        bestT = t;
      }
    }

    return _Match(bestSegment, bestT, bestDistance);
  }

  RouteProgress _build(
    _Match match,
    double offRouteLimit,
    double previousMax,
  ) {
    final a = points[match.segment];
    final b = points[match.segment + 1];
    final segmentLength =
        _cumulative[match.segment + 1] - _cumulative[match.segment];

    final covered = _cumulative[match.segment] + segmentLength * match.t;

    return RouteProgress(
      segmentIndex: match.segment,
      snapped: LatLng(
        a.latitude + (b.latitude - a.latitude) * match.t,
        a.longitude + (b.longitude - a.longitude) * match.t,
      ),
      distanceFromRoute: match.distance,
      coveredMeters: covered,
      maxCoveredMeters: math.max(previousMax, covered),
      totalMeters: totalMeters,
      isOffRoute: match.distance > offRouteLimit,
    );
  }

  // المسافة بين نقطتين بالمتر (بدون تقريب)
  static double _haversine(LatLng a, LatLng b) {
    final dLat = (b.latitude - a.latitude) * _deg2rad;
    final dLng = (b.longitude - a.longitude) * _deg2rad;
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(a.latitude * _deg2rad) *
            math.cos(b.latitude * _deg2rad) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * _earthRadius * math.asin(math.sqrt(h.toDouble()));
  }
}