import 'dart:convert';
import 'dart:typed_data';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import '../models/user.dart';

// يكلم الباك اند في كل شي يخص الحساب
class AuthRepository {
  final ApiClient api;
  final TokenStorage storage;

  AuthRepository(this.api, this.storage);

  // شغلات تحتاج الجلسة قبل ما تنمسح (مثل إلغاء توكن الإشعارات)
  Future<void> Function()? beforeLogout;

  // 1) إنشاء حساب ← السيرفر يرسل الرمز للإيميل
  Future<void> register(
      String name, String username, String email, String password) async {
    await api.post(ApiEndpoints.register, {
      'name': name,
      'username': username,
      'email': email,
      'password': password,
      'privacy_accepted': true, // ما نوصل هنا إلا بعد الموافقة
    });
  }

  // 2) التحقق من الرمز ← is_verified يصير true ويرجع توكن
  Future<User> verifyEmail(String email, String code) async {
    final data = await api.post(ApiEndpoints.verifyEmail, {
      'email': email,
      'code': code,
    });
    return _saveLogin(data);
  }

  // 3) إعادة إرسال الرمز
  Future<void> resendCode(String email) async {
    await api.post(ApiEndpoints.resendCode, {'email': email});
  }

  // 4) تسجيل الدخول
  Future<User> login(String identifier, String password) async {
    final data = await api.post(ApiEndpoints.login, {
      'identifier': identifier, // إيميل أو يوزر
      'password': password,
    });
    return _saveLogin(data);
  }

  // 5) تعديل الاسم ← السيرفر يرجع المستخدم المحدّث داخل مفتاح user
  Future<User> updateName(String name) async {
    final data = await api.put(ApiEndpoints.updateMe, {'name': name});
    final user = User.fromJson(data['user']);
    await storage
        .saveUser(jsonEncode(user.toJson())); // نحفظ الاسم الجديد محلياً
    return user;
  }

  // تغيير اسم المستخدم (مرة وحدة بس)
  Future<User> updateUsername(String username) async {
    final data = await api
        .put('${ApiEndpoints.updateMe}/username', {'username': username});
    final user = User.fromJson(data['user']);
    await storage.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  // اختيار أفتار جاهز (من 1 إلى 16)
  Future<User> chooseAvatar(int number) async {
    final data =
        await api.put('${ApiEndpoints.updateMe}/avatar', {'avatar': number});
    final user = User.fromJson(data['user']);
    await storage.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  // رفع صورة من الجوال
  Future<User> uploadAvatar(Uint8List bytes) async {
    final data = await api
        .postFiles('${ApiEndpoints.updateMe}/avatar', 'image', [bytes]);
    final user = User.fromJson(data['user']);
    await storage.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  // المستخدم القديم ضغط "أوافق" على سياسة الخصوصية
  Future<User> acceptPrivacy() async {
    final data = await api.put('${ApiEndpoints.updateMe}/privacy', {});
    final user = User.fromJson(data['user']);
    await storage.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  // نسيت كلمة المرور ← السيرفر يرسل رمز للإيميل
  Future<void> forgotPassword(String email) async {
    await api.post(ApiEndpoints.forgotPassword, {'email': email});
  }

  // إعادة التعيين بالرمز وكلمة المرور الجديدة
  Future<void> resetPassword(
      String email, String code, String newPassword) async {
    await api.post(ApiEndpoints.resetPassword, {
      'email': email,
      'code': code,
      'new_password': newPassword,
    });
  }

  // نجيب المستخدم المحفوظ (لو سجل دخول قبل)
  Future<User?> getSavedUser() async {
    final token = await storage.getToken();
    final userJson = await storage.getUser();
    if (token == null || userJson == null) return null;
    return User.fromJson(jsonDecode(userJson));
  }

  // نجيب بياناتي من السيرفر ونحفظها (للي سجل دخوله قبل ما ينضاف اليوزر)
  Future<User> fetchMe() async {
    final data = await api.get(ApiEndpoints.updateMe, fresh: true); // GET /api/users/me
    final user = User.fromJson(data['user']);
    await storage.saveUser(jsonEncode(user.toJson()));
    return user;
  }

  Future<void> logout() async {
    try {
      await beforeLogout?.call();
      // نلغي التوكن في الباكند (ApiClient يرسل التوكن في الـ headers)
      // ونرسل الـ refresh token عشان يلغيه بعد
      await api.post(ApiEndpoints.logout, {
        'refresh_token': await storage.getRefreshToken(),
      });
    } catch (_) {
      // حتى لو فشل الطلب (نت ضعيف أو توكن منتهي) نطلع المستخدم محلياً
    } finally {
      await storage.clear();
      api.clearCache();
    }
  }

  // حذف الحساب نهائياً (شرط آبل)
  Future<void> deleteAccount() async {
    await api.delete(ApiEndpoints.updateMe); // DELETE /api/users/me
    await storage.clear();
    api.clearCache();
  }

  // الرد شكله: { "token": "...", "user": {...} }
  Future<User> _saveLogin(Map<String, dynamic> data) async {
    api.clearCache();
    final user = User.fromJson(data['user']);
    await storage.saveToken(data['token']);
    final refreshToken = data['refresh_token'];
    if (refreshToken != null) await storage.saveRefreshToken(refreshToken);
    await storage.saveUser(jsonEncode(user.toJson()));
    return user;
  }
}
