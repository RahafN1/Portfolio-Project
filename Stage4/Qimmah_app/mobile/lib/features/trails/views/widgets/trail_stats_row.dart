import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile/core/units/units_viewmodel.dart';
import '../../../../core/theme/app_colors.dart';
import '../../models/trail.dart';
import 'package:mobile/core/utils/difficulty_label.dart';
import '../../../../l10n/l10n.dart';

// الكروت الثلاثة: المسافة / المدة / الصعوبة (الصعوبة ملوّنة حسب مستواها)
class TrailStatsRow extends StatelessWidget {
  final Trail trail;

  const TrailStatsRow({super.key, required this.trail});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.route,
            value: context
                .watch<UnitsViewModel>()
                .format(context.l10n, trail.distance),
            label: context.l10n.trailsDistance,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.schedule,
            value:
                trail.estimatedDuration.isEmpty ? '-' : trail.estimatedDuration,
            label: context.l10n.trailsEstimatedDuration,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.landscape,
            value: difficultyLabel(context, trail.difficulty),
            label: context.l10n.difficulty,
            fg: AppColors.difficultyFg(trail.difficulty),
            bg: AppColors.difficultyBg(trail.difficulty),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? fg; // لون مخصص (للصعوبة)
  final Color? bg;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.fg,
    this.bg,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final iconColor = fg ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
      decoration: BoxDecoration(
        color: bg ?? cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: bg == null ? Border.all(color: AppColors.border) : null,
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 8),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: fg?.withValues(alpha: 0.8) ?? AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
