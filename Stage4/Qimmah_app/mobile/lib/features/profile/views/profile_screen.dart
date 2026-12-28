import 'package:flutter/material.dart'; // عناصر الواجهة
import 'package:provider/provider.dart'; // نقرأ الـ ViewModels
import 'package:url_launcher/url_launcher.dart';
import 'package:mobile/core/units/units_viewmodel.dart';
import 'package:flutter/services.dart';
import '../../reviews/viewmodels/blocked_users.dart';
import '../../../core/routing/app_router.dart'; // أسماء الصفحات
import '../../../core/theme/app_colors.dart'; // الألوان
import '../../../core/theme/theme_viewmodel.dart'; // الوضع الداكن
import '../../auth/viewmodels/auth_viewmodel.dart'; // حالة تسجيل الدخول
import '../../favorites/viewmodels/favorites_viewmodel.dart'; // أرقام مساراتي
import '../../../core/locale/locale_viewmodel.dart';
import '../../../l10n/l10n.dart';
import '../../../core/constants/api_endpoints.dart';
import 'change_username_dialog.dart';
import 'widgets/avatar_picker_sheet.dart';
import 'widgets/user_avatar.dart';
import '../../admin/route/route_sync_service.dart';
import '../../admin/views/my_requests_screen.dart';

// صفحة حسابي: زائر أو مسجّلة
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // أول حرف من الاسم للدائرة
  String _initial(String name) => name.trim().isEmpty
      ? L10n.tr.profileInitialFallback
      : name.trim().characters.first;

  // حوار تأكيد تسجيل الخروج
  Future<void> _confirmLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.logout),
        content: Text(context.l10n.profileLogoutMessage),
        actions: [
          // الزرين جنب بعض، وزر الخروج أعرض لأن كلمته أطول
          Row(
            children: [
              Expanded(
                flex: 1,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => Navigator.pop(ctx, false),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.profileCancel,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.logout,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final auth = context.read<AuthViewModel>();
    await auth.logout(); // نمسح التوكن والمستخدم
    auth.loginAsGuest(); // نرجع كزائر
  }

  // حقت حذف الحساب عشان التفاحه تقبل تطبيقنا
  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteAccountTitle),
        content: Text(context.l10n.deleteAccountMessage),
        actions: [
          Row(
            children: [
              // الإلغاء والحذف نفس العرض (flex متساوي) ونفس الارتفاع
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => Navigator.pop(ctx, false),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.profileCancel,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.deleteAccount,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final auth = context.read<AuthViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final success = await auth.deleteAccount();
    if (success) {
      auth.loginAsGuest(); // نرجع كزائر مثل تسجيل الخروج
      messenger
          .showSnackBar(SnackBar(content: Text(L10n.tr.deleteAccountDone)));
    } else {
      messenger.showSnackBar(SnackBar(
          content: Text(auth.errorMessage ?? L10n.tr.deleteAccountFailed)));
    }
  }

  // زر زجاجي (نفس اللي في السبلاش)
  Widget _glassButton({
    required bool isDark,
    required String tooltip,
    required VoidCallback? onTap,
    required EdgeInsets padding,
    required Widget child,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark
            ? Colors.black.withValues(alpha: 0.45)
            : Colors.white.withValues(alpha: 0.85),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }

  // أزرار اللغة والوضع الداكن (يسار)
  Widget _topButtons(BuildContext context, bool isDark) {
    final color = isDark ? AppColors.textDark : AppColors.textLight;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _glassButton(
              isDark: isDark,
              tooltip: context.watch<LocaleViewModel>().isEnglish
                  ? 'العربية'
                  : 'English',
              onTap: () => context.read<LocaleViewModel>().toggle(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.watch<LocaleViewModel>().isEnglish ? 'AR' : 'EN',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.language, size: 18, color: color),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _glassButton(
              isDark: isDark,
              tooltip: isDark
                  ? context.l10n.profileLightMode
                  : context.l10n.profileDarkMode,
              onTap: () => context.read<ThemeViewModel>().setDark(!isDark),
              padding: const EdgeInsets.all(9),
              child: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 18,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // عنوان المجموعة + كرت واحد يضم الصفوف
  Widget _group(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 13, color: AppColors.grey)),
        const SizedBox(height: 8),
        // Material يقص خلفية الضغط على الزوايا الدائرية
        Material(
          color: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  // صف واحد داخل المجموعة
  Widget _row({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? subtitle,
  }) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: subtitle,
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  // سياسة الخصوصية وتواصل معنا
  Widget _helpGroup(BuildContext context) {
    return _group(
      L10n.isEnglish ? 'Help & privacy' : 'المساعدة والخصوصية',
      [
        _row(
          icon: Icons.privacy_tip_outlined,
          title: context.l10n.privacyPolicy,
          onTap: () => launchUrl(Uri.parse(ApiEndpoints.privacyPolicy),
              mode: LaunchMode.externalApplication),
        ),
        _row(
          icon: Icons.mail_outline,
          title: context.l10n.contactUs,
          subtitle: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              ApiEndpoints.supportEmail,
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 12, color: AppColors.muted(context)),
            ),
          ),
          onTap: () => launchUrl(
              Uri(scheme: 'mailto', path: ApiEndpoints.supportEmail)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = context.watch<AuthViewModel>().user;
    final loggedIn = user != null && !user.isGuest; // مسجّلة فعلاً؟

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // أزرار اللغة والوضع الداكن فوق
          _topButtons(context, isDark),
          const SizedBox(height: 16),

          Text(
            AppLocalizations.of(context).tabProfile,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),

          if (loggedIn) ...[
            _userCard(context, user.name, user.username, user.email,
                user.avatar), // الصورة والاسم واليوزر والإيميل
            const SizedBox(height: 12),
            _stats(context), // الإحصائيات
            const SizedBox(height: 20),

            _group(AppLocalizations.of(context).account, [
              _row(
                icon: Icons.edit_outlined,
                title: AppLocalizations.of(context).editProfile,
                onTap: () => _editSheet(context, user.name, user.email),
              ),
              // تغيير اليوزر يظهر بس للي ما غيره قبل
              if (user.canChangeUsername == true)
                _row(
                  icon: Icons.alternate_email,
                  title: AppLocalizations.of(context).changeUsername,
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => const ChangeUsernameDialog(),
                  ),
                ),
              // طلبات الهايكر
              if (user.canAddTrails)
                _row(
                  icon: Icons.pending_actions_outlined,
                  title: context.l10n.myRequestsTitle,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MyRequestsScreen(
                        repository: context.read<RouteSyncService>().repository,
                      ),
                    ),
                  ),
                ),
              const _DistanceUnitTile(),
              const _BlockedUsersTile(),
            ]),
          ] else ...[
            _guestCard(context),
            const SizedBox(height: 16),
            _group(AppLocalizations.of(context).account,
                const [_DistanceUnitTile(), _BlockedUsersTile()]),
          ],

          const SizedBox(height: 20),
          _helpGroup(context),

          // الخروج وحذف الحساب آخر شي (للمسجّلة فقط)
          if (loggedIn) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                side: BorderSide(color: Colors.red.shade300),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _confirmLogout(context),
              icon: const Icon(Icons.logout),
              label: Text(AppLocalizations.of(context).logout),
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: () => _confirmDeleteAccount(context),
              child: Text(AppLocalizations.of(context).deleteAccount),
            ),
          ],
        ],
      ),
    );
  }

  // بطاقة المسجّلة
  Widget _userCard(BuildContext context, String name, String? username,
      String email, String? avatar) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // الضغط على الصورة يفتح نافذة تغييرها
          GestureDetector(
            onTap: () => showAvatarPicker(context),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                UserAvatar(avatar: avatar, initial: _initial(name)),
                // علامة الكاميرا: توضّح إن الصورة تتغير
                PositionedDirectional(
                  end: -2,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Theme.of(context).colorScheme.surface,
                          width: 2),
                    ),
                    child: const Icon(Icons.photo_camera,
                        size: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                if (username != null) ...[
                  const SizedBox(height: 2),
                  Text('@$username',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 2),
                Text(email,
                    textDirection: TextDirection.ltr,
                    style:
                        const TextStyle(color: AppColors.grey, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // الإحصائيات من بيانات مساراتي (محفوظة، مكتملة، مجموع الكيلومترات)
  Widget _stats(BuildContext context) {
    final fav = context.watch<FavoritesViewModel>();
    final units = context.watch<UnitsViewModel>();
    Widget item(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary)),
                const SizedBox(height: 2),
                Text(label,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        item('${fav.saved.length}', AppLocalizations.of(context).statSaved),
        const SizedBox(width: 8),
        item('${fav.completed.length}',
            AppLocalizations.of(context).statCompleted),
        const SizedBox(width: 8),
        item(
          units.number(fav.completedDistance),
          units.isMiles
              ? AppLocalizations.of(context).statMilesWalked
              : AppLocalizations.of(context).statKmWalked,
        ),
      ],
    );
  }

  // نافذة تعديل البيانات
  void _editSheet(BuildContext context, String name, String email) {
    final parts = name.trim().split(' ');
    final first = TextEditingController(text: parts.first);
    final last = TextEditingController(
        text: parts.length > 1 ? parts.sublist(1).join(' ') : '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(sheetCtx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(context).editProfile,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: first,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z\u0621-\u063A\u0641-\u0652 ]')),
                    ],
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).firstName,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: last,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z\u0621-\u063A\u0641-\u0652 ]')),
                    ],
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).lastName,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: TextEditingController(text: email),
              enabled: false, // الإيميل ما يتغير
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).email,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () async {
                // ندمج الاسم الأول واسم العائلة في حقل name واحد
                final newName =
                    '${first.text.trim()} ${last.text.trim()}'.trim();
                if (newName.isEmpty) return;
                final auth = context.read<AuthViewModel>();
                final ok = await auth.updateName(newName);
                if (!context.mounted) return;
                if (sheetCtx.mounted &&
                    (ModalRoute.of(sheetCtx)?.isCurrent ?? false)) {
                  Navigator.pop(sheetCtx);
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? AppLocalizations.of(context).changesSaved
                        : (auth.errorMessage ??
                            AppLocalizations.of(context).saveFailed)),
                  ),
                );
              },
              child: Text(AppLocalizations.of(context).saveChanges),
            ),
          ],
        ),
      ),
    );
  }

  // بطاقة الزائر
  Widget _guestCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primaryLight,
            child: Icon(Icons.person_outline, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context).guestTitle,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).guestMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () => Navigator.pushNamed(context, AppRouter.login),
              child: Text(AppLocalizations.of(context).login),
            ),
          ),
        ],
      ),
    );
  }
}

