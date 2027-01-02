import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'core/units/units_viewmodel.dart';
import 'core/locale/locale_viewmodel.dart';
import 'core/network/api_client.dart';
import 'core/routing/app_router.dart';
import 'core/services/push_service.dart';
import 'features/reviews/viewmodels/blocked_users.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_viewmodel.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/viewmodels/auth_viewmodel.dart';
import 'features/trails/data/trails_repository.dart';
import 'features/trails/viewmodels/explore_viewmodel.dart';
import 'features/favorites/data/favorites_repository.dart';
import 'features/favorites/viewmodels/favorites_viewmodel.dart';
import 'features/reviews/data/reviews_repository.dart';
import 'features/admin/data/admin_repository.dart';
import 'features/admin/route/route_store.dart';
import 'features/admin/route/route_sync_service.dart';
import 'l10n/app_localizations.dart';
import 'features/splash/views/intro_splash_screen.dart';

class QimmahApp extends StatefulWidget {
  // اللغة تنقرأ في main() قبل ما يبدأ التطبيق
  final LocaleViewModel localeViewModel;

  const QimmahApp({super.key, required this.localeViewModel});

  @override
  State<QimmahApp> createState() => _QimmahAppState();
}

class _QimmahAppState extends State<QimmahApp> {
  // نحتاجه عشان نتنقل من خارج الواجهة (لما تنتهي الجلسة)
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  // ننشئها مرة وحدة هنا، مو داخل build، عشان ما تنعاد مع كل rebuild
  late final TokenStorage _tokenStorage;
  late final ApiClient _apiClient;
  late final TrailsRepository _trailsRepository;
  late final ReviewsRepository _reviewsRepository;
  late final AdminRepository _adminRepository;
  late final FavoritesRepository _favoritesRepository;
  late final AuthViewModel _authViewModel;
  late final RouteSyncService _routeSync;

  @override
  void initState() {
    super.initState();

    _tokenStorage = TokenStorage();
    _apiClient = ApiClient(_tokenStorage);
    _trailsRepository = TrailsRepository(_apiClient);
    _reviewsRepository = ReviewsRepository(_apiClient);
    _adminRepository = AdminRepository(_apiClient);
    _favoritesRepository = FavoritesRepository(_apiClient);
    final authRepository = AuthRepository(_apiClient, _tokenStorage)
      ..beforeLogout = PushService.unregister;
    _authViewModel = AuthViewModel(authRepository);
    PushService.start(
      api: _apiClient,
      auth: _authViewModel,
      locale: widget.localeViewModel,
      navigator: _navigatorKey,
    );

    _routeSync = RouteSyncService(
      store: RouteStore(getApplicationSupportDirectory),
      repository: _adminRepository,
      isAdmin: () => _authViewModel.isAdmin,
    )..start();
    // أول ما يدخل الأدمن نرفع اللي ينتظر
    _authViewModel.addListener(_syncAfterLogin);

    // لما تنتهي الجلسة: نصفّر المستخدم ونرجّعه لتسجيل الدخول
    _apiClient.onSessionExpired = () {
      _authViewModel.handleSessionExpired();
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRouter.login,
        (route) => false,
      );
    };
  }

  bool _wasAdmin = false;

  void _syncAfterLogin() {
    final isAdmin = _authViewModel.isAdmin;
    if (isAdmin && !_wasAdmin) _routeSync.sync();
    _wasAdmin = isAdmin;
  }

  @override
  void dispose() {
    PushService.stop();
    _apiClient.onSessionExpired = null;
    _authViewModel.removeListener(_syncAfterLogin);
    _routeSync.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<TrailsRepository>.value(value: _trailsRepository),
        Provider<ReviewsRepository>.value(value: _reviewsRepository),
        Provider<AdminRepository>.value(value: _adminRepository),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider(create: (_) => UnitsViewModel()..load()),
        ChangeNotifierProvider<LocaleViewModel>.value(
          value: widget.localeViewModel,
        ),
        ChangeNotifierProvider<AuthViewModel>.value(value: _authViewModel),
        ChangeNotifierProvider<RouteSyncService>.value(value: _routeSync),
        ChangeNotifierProvider(create: (_) => BlockedUsers()..load()),
        ChangeNotifierProvider(
          create: (_) => ExploreViewModel(_trailsRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesViewModel(_favoritesRepository),
        ),
      ],
      child: Consumer2<ThemeViewModel, LocaleViewModel>(
        builder: (context, themeVm, localeVm, _) {
          return ToastificationWrapper(
            child: MaterialApp(
              navigatorKey: _navigatorKey,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context).appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeVm.mode,

              // اتجاه الواجهة (RTL/LTR) يتبع اللغة تلقائياً
              locale: localeVm.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,

              // شريط الحالة (الساعة والبطارية): لون أيقوناته يتبع الثيم
              builder: (context, child) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    // Android
                    statusBarIconBrightness:
                        isDark ? Brightness.light : Brightness.dark,
                    // iOS (القيمة معكوسة)
                    statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
                  ),
                  child: child!,
                );
              },

              routes: AppRouter.routes,
              onGenerateInitialRoutes: (String initialRoute) {
                return [
                  MaterialPageRoute(
                    builder: (context) => const IntroSplashScreen(),
                    settings: const RouteSettings(name: AppRouter.splash),
                  ),
                ];
              },
            ),
          );
        },
      ),
    );
  }
}
