import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../data/auth_repository.dart';
import '../models/user.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository repository;

  AuthViewModel(this.repository);

  User? user; // المستخدم الحالي
  bool isLoading = false;
  bool sessionChecked = false; // عرفنا هل فيه حساب محفوظ أو لا
  String? errorMessage;
  String? emailToVerify; // نحتاجه في شاشة الرمز
  String? emailToReset; // الإيميل في مسار نسيت كلمة المرور
  // نرجع true إذا اليوزر ضيف أو ما سجّل دخول أصلاً
  bool get isGuest => user == null || user!.role == 'guest';
  // هل المستخدم أدمن؟ (من الدور اللي يرجعه السيرفر، مو من الإيميل)
  bool get isAdmin => user != null && user!.role == 'admin';

  Future<bool> checkSavedLogin() async {
    try {
      user = await repository.getSavedUser();
    } finally {
      sessionChecked = true;
      notifyListeners();
    }
    // نحدّث دايماً: ممكن الأدمن أعطاه أو سحب منه صلاحية إضافة المسارات
    if (user != null && !user!.isGuest) _refreshUser();
    return user != null;
  }

  Future<void> _refreshUser() async {
    try {
      final fresh = await repository.fetchMe();
      if (user == null) return; // طلع من الحساب أثناء الطلب
      user = fresh;
      notifyListeners();
    } catch (_) {
      // بدون نت: نكمل بالبيانات المحفوظة ونحاول المرة الجاية
    }
  }

  // يحفظ موافقة المستخدم القديم. يرجّع false لو فشل
  Future<bool> acceptPrivacy() async {
    try {
      user = await repository.acceptPrivacy();
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('acceptPrivacy error: $e');
      return false;
    }
  }

  Future<bool> register(
      String name, String username, String email, String password) async {
    _startLoading();
    try {
      await repository.register(name, username, email, password);
      emailToVerify = email;
      _stopLoading();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  Future<bool> verifyEmail(String code) async {
    _startLoading();
    try {
      user = await repository.verifyEmail(emailToVerify!, code);
      _stopLoading();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  Future<bool> resendCode() async {
    _startLoading();
    try {
      await repository.resendCode(emailToVerify!);
      _stopLoading();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _startLoading();
    try {
      await repository.forgotPassword(email);
      emailToReset = email;
      _stopLoading();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  Future<bool> resetPassword(String code, String newPassword) async {
    _startLoading();
    try {
      await repository.resetPassword(emailToReset!, code, newPassword);
      emailToReset = null;
      _stopLoading();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  Future<bool> login(String identifier, String password) async {
    _startLoading();
    try {
      user = await repository.login(identifier, password);
      _stopLoading();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  // تعديل الاسم: نرسله للباك ونحدّث المستخدم الحالي
  Future<bool> updateName(String name) async {
    _startLoading();
    try {
      user = await repository.updateName(name);
      _stopLoading();
      return true;
    } catch (e) {
      _showError(e);
      return false;
    }
  }

  Future<bool> updateUsername(String username) async {
    _startLoading();
    try {
      user = await repository.updateUsername(username);
      _stopLoading();
      return true;
    } catch (e) {
      if (e is ApiException && e.statusCode == 409) {
        errorMessage = L10n.tr.usernameTaken;
        isLoading = false;
        notifyListeners();
      } else {
        _showError(e);
      }
      return false;
    }
  }

  // الصورة الشخصية: ترجّع null لو نجح، أو رسالة الخطأ
  Future<String?> chooseAvatar(int number) =>
      _saveAvatar(() => repository.chooseAvatar(number));

  Future<String?> uploadAvatar(Uint8List bytes) =>
      _saveAvatar(() => repository.uploadAvatar(bytes));

  Future<String?> _saveAvatar(Future<User> Function() request) async {
    try {
      user = await request();
      notifyListeners();
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('avatar error: $e');
      return e is ApiException ? e.message : L10n.tr.authCheckConnection;
    }
  }

  // الضيف ما يكلم السيرفر، بس نعطيه اسم "ضيف"
  void loginAsGuest() {
    user = User(id: 0, name: L10n.tr.authGuestName, email: '', role: 'guest');
    notifyListeners();
  }

  Future<void> logout() async {
    await repository.logout();
    user = null;
    notifyListeners();
  }

  Future<bool> deleteAccount() async {
    try {
      await repository.deleteAccount();
      user = null;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // تنادى من ApiClient لما تنتهي الجلسة.
  // التوكن انمسح هناك، فهنا نصفّر حالة المستخدم بس (بدون طلب للسيرفر)
  void handleSessionExpired() {
    user = null;
    isLoading = false;
    errorMessage = null;
    emailToVerify = null;
    notifyListeners();
  }

  void _startLoading() {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
  }

  void _stopLoading() {
    isLoading = false;
    notifyListeners();
  }

  void _showError(Object e) {
    if (kDebugMode) debugPrint('AuthViewModel error: $e');

    if (e is ApiException) {
      errorMessage = e.message;
    } else {
      errorMessage = L10n.tr.authCheckConnection;
    }
    isLoading = false;
    notifyListeners();
  }
}
