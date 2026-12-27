import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/units/units_viewmodel.dart';
import '../../../l10n/l10n.dart';
import '../../favorites/views/widgets/my_trail_tile.dart';
import '../data/offline_trails_store.dart';
import 'trail_map_screen.dart';

// المسارات المحمّلة: الضغط يفتح الخريطة ويبدأ التتبّع، وكله بدون نت
class OfflineTrailsScreen extends StatelessWidget {
  const OfflineTrailsScreen({super.key});

  // نتأكد قبل الحذف
  Future<void> _confirmDelete(
      BuildContext context, VoidCallback onDelete) async {
    final en = L10n.isEnglish;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(en ? 'Delete download?' : 'حذف التنزيل؟'),
        content: Text(en
            ? 'This trail will no longer be available offline.'
            : 'لن يكون هذا المسار متاحاً بدون إنترنت.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(en ? 'Cancel' : 'إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              en ? 'Delete' : 'حذف',
              style: TextStyle(
                  color: Theme.of(dialogContext).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (ok == true) onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final units = context.watch<UnitsViewModel>();
    final en = L10n.isEnglish;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          en ? 'Downloaded trails' : 'المسارات المحمّلة',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: OfflineTrailsStore.trails,
        builder: (context, trails, _) {
          // ما فيه تنزيلات
          if (trails.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.download_for_offline_outlined,
                        size: 64, color: AppColors.grey),
                    const SizedBox(height: 16),
                    Text(
                      en ? 'No downloaded trails' : 'لا توجد مسارات محمّلة',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      en
                          ? 'Download a trail to use it without internet.'
                          : 'حمّل مساراً لتستخدمه بدون إنترنت.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          // العنصر الأول سطر توضيحي، والباقي المسارات
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: trails.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.link(context).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.wifi_off,
                          size: 20, color: AppColors.link(context)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          en ? 'Available offline' : 'متاحة بدون إنترنت',
                          style: TextStyle(
                            color: AppColors.link(context),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final trail = trails[i - 1];
              final distance = units.format(context.l10n, trail.distance);

              return MyTrailTile(
                trail: trail,
                detailText: trail.estimatedDuration.isEmpty
                    ? distance
                    : '$distance · ${trail.estimatedDuration}',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TrailMapScreen(
                      initialTrail: trail,
                      startTracking: true,
                    ),
                  ),
                ),
                trailing: IconButton(
                  tooltip: en ? 'Delete' : 'حذف',
                  onPressed: () => _confirmDelete(
                    context,
                    () => OfflineTrailsStore.remove(trail.id),
                  ),
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.primary),
                ),
              );
            },
          );
        },
      ),
    );
  }
}