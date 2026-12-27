import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/l10n.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'widgets/auth_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;
  bool submitted = false; // ضغط "تسجيل الدخول"
  String? loginError; // خطأ السيرفر (مثل كلمة مرور غلط)

  // يحمّر إطار الحقل الفاضي بدون عبارة
  String? _required(TextEditingController c) {
    if (!submitted || c.text.trim().isNotEmpty) return null;
    return '';
  }

  // يشيل الأحمر أول ما يكتب
  void _onTyping(String _) {
    if (submitted || loginError != null) {
      setState(() => loginError = null);
    }
  }

  Future<void> _login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    setState(() {
      submitted = true;
      loginError = null;
    });
    if (email.isEmpty || password.isEmpty) return;

    final viewModel = context.read<AuthViewModel>();
    final success = await viewModel.login(email, password);
    if (!mounted) return;

    if (success) {
      TextInput.finishAutofillContext(); // يطلع سؤال حفظ كلمة المرور
      if (viewModel.isAdmin) {
        // نمسح كل الصفحات اللي قبلها، فما فيه رجوع لواجهة اليوزر
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRouter.admin,
          (route) => false,
        );
      } else {
        Navigator.pushReplacementNamed(context, AppRouter.explore);
      }
    } else {
      // رسالة السيرفر تجي إنجليزي، فنعرّبها لو التطبيق عربي
      var message = viewModel.errorMessage;
      if (!L10n.isEnglish &&
          message == 'Invalid email, username or password') {
        message = 'بيانات الدخول غير صحيحة';
      }
      setState(() => loginError = message);
    }
  }

  void _browseAsGuest() {
    context.read<AuthViewModel>().loginAsGuest();
    Navigator.pushReplacementNamed(context, AppRouter.explore);
  }

  // العنوان الصغير فوق كل حقل ومعه نجمة حمراء
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 16),
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            TextSpan(
              text: ' *',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AuthViewModel>();

    return Scaffold(
      body: SafeArea(
        // يخلي آيفون يعرض حفظ كلمة المرور وتعبئتها
        child: AutofillGroup(
          // ما نحفظ إلا لما ينجح الطلب
          onDisposeAction: AutofillContextAction.cancel,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeader(),

                Text(
                  context.l10n.authLoginTitle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  context.l10n.authLoginSubtitle,
                  style: const TextStyle(color: AppColors.grey),
                ),

                _label(context.l10n.emailOrUsername),
                TextField(
                  controller: emailController,
                  onChanged: _onTyping,
                  autofillHints: const [AutofillHints.username],
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    hintText: 'name@example.com / username',
                    errorText: _required(emailController),
                  ),
                ),

                _label(context.l10n.authPassword),
                TextField(
                  controller: passwordController,
                  onChanged: _onTyping,
                  autofillHints: const [AutofillHints.password],
                  obscureText: hidePassword,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    errorText: _required(passwordController),
                    // زر العين يظهر ويخفي كلمة المرور
                    suffixIcon: IconButton(
                      icon: Icon(hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                      onPressed: () {
                        setState(() => hidePassword = !hidePassword);
                      },
                    ),
                  ),
                ),

                // خطأ السيرفر: سطر صغير تحت الحقل
                if (loginError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      loginError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ),

                // رابط نسيت كلمة المرور
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRouter.forgotPassword),
                    child: Text(
                      context.l10n.authForgotPassword,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  text: context.l10n.login,
                  isLoading: viewModel.isLoading,
                  onPressed: _login,
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(context.l10n.authNoAccount),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRouter.signup),
                      child: Text(
                        context.l10n.authCreateAccount,
                        style: TextStyle(
                          color: AppColors.link(context),
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.link(context),
                        ),
                      ),
                    ),
                  ],
                ),

                // خط "أو"
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(context.l10n.authOr),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 12),

                OutlinedButton(
                  onPressed: _browseAsGuest,
                  child: Text(context.l10n.authBrowseAsGuest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}