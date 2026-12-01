import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/location_service.dart';
import '../utils/route_tracker.dart';

// تتبّع المستخدم وهو على المسار: موقعه، تقدّمه على الخط، وكم مرّ من آخر تحديث
// ما يعرف شي عن الخريطة ولا الشاشة؛ الشاشة تسمعه وتتصرف
class TrailTrackingViewModel extends ChangeNotifier {
  final LocationService _locationService;

  TrailTrackingViewModel(this._locationService);

  // قراءة أدق من كذا (بالمتر) نعتبرها ضعيفة
  static const double _maxAccuracyMeters = 50;

  // لو ما وصلتنا قراءة جيدة من كذا ثانية، نقبل حتى الضعيفة (أحسن من التجمّد)
  static const int _weakSignalSeconds = 15;

  // أسرع من كذا (م/ث) لشخص ماشي = قفزة GPS مو حركة حقيقية
  static const double _maxWalkingSpeed = 15;

  // لو ما وصل أي تحديث من كذا ثانية، نعيد تشغيل قناة الموقع
  static const int _stallSeconds = 20;

  // موقع المستخدم (null = للحين ما نعرفه)
  // أثناء المسار: لو هو على الخط يكون مثبّت عليه، وإلا موقع الـ GPS نفسه
  LatLng? myLocation;

  // هل المستخدم بدأ المسار؟
  bool onTrail = false;

  // هل الكاميرا تتبع المستخدم؟ (تنطفي لو حرّك الخريطة بيده)
  bool following = true;

  // وين المستخدم بالنسبة للخط (null = ما حسبناه)
  RouteProgress? progress;

  // هل طلع عن المسار؟ (نتأكد من قراءتين متتاليتين عشان ما ينط الشريط)
  bool isOffRoute = false;

  // كم ثانية مرّت من آخر تحديث للموقع.
  // ValueNotifier لحاله عشان الشريط بس يتحدّث كل ثانية، مو الشاشة كلها
  final ValueNotifier<int> secondsAgo = ValueNotifier<int>(0);

  // الشاشة تحدد وش يصير لما توصل هذي الأحداث
  void Function(LatLng here)? onPosition; // وصل موقع جديد (الكاميرا تتبعه)
  VoidCallback? onFinished; // وصل نهاية المسار
  VoidCallback? onLocationError; // انقطعت قناة الموقع

  RouteTracker? _tracker;
  StreamSubscription<Position>? _positionSub;
  Timer? _timer;
  Timer? _retryTimer;
  bool _finishedShown = false; // عشان رسالة "وصلت" تطلع مرة وحدة
  bool _errorShown = false; // عشان رسالة الخطأ ما تتكرر
  bool _disposed = false;

  // لفلترة القراءات
  Position? _lastAccepted;
  DateTime? _lastAcceptedAt;
  int _jumpStreak = 0;
  int _offRouteStreak = 0;

  // يجيب موقع المستخدم الحالي ويحفظه. يرجّع false لو ما قدرنا (رفض أو GPS طافي)
  Future<bool> findMyLocation() async {
    final position = await _locationService.getCurrentLocation();
    if (_disposed || position == null) return false;

    myLocation = LatLng(position.latitude, position.longitude);
    _notify();
    return true;
  }

