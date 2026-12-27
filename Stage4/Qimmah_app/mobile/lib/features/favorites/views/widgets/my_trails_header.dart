import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../trails/views/offline_trails_screen.dart';

// أعلى صفحة مساراتي: الشعار + زر المسارات المحمّلة
class MyTrailsHeader extends StatelessWidget {
  const MyTrailsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          // الشعار
          Column(
            children: [
              Image.asset('assets/images/logo_mountains.png', height: 22),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'قمّة',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: AppColors.disabled,
                  ),
                  const Text(
                    'Qimmah',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          // زر المسارات المحمّلة
          IconButton(
            iconSize: 30,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.primaryOnDark
                : AppColors.primary,
            icon: const Icon(Icons.cloud_download_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OfflineTrailsScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
