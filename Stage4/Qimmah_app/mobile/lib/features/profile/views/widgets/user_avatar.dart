import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/storage/image_cache.dart';
import '../../../../core/theme/app_colors.dart';

// دائرة صورة المستخدم: أفتار جاهز، أو صورة مرفوعة، أو أول حرف من الاسم
class UserAvatar extends StatelessWidget {
  final String? avatar; // "avatar:5" أو رابط، أو null
  final String initial;
  final double radius;

  const UserAvatar({
    super.key,
    required this.avatar,
    required this.initial,
    this.radius = 28,
  });

  static const int count = 16;

  static String asset(int number) => 'assets/images/avatars/'
      'qimmah_avatar_${number.toString().padLeft(2, '0')}.png';

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final letter = CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primary,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    final value = avatar;
    if (value == null || value.isEmpty) return letter;

    if (value.startsWith('avatar:')) {
      final number = int.tryParse(value.substring(7));
      if (number == null || number < 1 || number > count) return letter;
      return ClipOval(
        child: Image.asset(asset(number),
            width: size, height: size, fit: BoxFit.cover),
      );
    }

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: value,
        cacheManager: AppImageCache.instance,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => letter,
        errorWidget: (_, __, ___) => letter,
      ),
    );
  }
}
