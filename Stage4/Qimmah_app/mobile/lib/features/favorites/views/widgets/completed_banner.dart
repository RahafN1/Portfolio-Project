import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mobile/core/units/units_viewmodel.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';

// الشريط الأخضر: "أكملت مسارين · 17 كم مشي"
class CompletedBanner extends StatelessWidget {
  final int count;
  final double distance;

  const CompletedBanner({
    super.key,
    required this.count,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    final distanceText =
        context.watch<UnitsViewModel>().format(context.l10n, distance);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.favoritesCompletedBanner(count, distanceText),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Opacity(
            opacity: 0.85,
            child: Image.asset('assets/images/logo_mountains.png', height: 22),
          ),
        ],
      ),
    );
  }
}
