import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';

// زر أحمر يفتح بالضغط المطول، عشان ما ينضغط بالغلط
class SosButton extends StatelessWidget {
  final VoidCallback onActivate;

  const SosButton({super.key, required this.onActivate});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFA6382A),
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onLongPress: onActivate,
        // ضغطة عادية: نعلم المستخدم إنه لازم يطول
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.sosHoldHint)),
        ),
        child: const SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: Text(
              'SOS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
