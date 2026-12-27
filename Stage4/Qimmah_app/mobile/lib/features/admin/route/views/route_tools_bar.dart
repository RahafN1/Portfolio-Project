// شريط في لوحة التحكم: تسجيل مسار (يشتغل بدون نت) + المسارات اللي تنتظر الرفع
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../views/widgets/admin_helpers.dart';
import '../route_sync_service.dart';
import 'route_record_screen.dart';
import 'route_review_screen.dart';

class RouteToolsBar extends StatelessWidget {
  const RouteToolsBar({super.key});

  Future<void> _record(BuildContext context) async {
    final store = context.read<RouteSyncService>().store;
    final result = await Navigator.push<RouteReviewResult>(
      context,
      MaterialPageRoute(builder: (_) => RouteRecordScreen(store: store)),
    );
    if (result != null && !result.redo && context.mounted) {
      showAdminToast(context, context.l10n.routeSavedOnDevice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<RouteSyncService>();
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _record(context),
              icon: const Icon(Icons.gps_fixed, size: 18),
              label: Text(l10n.routeRecordGps),
            ),
          ),
          if (sync.pending.isNotEmpty)
            Row(
              children: [
                Expanded(child: Text(l10n.routePending(sync.pending.length))),
                TextButton(
                  onPressed: sync.isSyncing ? null : sync.sync,
                  child: Text(l10n.routeSyncNow),
                ),
              ],
            ),
          // المسارات اللي رفضها السيرفر
          for (final item in sync.pending.where((i) => i.error != null))
            Row(
              children: [
                Expanded(
                  child: Text('${item.data['name']}: ${item.error}',
                      style: const TextStyle(color: AppColors.hardFg)),
                ),
                IconButton(
                  tooltip: l10n.routeDiscard,
                  icon: const Icon(Icons.close),
                  onPressed: () => sync.remove(item.id),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
