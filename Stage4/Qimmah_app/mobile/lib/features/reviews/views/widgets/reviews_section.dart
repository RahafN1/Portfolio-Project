import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/collapsible_section.dart';
import '../../../../core/widgets/guest_login_sheet.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/viewmodels/auth_viewmodel.dart';
import '../../models/review.dart';
import '../../viewmodels/reviews_viewmodel.dart';
import '../../viewmodels/blocked_users.dart';
import '../delete_review_dialog.dart';
import '../write_review_sheet.dart';
import 'review_tile.dart';
import '../report_review_sheet.dart';

// قسم التقييمات في صفحة التفاصيل
class ReviewsSection extends StatelessWidget {
  final String trailName;

  const ReviewsSection({super.key, required this.trailName});

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _onWrite(BuildContext context) async {
    // الضيف يطلع له تنبيه تسجيل الدخول
    if (context.read<AuthViewModel>().isGuest) {
      showGuestLoginSheet(
        context,
        title: context.l10n.reviewsGuestLoginToRate,
      );
      return;
    }
    final vm = context.read<ReviewsViewModel>();
    final posted = await showWriteReviewSheet(
      context,
      vm: vm,
      trailName: trailName,
    );
    if (posted == true && context.mounted) {
      _toast(context, context.l10n.reviewsPosted);
    }
  }

  // يفتح ورقة التعديل ومعها التقييم القديم
  Future<void> _onEdit(BuildContext context, Review review) async {
    final vm = context.read<ReviewsViewModel>();
    final edited = await showWriteReviewSheet(
      context,
      vm: vm,
      trailName: trailName,
      existingReview: review,
    );
    if (edited == true && context.mounted) {
      _toast(context, context.l10n.reviewsPosted);
    }
  }

  Future<void> _onReport(BuildContext context, Review review) async {
    if (context.read<AuthViewModel>().isGuest) {
      showGuestLoginSheet(context, title: context.l10n.reportGuestLogin);
      return;
    }
    final reason = await showReportReasonSheet(context);
    if (reason == null || !context.mounted) return;

    final error =
        await context.read<ReviewsViewModel>().reportReview(review, reason);
    if (!context.mounted) return;
    _toast(context, error ?? context.l10n.reportSent);
  }

  // الحظر يخفي تعليقاته، ويرسل بلاغ للإدارة إذا المستخدم مسجل دخول
  Future<void> _onBlock(BuildContext context, Review review) async {
    final blocked = context.read<BlockedUsers>();
    final vm = context.read<ReviewsViewModel>();
    final isGuest = context.read<AuthViewModel>().isGuest;
    final message = context.l10n.userBlocked;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.blockUser),
        content: Text(ctx.l10n.blockUserMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.blockUser),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    _toast(context, message);
    await blocked.block(review.userId, review.userName);
    if (!isGuest) await vm.reportReview(review, 'offensive');
  }

  Future<void> _onDelete(BuildContext context, Review review) async {
    final confirmed = await showDeleteReviewDialog(context);
    if (!confirmed || !context.mounted) return;

    final ok = await context.read<ReviewsViewModel>().deleteReview(review);
    if (!context.mounted) return;
    _toast(
      context,
      ok ? context.l10n.reviewsDeleted : context.l10n.reviewsDeleteFailed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewsViewModel>();
    final mine = vm.myReview;
    final blocked = context.watch<BlockedUsers>();

    return CollapsibleSection(
      storageKey: 'reviews',
      title: vm.total > 0
          ? context.l10n.reviewsTitleWithCount(vm.total)
          : context.l10n.reviewsTitle,
      // زر الكتابة يختفي لو كتبت تقييم من قبل
      action: vm.hasLoaded && mine == null
          ? TextButton.icon(
              onPressed: () => _onWrite(context),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(context.l10n.reviewsWriteTitle),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (vm.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (vm.errorMessage != null && vm.reviews.isEmpty)
            Row(
              children: [
                Text(
                  vm.errorMessage!,
                  style: const TextStyle(color: AppColors.grey, fontSize: 14),
                ),
                TextButton(
                  onPressed: vm.retry,
                  child: Text(context.l10n.reviewsRetry),
                ),
              ],
            )
          else if (vm.reviews.isEmpty)
            Text(
              context.l10n.reviewsEmpty,
              style: const TextStyle(color: AppColors.grey, fontSize: 14),
            )
          else ...[
            // تقييمي أول القائمة
            if (mine != null)
              ReviewTile(
                review: mine,
                isMine: true,
                onEdit: () => _onEdit(context, mine),
                onDelete: () => _onDelete(context, mine),
              ),
            for (final review in vm.reviews)
              if (review.id != mine?.id && !blocked.isBlocked(review.userId))
                ReviewTile(
                  review: review,
                  onReport: () => _onReport(context, review),
                  onBlock: () => _onBlock(context, review),
                ),
          ],
        ],
      ),
    );
  }
}