// قائمة المحظورين وإلغاء الحظر
class _BlockedUsersTile extends StatelessWidget {
  const _BlockedUsersTile();

  void _show(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final blocked = ctx.watch<BlockedUsers>();
        return SimpleDialog(
          title: Text(ctx.l10n.blockedUsers),
          children: [
            if (blocked.users.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(ctx.l10n.noBlockedUsers),
              ),
            for (final entry in blocked.users.entries)
              ListTile(
                title: Text(entry.value),
                trailing: TextButton(
                  onPressed: () => blocked.unblock(entry.key),
                  child: Text(ctx.l10n.unblock),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.block),
      title: Text(context.l10n.blockedUsers),
      onTap: () => _show(context),
    );
  }
}

// اختيار وحدة المسافة: كم / ميل (صف داخل المجموعة)
class _DistanceUnitTile extends StatelessWidget {
  const _DistanceUnitTile();

  @override
  Widget build(BuildContext context) {
    final units = context.watch<UnitsViewModel>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.straighten, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              context.l10n.distanceUnit,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          SegmentedButton<DistanceUnit>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: [
              ButtonSegment(
                value: DistanceUnit.km,
                label: Text(context.l10n.unitKmShort),
              ),
              ButtonSegment(
                value: DistanceUnit.mi,
                label: Text(context.l10n.unitMiShort),
              ),
            ],
            selected: {units.unit},
            onSelectionChanged: (s) => units.setUnit(s.first),
          ),
        ],
      ),
    );
  }
}