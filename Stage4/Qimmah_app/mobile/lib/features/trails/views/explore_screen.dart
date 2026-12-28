import 'package:flutter/material.dart';
import 'package:mobile/core/widgets/app_toast.dart';
import 'package:provider/provider.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/widgets/guest_login_sheet.dart';
import '../../auth/viewmodels/auth_viewmodel.dart';
import '../models/trail.dart';
import '../viewmodels/explore_viewmodel.dart';
import 'widgets/difficulty_chips.dart';
import 'widgets/explore_header.dart';
import 'widgets/filter_sheet.dart';
import 'widgets/region_tabs.dart';
import '../../favorites/viewmodels/favorites_viewmodel.dart';
import '../../../core/widgets/shimmer_box.dart';
import 'widgets/trail_card_skeleton.dart';
import 'widgets/openable_trail_card.dart';
import '../../../l10n/l10n.dart';
import '../data/trails_repository.dart';
import '../../admin/data/admin_repository.dart';
import '../../admin/viewmodels/admin_viewmodel.dart';
import '../../admin/views/add_trail_screen.dart';
import '../../../core/theme/app_colors.dart';

// الرئيسية: ترحيب + بحث + فلاتر + المسارات
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ScrollController _scrollController = ScrollController();
  // آخر لغة شفناها: لو تغيّرت نعيد تحميل المسارات بالأسماء الجديدة
  String? _lang;
  bool _showTop = false; // زر الرجوع لفوق

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Localizations.localeOf(context).languageCode;
    if (_lang != null && _lang != lang) {
      // نأجّل التحميل لبعد ما ينتهي البناء، عشان ما نغيّر الحالة وسط build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<ExploreViewModel>().loadTrails();
      });
    }
    _lang = lang;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // أول ما تفتح الشاشة نجيب المسارات
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final explore = context.read<ExploreViewModel>();
      explore.loadTrails();
      explore.useLocation(); // لو الموقع مسموح نرتب بالأقرب
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // لما نقرب من آخر القائمة (٣٠٠ بكسل) نجيب الصفحة اللي بعدها
  void _onScroll() {
    final position = _scrollController.position;
    final showTop = position.pixels > 600;
    if (showTop != _showTop) setState(() => _showTop = showTop);
    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<ExploreViewModel>().loadMore();
    }
  }

  Future<void> _logout() async {
    await context.read<AuthViewModel>().logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
        context, AppRouter.login, (route) => false);
  }

  // الهايكر: نفس شاشة إضافة المسار حقت الأدمن
  Future<void> _openAddTrail() async {
    final trails = context.read<TrailsRepository>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => AdminViewModel(
            HikerRepository(trails.api),
            trails,
            hikerMode: true,
          ),
          child: const AddTrailScreen(),
        ),
      ),
    );
    if (mounted) context.read<ExploreViewModel>().loadTrails();
  }

  // لما اليوزر يضغط زر الحفظ
  Future<void> _onSaveTap(Trail trail) async {
    // إذا ضيف، نطلع له تنبيه تسجيل الدخول
    if (context.read<AuthViewModel>().isGuest) {
      showGuestLoginSheet(context);
      return; // نوقف هنا وما نحفظ
    }
    final ok = await context.read<FavoritesViewModel>().toggleSaved(trail);
    if (!ok && mounted) {
      AppToast.success(context, context.l10n.trailSaved);
      (SnackBar(content: Text(context.l10n.trailsSaveFailed)),);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final explore = context.watch<ExploreViewModel>();
    final isGuest = user?.isGuest == true;
    final name = (isGuest || (user?.name ?? '').isEmpty)
        ? context.l10n.trailsExplorerName
        : user!.name.trim().split(' ').first;

    final list = RefreshIndicator(
        onRefresh: () {
          context.read<TrailsRepository>().api.clearCache();
          explore.useLocation();
          return explore.loadTrails();
        },
        child: ListView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            ExploreHeader(
              userName: name,
              isGuest: context.watch<AuthViewModel>().isGuest,
              onProfileTap: _logout,
            ),
            ExploreSearchBar(
              onChanged: explore.setSearch,
              onFilterTap: () => showFilterSheet(context),
              filterActive: explore.hasActiveFilters,
            ),
            DifficultyChips(
              selected: explore.selectedDifficulty,
              onSelected: explore.setDifficulty,
            ),
            RegionTabs(
              regions: explore.regions,
              selected: explore.selectedRegion,
              onSelected: explore.setRegion,
            ),
            ..._buildContent(explore),
          ],
        ),
      );

    return SafeArea(
      child: Stack(
        children: [
          list,
          // end = يسار بالعربي، عشان ما يغطي زر الإضافة
          if (_showTop)
            PositionedDirectional(
              end: 16,
              bottom: 16,
              child: FloatingActionButton.small(
                heroTag: 'scroll-top',
                tooltip: context.l10n.trailsBackToTop,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                onPressed: () => _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                ),
                child: const Icon(Icons.keyboard_arrow_up),
              ),
            ),
          // يطلع للهايكر بس (start = يمين بالعربي)
          if (user?.canAddTrails == true)
            PositionedDirectional(
              start: 16,
              bottom: 16,
              child: FloatingActionButton(
                heroTag: 'add-trail',
                tooltip: context.l10n.adminAddTrailTitle,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                onPressed: _openAddTrail,
                child: const Icon(Icons.add),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(ExploreViewModel explore) {
    if (explore.isLoading) {
      return const [
        // Shimmer واحد يلف الكروت كلها عشان اللمعان يمشي عليها مع بعض
        Shimmer(
          child: Column(
            children: [
              TrailCardSkeleton(),
              TrailCardSkeleton(),
              TrailCardSkeleton(),
            ],
          ),
        ),
      ];
    }

    if (explore.errorMessage != null) {
      return [
        SizedBox(
          height: 260,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(explore.errorMessage!),
                TextButton(
                  onPressed: () {
                    context.read<TrailsRepository>().api.clearCache();
                    explore.loadTrails();
                  },
                  child: Text(context.l10n.trailsRetry),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    if (explore.trails.isEmpty) {
      // ← صارت: explore.trails.isEmpty
      return [
        SizedBox(
          height: 260,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(context).noTrailsMatch),
                if (explore.hasActiveFilters || explore.searchQuery.isNotEmpty)
                  TextButton(
                    onPressed: explore.resetFilters,
                    child: Text(AppLocalizations.of(context).resetFilters),
                  ),
              ],
            ),
          ),
        ),
      ];
    }

    final trails = explore.trails; // ← صارت: explore.trails

    return [
      // كل المسارات (عمودي)
      _SectionTitle(
          title: explore.userLocation == null
              ? AppLocalizations.of(context).trailsSection
              : context.l10n.trailsNearest),
      for (final trail in trails)
        Padding(
          key: ValueKey(
              trail.id), // عشان الأنيميشن ما يختلط لو تغيّرت القائمة بالفلتر
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: OpenableTrailCard(
            trail: trail,
            isSaved: context.watch<FavoritesViewModel>().isSaved(trail.id),
            onSaveTap: () => _onSaveTap(trail),
          ),
        ),
      //تحميل الزياده بعد شمر
      if (explore.isLoadingMore)
        const Shimmer(child: TrailCardSkeleton())
      else if (explore.loadMoreError != null)
        Center(
          child: TextButton(
            onPressed: explore.loadMore,
            child:
                Text(context.l10n.trailsLoadMoreRetry(explore.loadMoreError!)),
          ),
        ),
    ];
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _SectionTitle({required this.title}) : subtitle = null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (subtitle != null)
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFC97B47),
                fontWeight: FontWeight.w600,
              ),
            ),
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
