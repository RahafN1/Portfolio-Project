// نستخدم توكن FCM لأن الباك إند يرسل عليه. الانتقال لـ FID يكون لاحقاً.
// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../../features/admin/data/admin_repository.dart';
import '../../features/admin/views/admin_dashboard_screen.dart';
import '../../features/admin/views/my_requests_screen.dart';
import '../../features/auth/viewmodels/auth_viewmodel.dart';
import '../../features/trails/data/trails_repository.dart';
import '../../features/trails/views/trail_details_screen.dart';
import '../../firebase_options.dart';
import '../constants/api_endpoints.dart';
import '../locale/locale_viewmodel.dart';
import '../network/api_client.dart';

// النظام يعرض الإشعار بنفسه والتطبيق بالخلفية أو مقفل
@pragma('vm:entry-point')
Future<void> _onBackgroundMessage(RemoteMessage message) async {}

class PushService {
  PushService._();

  static ApiClient? _api;
  static AuthViewModel? _auth;
  static LocaleViewModel? _locale;
  static GlobalKey<NavigatorState>? _navigator;
  static final List<StreamSubscription<dynamic>> _subs = [];

  static String? _token;
  static String? _registered; // "user|language|token" آخر شي أرسلناه (الضيف: guest)
  static int? _userId;
  static RemoteMessage? _pending; // إشعار انضغط قبل ما تجهز الشاشة
  static bool _shellReady = false;
  static bool _asked = false; // طلبنا إذن الإشعارات
  static Future<void> _queue = Future.value();

  static bool get _available => Firebase.apps.isNotEmpty;

  // تنادى من main() قبل runApp
  static Future<void> setup() async {
    try {
      await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform);
      FirebaseMessaging.onBackgroundMessage(_onBackgroundMessage);
    } catch (e) {
      debugPrint('Firebase init failed: $e'); // التطبيق يكمل بدون إشعارات
    }
  }

  static Future<void> start({
    required ApiClient api,
    required AuthViewModel auth,
    required LocaleViewModel locale,
    required GlobalKey<NavigatorState> navigator,
  }) async {
    if (!_available) return;
    _api = api;
    _auth = auth;
    _locale = locale;
    _navigator = navigator;
    auth.addListener(_sync);
    locale.addListener(_sync);
    AppLifecycleListener(onResume: _sync); // يعيد المحاولة كل ما رجعت للتطبيق
    try {
      final messaging = FirebaseMessaging.instance;
      // iOS: يطلع الإشعار حتى والتطبيق مفتوح
      await messaging.setForegroundNotificationPresentationOptions(
          alert: true, badge: true, sound: true);
      _subs
        ..add(messaging.onTokenRefresh.listen((token) {
          _token = token;
          _sync();
        }))
        ..add(FirebaseMessaging.onMessage.listen(_onForeground))
        ..add(FirebaseMessaging.onMessageOpenedApp.listen(_open));
      final initial = await messaging.getInitialMessage();
      if (initial != null) _open(initial);
    } catch (e) {
      debugPrint('Push start failed: $e');
    }
    _sync();
  }

  static void stop() {
    _auth?.removeListener(_sync);
    _locale?.removeListener(_sync);
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  // واحد ورا الثاني، عشان تسجيل الضيف ما يسبق أو يلحق تسجيل المستخدم
  static void _sync() => _queue = _queue.then((_) => _register());

  // نسجل توكن الجهاز، للمستخدم المسجل وللضيف
  static Future<void> _register() async {
    final auth = _auth;
    // قبل ما نقرأ الحساب المحفوظ ما نعرف هل هو ضيف
    if (auth == null || !auth.sessionChecked) return;
    final user = auth.isGuest ? null : auth.user;

    try {
      final messaging = FirebaseMessaging.instance;
      // خروج أو انتهاء جلسة أو حذف حساب: نبطل التوكن وناخذ واحد جديد كضيف
      if (user == null && _userId != null) {
        _userId = null;
        _registered = null;
        _token = null;
        try {
          await messaging.deleteToken();
        } catch (_) {}
      }
      _userId = user?.id;

      if (!_asked) {
        _asked = true;
        await messaging.requestPermission();
      }
      final settings = await messaging.getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      if (_token == null && defaultTargetPlatform == TargetPlatform.iOS) {
        // iOS يحتاج توكن APNs أول، وممكن يتأخر ثواني
        for (var i = 0; i < 15; i++) {
          if (await messaging.getAPNSToken() != null) break;
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      final token = _token ??= await messaging.getToken();
      if (token == null) return;

      final language = _locale!.locale.languageCode;
      final key = '${user?.id ?? 'guest'}|$language|$token';
      if (_registered == key) return;
      await _api!.post(
        user == null
            ? ApiEndpoints.guestDeviceToken
            : ApiEndpoints.deviceToken,
        {'token': token, 'language': language},
        keepCache: true,
      );
      _registered = key;
    } catch (e) {
      // نحاول مرة ثانية مع أول تغيير أو فتح
      debugPrint('Push registration failed: $e');
    }
  }

  // قبل تسجيل الخروج، والتوكن حق الدخول لسه موجود
  static Future<void> unregister() async {
    final token = _token;
    if (token == null) return;
    try {
      await _api?.post(ApiEndpoints.removeDeviceToken, {'token': token},
          keepCache: true);
    } catch (_) {}
  }

  static void _onForeground(RemoteMessage message) {
    // iOS يعرضه بنفسه، أندرويد لا
    final context = _navigator?.currentContext;
    final notification = message.notification;
    if (context == null || notification == null) return;
    if (Theme.of(context).platform != TargetPlatform.android) return;
    toastification.show(
      title: Text(notification.title ?? ''),
      description: Text(notification.body ?? ''),
      autoCloseDuration: const Duration(seconds: 5),
      callbacks: ToastificationCallbacks(onTap: (_) => _open(message)),
    );
  }

  static void shellReady() {
    _shellReady = true;
    final message = _pending;
    _pending = null;
    if (message != null) _open(message);
  }

  static void shellClosed() => _shellReady = false;

  static Future<void> _openTrail(int? id) async {
    if (id == null) return;
    try {
      final trail = await TrailsRepository(_api!).getTrail(id);
      _navigator?.currentState?.push(MaterialPageRoute(
        builder: (_) => TrailDetailsScreen(trail: trail),
      ));
    } catch (e) {
      debugPrint('Open trail failed: $e'); // انحذف أو ما فيه نت
    }
  }

  static void _open(RemoteMessage message) {
    final navigator = _navigator?.currentState;
    if (!_shellReady || navigator == null) {
      _pending = message;
      return;
    }
    if (message.data['type'] == 'trail_new') {
      _openTrail(int.tryParse('${message.data['trail_id']}'));
      return;
    }
    // الباقي للمسجلين بس
    if (_auth == null || _auth!.isGuest) return;

    switch (message.data['type']) {
      case 'trail_pending' when _auth!.isAdmin:
        navigator.push(MaterialPageRoute(
          builder: (_) => const AdminDashboardScreen(initialTab: 3),
        ));
      case 'trail_approved' || 'trail_rejected':
        navigator.push(MaterialPageRoute(
          builder: (_) => MyRequestsScreen(repository: HikerRepository(_api!)),
        ));
    }
  }
}
