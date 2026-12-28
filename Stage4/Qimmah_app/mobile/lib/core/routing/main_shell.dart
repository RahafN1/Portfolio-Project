import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/auth/viewmodels/auth_viewmodel.dart';
import '../../features/profile/views/profile_screen.dart';
import '../../features/trails/views/explore_screen.dart';
import '../theme/app_colors.dart';
import '../services/push_service.dart';
import '../../features/favorites/views/favorites_screen.dart';
import '../../features/trails/views/trail_map_screen.dart';
import '../../l10n/l10n.dart';

// الهيكل الرئيسي: الصفحة الحالية + شريط التنقل السفلي
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  bool _privacyPostponed = false; // لو فشل الحفظ وضغط "لاحقاً"

  // الترتيب من اليمين لليسار: استكشاف، الخريطة، مساراتي، حسابي
  static final _tabs = [
    _TabInfo((c) => c.l10n.tabExplore, Icons.home_outlined, Icons.home),
    _TabInfo((c) => c.l10n.tabMap, Icons.map_outlined, Icons.map),
    _TabInfo((c) => c.l10n.tabMyTrails, Icons.bookmark_border, Icons.bookmark),
    _TabInfo((c) => c.l10n.tabProfile, Icons.person_outline, Icons.person),
  ];

  @override
  void initState() {
    super.initState();
    // لو التطبيق انفتح من إشعار، نفتح صفحته بعد ما تجهز الشاشة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PushService.shellReady();
    });
  }

  @override
  void dispose() {
    PushService.shellClosed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // المستخدم القديم اللي ما وافق (الضيف ما نسأله)
    final user = context.watch<AuthViewModel>().user;
    final needsPrivacy = !_privacyPostponed &&
        user != null &&
        !user.isGuest &&
        user.privacyAccepted == false;

    return Stack(
      children: [
        Scaffold(
          // IndexedStack عشان الصفحة تحافظ على حالتها لما ننتقل بين التبويبات
          body: IndexedStack(
            index: _index,
            children: const [
              ExploreScreen(),
              TrailMapScreen(),
              FavoritesScreen(),
              ProfileScreen(),
            ],
          ),
          bottomNavigationBar: _BottomBar(
            tabs: _tabs,
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
          ),
        ),
        // نافذة الموافقة فوق كل شي
        if (needsPrivacy) ...[
          const ModalBarrier(dismissible: false, color: Colors.black54),
          _PrivacyDialog(
            onLater: () => setState(() => _privacyPostponed = true),
          ),
        ],
      ],
    );
  }
}

class _PrivacyDialog extends StatefulWidget {
  final VoidCallback onLater;

  const _PrivacyDialog({required this.onLater});

  @override
  State<_PrivacyDialog> createState() => _PrivacyDialogState();
}

class _PrivacyDialogState extends State<_PrivacyDialog> {
  bool _saving = false;
  bool _failed = false;
  bool _agreed = false;
  bool _showError = false; // يطلع الأحمر لو ما أشّر

  Future<void> _accept() async {
    if (!_agreed) {
      setState(() => _showError = true);
      return;
    }
    setState(() {
      _saving = true;
      _failed = false;
    });
    final ok = await context.read<AuthViewModel>().acceptPrivacy();
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failed = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final en = L10n.isEnglish;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.privacy_tip_outlined,
                  size: 48, color: AppColors.link(context)),
              const SizedBox(height: 16),
              Text(
                en ? 'Your privacy matters' : 'خصوصيتك تهمنا',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                en
                    ? 'Please review and accept our privacy policy to continue.'
                    : 'نحتاج موافقتك على سياسة الخصوصية للمتابعة.',
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.6),
              ),
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse(
                      'https://portfolio-project-production-d5d7.up.railway.app/privacy'),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(
                  en ? 'Read the privacy policy' : 'عرض سياسة الخصوصية',
                  style: TextStyle(
                    color: AppColors.link(context),
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.link(context),
                  ),
                ),
              ),
              if (_failed)
                Text(
                  en
                      ? 'Could not save, try again.'
                      : 'تعذّر الحفظ، حاول مرة أخرى.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              CheckboxListTile(
                value: _agreed,
                isError: _showError,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  en
                      ? 'I agree to the Privacy Policy'
                      : 'أوافق على سياسة الخصوصية',
                  style: const TextStyle(fontSize: 14),
                ),
                onChanged: (v) => setState(() {
                  _agreed = v ?? false;
                  if (_agreed) _showError = false;
                }),
              ),
              if (_showError)
                Text(
                  en
                      ? 'You must accept the privacy policy'
                      : 'لازم توافق على سياسة الخصوصية',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _saving ? null : _accept,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(en ? 'Continue' : 'متابعة'),
              ),
              // يطلع بس لو فشل الحفظ، عشان ما يتعلق المستخدم
              if (_failed)
                TextButton(
                  onPressed: widget.onLater,
                  child: Text(en ? 'Later' : 'لاحقاً'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabInfo {
  final String Function(BuildContext) label;
  final IconData icon;
  final IconData activeIcon;

  const _TabInfo(this.label, this.icon, this.activeIcon);
}

class _BottomBar extends StatelessWidget {
  final List<_TabInfo> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomBar({
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    //عشان النافقيشن يصير يتفاعل مع الاسود والالبيض
    final barColor = isDark ? const Color(0xFF22382B) : const Color(0xFF0F2D1C);
    final inactive = isDark ? const Color(0xFFA9B8AF) : const Color(0xFFC9D1CC);

    return Container(
      color: Colors.transparent,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(32),
              border: isDark
                  ? Border.all(color: Colors.white.withValues(alpha: 0.08))
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(32),
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            tabs[i].icon,
                            color: i == currentIndex
                                ? AppColors.accent
                                : inactive,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tabs[i].label(context),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: i == currentIndex
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: i == currentIndex
                                  ? AppColors.accent
                                  : inactive,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}