  // يبدأ التتبّع على خط المسار (لازم نكون جبنا الموقع قبل)
  void start(List<LatLng> route) {
    final here = myLocation;
    if (here == null) return;

    _tracker = RouteTracker(route);
    progress = _tracker!.locate(here);
    isOffRoute = progress?.isOffRoute ?? false;
    if (progress != null && !progress!.isOffRoute) {
      myLocation = progress!.snapped;
    }

    _finishedShown = false;
    _errorShown = false;
    _lastAccepted = null;
    _lastAcceptedAt = null;
    _jumpStreak = 0;
    _offRouteStreak = 0;
    onTrail = true;
    following = true;
    secondsAgo.value = 0;

    // الموقع المستمر: كل ما يتحرك المستخدم نحدّث
    _subscribe();

    // الساعة: تعدّ "آخر تحديث قبل كم ثانية"، ولو طالت نعيد تشغيل القناة
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      secondsAgo.value++;
      if (onTrail && secondsAgo.value % _stallSeconds == 0) _subscribe();
    });

    _notify();
  }

  // ينهي التتبّع (النقطة الزرقاء تبقى مكانها)
  void end() {
    _timer?.cancel();
    _retryTimer?.cancel();
    _positionSub?.cancel();
    _positionSub = null;
    _tracker = null;
    progress = null;
    isOffRoute = false;
    onTrail = false;
    _notify();
  }

  void setFollowing(bool value) {
    if (following == value) return;
    following = value;
    _notify();
  }

  // يفتح قناة الموقع من جديد (يلغي القديمة لو كانت معلّقة)
  void _subscribe() {
    _positionSub?.cancel();
    _positionSub = _locationService.positionStream().listen(
          _handlePosition,
          onError: (_) => _handleStreamProblem(),
          onDone: _handleStreamProblem,
        );
  }

  // القناة انقطعت أو انتهت: نبلّغ مرة وحدة، ونحاول نرجّعها بعد 3 ثواني
  void _handleStreamProblem() {
    if (_disposed || !onTrail) return;

    if (!_errorShown) {
      _errorShown = true;
      onLocationError?.call();
    }

    _retryTimer?.cancel();
    _retryTimer = Timer(const Duration(seconds: 3), () {
      if (!_disposed && onTrail) _subscribe();
    });
  }

  // هل نقبل هذي القراءة؟ نرفض الضعيفة والقفزات الغريبة
  bool _isUsable(Position pos, DateTime now) {
    final last = _lastAccepted;
    final lastAt = _lastAcceptedAt;
    if (last == null || lastAt == null) return true;

    final silentSeconds = now.difference(lastAt).inSeconds;

    // 1) دقة ضعيفة: نتجاهلها طالما عندنا قراءة أحسن وحديثة
    if (pos.accuracy > _maxAccuracyMeters && silentSeconds < _weakSignalSeconds) {
      return false;
    }

    // 2) قفزة مستحيلة: نتجاهلها، بس لو تكررت 3 مرات نصدّق إنه فعلاً انتقل
    final meters = Geolocator.distanceBetween(
      last.latitude,
      last.longitude,
      pos.latitude,
      pos.longitude,
    );
    final seconds = math.max(silentSeconds, 1);
    if (meters > 60 && meters / seconds > _maxWalkingSpeed) {
      _jumpStreak++;
      if (_jumpStreak < 3) return false;
    }

    _jumpStreak = 0;
    return true;
  }

  // كل ما توصل نقطة موقع جديدة
  void _handlePosition(Position pos) {
    if (_disposed || !onTrail) return;

    _errorShown = false;
    final now = DateTime.now();
    if (!_isUsable(pos, now)) return;

    _lastAccepted = pos;
    _lastAcceptedAt = now;

    final raw = LatLng(pos.latitude, pos.longitude);
    final located = _tracker?.locate(
      raw,
      previous: progress,
      accuracyMeters: pos.accuracy,
    );

    // لو هو على الخط: نثبّت النقطة عليه (تمشي على الخط بالضبط)
    // لو بعيد: نعرض موقعه الحقيقي، ونبلّغ "خارج المسار" بعد قراءتين متتاليتين
    var shown = raw;
    if (located == null) {
      isOffRoute = false;
    } else if (located.isOffRoute) {
      _offRouteStreak++;
      isOffRoute = _offRouteStreak >= 2;
    } else {
      _offRouteStreak = 0;
      isOffRoute = false;
      shown = located.snapped;
    }

    progress = located;
    myLocation = shown;
    secondsAgo.value = 0;
    _notify();

    onPosition?.call(shown);

    // وصل النهاية (أكثر من 97% وباقي أقل من 30 متر)
    if (located != null &&
        !_finishedShown &&
        located.fraction >= 0.97 &&
        located.remainingMeters < 30) {
      _finishedShown = true;
      onFinished?.call();
    }
  }

  // ما نبلّغ أحد بعد ما تنقفل الشاشة
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _retryTimer?.cancel();
    _positionSub?.cancel(); // يوقف القناة لما تنقفل الصفحة
    secondsAgo.dispose();
    super.dispose();
  }
}