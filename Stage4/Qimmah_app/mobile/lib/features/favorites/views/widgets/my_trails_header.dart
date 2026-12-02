import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

// أعلى صفحة مساراتي: الشعار فقط (نفس شكل هيدر الاستكشاف، بدون شريط ولا خط)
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
        ],
      ),
    );
  }
}
