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

  @override
  Widget build(BuildContext context) {
    final units = context.watch<UnitsViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.isEnglish ? 'Downloaded trails' : 'المسارات المحمّلة'),
      ),
      body: ValueListenableBuilder(
        valueListenable: OfflineTrailsStore.trails,
        builder: (context, trails, _) {
          if (trails.isEmpty) {
            return Center(
              child: Text(
                L10n.isEnglish
                    ? 'No downloaded trails yet'
                    : 'ما حمّلت أي مسار للحين',
                style: const TextStyle(color: AppColors.grey, fontSize: 15),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: trails.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final trail = trails[i];
              return MyTrailTile(
                trail: trail,
                detailText: units.format(context.l10n, trail.distance),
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
                  tooltip: L10n.isEnglish ? 'Delete' : 'حذف',
                  onPressed: () => OfflineTrailsStore.remove(trail.id),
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
