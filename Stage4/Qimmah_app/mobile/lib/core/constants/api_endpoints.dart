class ApiEndpoints {
 // رابط الرايل واي
  static const String baseUrl = 'https://portfolio-project-production-d5d7.up.railway.app';

  static const String privacyPolicy = '$baseUrl/privacy';
  static const String supportEmail = 'qimmah.info@gmail.com';
  static const String register = '/api/auth/register';
  static const String forgotPassword = '/api/auth/forgot-password';
  static const String resetPassword = '/api/auth/reset-password';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendCode = '/api/auth/resend-code';
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String refresh = '/api/auth/refresh';
  static const String updateMe = '/api/users/me';
  static const String deviceToken = '/api/users/me/device-token';
  static const String guestDeviceToken = '/api/users/guest-device-token';
  static const String removeDeviceToken = '/api/users/me/device-token/remove';

  static const String trails = '/api/trails';
    // مساراتي (تحتاج تسجيل دخول)
  static const String favorites = '/api/users/me/favorites';
  static const String completedTrails = '/api/users/me/completed-trails';
    // التقييمات
  static String trailReviews(int trailId) => '/api/trails/$trailId/reviews';
  static String review(int reviewId) => '/api/reviews/$reviewId';
  static String reportReview(int reviewId) => '/api/reviews/$reviewId/report';
    // الأدمن
  static const String adminStats = '/api/admin/stats';
  static const String adminUsers = '/api/admin/users';
  static const String adminReviews = '/api/admin/reviews';
  static const String adminTrails = '/api/admin/trails';
}
