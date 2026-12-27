import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/l10n.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'widgets/auth_header.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;
  bool agreedToPrivacy = false; // الموافقة على سياسة الخصوصية
  bool showPrivacyError = false; // يطلع الأحمر لو ما وافق

  // يفتح صفحة سياسة الخصوصية
  Future<void> _openPrivacy() async {
    await launchUrl(
      Uri.parse(
          'https://portfolio-project-production-d5d7.up.railway.app/privacy'),
      mode: LaunchMode.externalApplication,
    );
  }

  bool submitted = false; // ضغط "إنشاء حساب"

  // يحمّر إطار الحقل الفاضي
  String? _required(TextEditingController c) {
    if (!submitted || c.text.trim().isNotEmpty) return null;
    return ''; // إطار أحمر بدون عبارة
  }

  // يشيل الأحمر أول ما يكتب
  void _onTyping(String _) {
    if (submitted) setState(() {});
  }

  // يكمّل الإيميل بالنطاق المختار
  void _setDomain(String domain) {
    final name = emailController.text.split('@').first.trim();
    if (name.isEmpty) return;
    final email = '$name$domain';
    emailController.value = TextEditingValue(
      text: email,
      selection: TextSelection.collapsed(offset: email.length),
    );
    _onTyping(email);
  }

  Future<void> _signup() async {
    // نحمّر كل الناقص مرة وحدة
    setState(() {
      submitted = true;
      showPrivacyError = !agreedToPrivacy;
    });
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final username = usernameController.text.trim().toLowerCase();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        username.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      return; // الأحمر يطلع تحت الحقول
    }
    // يبدأ بحرف، وبعده حروف أو أرقام أو _ (من 3 إلى 30)
    if (!RegExp(r'^[a-z][a-z0-9_]{2,29}$').hasMatch(username)) {
      _showMessage(context.l10n.usernameRules);
      return;
    }
    if (password.length < 8) {
      _showMessage(context.l10n.authPasswordMinLength);
      return;
    }
    if (!agreedToPrivacy) return;

    // الباك اند يستقبل name واحد، فنجمع الاسم الأول والعائلة
    final name = '$firstName $lastName';

    final viewModel = context.read<AuthViewModel>();
    final success = await viewModel.register(name, username, email, password);
    if (!mounted) return;

    if (success) {
      TextInput.finishAutofillContext(); // يطلع سؤال حفظ كلمة المرور
      Navigator.pushNamed(context, AppRouter.otp);
    } else {
      _showMessage(viewModel.errorMessage!);
    }
  }

  void _browseAsGuest() {
    context.read<AuthViewModel>().loginAsGuest();
    Navigator.pushNamedAndRemoveUntil(
        context, AppRouter.explore, (route) => false);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 16),
      // اسم الحقل ومعه نجمة حمراء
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
                  context.l10n.authSignupTitle,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  context.l10n.authSignupSubtitle,
                  style: const TextStyle(color: AppColors.grey),
                ),

                // الاسم الأول واسم العائلة جنب بعض
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label(context.l10n.firstName),
                          TextField(
                            controller: firstNameController,
                            onChanged: _onTyping,
                            decoration: InputDecoration(
                              errorText: _required(firstNameController),
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z\u0600-\u06FF\s]')),
                              FilteringTextInputFormatter.deny(
                                  RegExp(r'[0-9٠-٩۰-۹]')),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label(context.l10n.lastName),
                          TextField(
                            controller: lastNameController,
                            onChanged: _onTyping,
                            decoration: InputDecoration(
                              errorText: _required(lastNameController),
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z\u0600-\u06FF\s]')),
                              FilteringTextInputFormatter.deny(
                                  RegExp(r'[0-9٠-٩۰-۹]')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                _label(context.l10n.username),
                TextField(
                  controller: usernameController,
                  onChanged: _onTyping,
                  autofillHints: const [AutofillHints.newUsername],
                  textDirection: TextDirection.ltr,
                  autocorrect: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                    LengthLimitingTextInputFormatter(30),
                  ],
                  decoration: InputDecoration(
                    errorText: _required(usernameController),
                    helperText: context.l10n.usernameRules,
                    helperMaxLines: 2,
                  ),
                ),

                _label(context.l10n.email),
                TextField(
                  controller: emailController,
                  onChanged: _onTyping,
                  autofillHints: const [AutofillHints.email],
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    hintText: 'name@example.com',
                    errorText: _required(emailController),
                  ),
                ),
                const SizedBox(height: 8),
                // اختصارات النطاقات المشهورة
                Wrap(
                  textDirection: TextDirection.ltr,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final domain in const [
                      '@gmail.com',
                      '@hotmail.com',
                      '@outlook.com',
                      '@icloud.com',
                    ])
                      ActionChip(
                        label: Text(domain, textDirection: TextDirection.ltr),
                        labelStyle: const TextStyle(fontSize: 12),
                        visualDensity: VisualDensity.compact,
                        shape: const StadiumBorder(),
                        onPressed: () => _setDomain(domain),
                      ),
                  ],
                ),

                _label(context.l10n.authPassword),
                TextField(
                  controller: passwordController,
                  onChanged: _onTyping,
                  autofillHints: const [AutofillHints.newPassword],
                  obscureText: hidePassword,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    errorText: _required(passwordController),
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
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    context.l10n.authPasswordHint,
                    style:
                        const TextStyle(color: AppColors.primary, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),

                // الموافقة على سياسة الخصوصية
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: showPrivacyError
                          ? Theme.of(context).colorScheme.error
                          : AppColors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: agreedToPrivacy,
                        isError: showPrivacyError,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                        onChanged: (v) => setState(() {
                          agreedToPrivacy = v ?? false;
                          if (agreedToPrivacy) showPrivacyError = false;
                        }),
                      ),
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(L10n.isEnglish
                                ? 'I agree to the '
                                : 'أوافق على '),
                            InkWell(
                              onTap: _openPrivacy,
                              child: Text(
                                L10n.isEnglish
                                    ? 'Privacy Policy'
                                    : 'سياسة الخصوصية',
                                style: TextStyle(
                                  color: AppColors.link(context),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (showPrivacyError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 14,
                            color: Theme.of(context).colorScheme.error),
                        const SizedBox(width: 4),
                        Text(
                          L10n.isEnglish
                              ? 'Please accept the privacy policy'
                              : 'وافق على سياسة الخصوصية',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                PrimaryButton(
                  text: context.l10n.authCreateAccountButton,
                  isLoading: viewModel.isLoading,
                  onPressed: _signup,
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(context.l10n.haveAccount),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        context.l10n.loginLink,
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