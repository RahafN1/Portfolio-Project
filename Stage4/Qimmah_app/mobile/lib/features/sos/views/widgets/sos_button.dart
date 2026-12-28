import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/l10n.dart';
import '../../../trails/models/trail.dart';
import '../sos_screen.dart';

// زر أحمر دائري يفتح شاشة الطوارئ بضغطة وحدة مع اهتزاز بسيط
// (الفتح ما يتصل بأحد، فالضغط بالغلط ما يضر)
class SosButton extends StatelessWidget {
  final Trail? trail; // null لو ما فيه مسار مختار

  const SosButton({super.key, this.trail});

  static const color = Color(0xFFA6382A);

  void _open(BuildContext context) {
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => SosScreen(trailName: trail?.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.sosTitle,
      child: Material(
        color: color,
        // الإطار الأبيض يميزه عن أزرار الخريطة
        shape: const CircleBorder(
          side: BorderSide(color: Colors.white, width: 3),
        ),
        elevation: 6,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _open(context),
          child: const SizedBox(
            width: 60,
            height: 60,
            child: Center(
              child: Text(
                'SOS',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
