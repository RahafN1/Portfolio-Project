// تسجيل المسار بالـ GPS
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../l10n/l10n.dart';
import 'route_math.dart';
import 'route_store.dart';

enum RecorderStatus { idle, recording, paused, finished }

enum RecorderProblem { gpsOff, permissionDenied }

class RouteRecorder extends ChangeNotifier {
  final RouteStore store;

  RouteRecorder(this.store);

  RecorderStatus status = RecorderStatus.idle;
  final List<LatLng> points = [];
  LatLng? currentPosition;
  double? accuracy;

  final _filter = GpsFilter();
  final _watch = Stopwatch();
  Duration _before = Duration.zero; // مدة محفوظة من قبل
  StreamSubscription<Position>? _sub;
  Timer? _ticker;
  DateTime? _lastFix;
  bool _skipFilterOnce = false;
  bool _disposed = false;

  Duration get elapsed => _before + _watch.elapsed;
  double get meters => routeLengthMeters(points);

  // ما وصلت قراءة دقيقة من فترة
  bool get weakSignal =>
      status == RecorderStatus.recording &&
      ((accuracy ?? 999) > GpsFilter.maxAccuracy ||
          _lastFix == null ||
          DateTime.now().difference(_lastFix!).inSeconds > 15);

  // نكمل تسجيل انحفظ قبل (يبدأ موقوف)
  void restore(RouteDraft draft) {
    points
      ..clear()
      ..addAll(draft.points);
    _before = draft.elapsed;
    status = RecorderStatus.paused;
    _notify();
  }

  // إعادة التسجيل من الصفر
  void reset() {
    points.clear();
    _watch.reset();
    _before = Duration.zero;
    status = RecorderStatus.idle;
    _notify();
  }

  Future<RecorderProblem?> start() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return RecorderProblem.gpsOff;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return RecorderProblem.permissionDenied;
    }
    if (_disposed) return null;

    if (status == RecorderStatus.idle) {
      await store.saveDraft(const RouteDraft(source: 'gps', points: []));
    }
    status = RecorderStatus.recording;
    _filter.reset();
    _skipFilterOnce = true;
    _watch.start();
    _subscribe();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _notify());
    _notify();
    return null;
  }

  Future<void> pause() => _stop(RecorderStatus.paused);

  Future<void> finish() => _stop(RecorderStatus.finished);

  Future<void> _stop(RecorderStatus next) async {
    _watch.stop();
    _ticker?.cancel();
    status = next;
    await _sub?.cancel();
    _sub = null;
    // نحفظ المدة النهائية مع النقاط
    if (points.isNotEmpty) {
      await store.saveDraft(
          RouteDraft(source: 'gps', points: points, elapsed: elapsed));
    }
    _notify();
  }

  void _subscribe() {
    _sub?.cancel();
    _sub = Geolocator.getPositionStream(locationSettings: _settings()).listen(
      _onPosition,
      onError: (_) {
        accuracy = null;
        _notify();
        // نحاول مرة ثانية بعد شوي
        Future.delayed(const Duration(seconds: 3), () {
          if (!_disposed && status == RecorderStatus.recording) _subscribe();
        });
      },
    );
  }

  void _onPosition(Position position) {
    if (_disposed || status != RecorderStatus.recording) return;
    final next = roundPoint(position.latitude, position.longitude);
    currentPosition = next;
    accuracy = position.accuracy;
    if (position.accuracy <= GpsFilter.maxAccuracy) _lastFix = DateTime.now();

    // أول قراءة بعد الإيقاف المؤقت: المسافة من آخر نقطة طبيعي تكون كبيرة
    final last = _skipFilterOnce || points.isEmpty ? null : points.last;
    if (_filter.accept(last, next, position.accuracy, position.timestamp)) {
      _skipFilterOnce = false;
      if (points.isEmpty || points.last != next) {
        points.add(next);
        unawaited(store.appendPoint(next, elapsed));
      }
    }
    _notify();
  }

  // إعدادات خاصة بالتسجيل: يكمل والشاشة مقفلة
  LocationSettings _settings() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return AndroidSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 0,
          intervalDuration: const Duration(seconds: 2),
          foregroundNotificationConfig: ForegroundNotificationConfig(
            notificationTitle: L10n.tr.appName,
            notificationText: L10n.tr.routeRecordingNotification,
            enableWakeLock: true,
          ),
        );
      case TargetPlatform.iOS:
        return AppleSettings(
          accuracy: LocationAccuracy.best,
          activityType: ActivityType.fitness,
          distanceFilter: 0,
          pauseLocationUpdatesAutomatically: false,
          allowBackgroundLocationUpdates: true,
          showBackgroundLocationIndicator: true,
        );
      default:
        return const LocationSettings(accuracy: LocationAccuracy.best);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _sub?.cancel();
    super.dispose();
  }
}
