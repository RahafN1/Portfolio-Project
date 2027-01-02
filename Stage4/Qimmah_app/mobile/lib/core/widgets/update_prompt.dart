import 'dart:async';

import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';

import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';

// لو فيه نسخة أحدث بالمتجر تطلع نافذة: "لاحقاً" أو "نعم".
// مكتبة upgrader للفحص بس، والنافذة من عندنا
class UpdatePrompt extends StatefulWidget {
  final Widget child;

  const UpdatePrompt({super.key, required this.child});

  @override
  State<UpdatePrompt> createState() => _UpdatePromptState();
}

class _UpdatePromptState extends State<UpdatePrompt> {
  // بعد "لاحقاً" ما نسأل مرة ثانية إلا بعد يوم
  static final Upgrader _upgrader = Upgrader(
    countryCode: 'SA',
    durationUntilAlertAgain: const Duration(days: 1),
  );
  static bool _open = false;

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      await _upgrader.initialize();
      if (!mounted || _open || !_upgrader.shouldDisplayUpgrade()) return;
      _open = true;
      unawaited(_upgrader.saveLastAlerted());
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _UpdateDialog(onUpdate: _upgrader.sendUserToAppStore),
      );
    } catch (e) {
      debugPrint('Update check failed: $e');
    }
    _open = false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _UpdateDialog extends StatelessWidget {
  final VoidCallback onUpdate;

  const _UpdateDialog({required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    // الثيم يخلي الزر بعرض لا نهائي، فنحدد الارتفاع بس
    const size = Size(0, 48);
    const shape = StadiumBorder();
    const textStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.updateTitle,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                context.l10n.updateMessage,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: size,
                        shape: shape,
                        textStyle: textStyle,
                        backgroundColor: AppColors.grey.withValues(alpha: 0.18),
                        foregroundColor:
                            Theme.of(context).colorScheme.onSurface,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(context.l10n.updateLater),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: size,
                        shape: shape,
                        textStyle: textStyle,
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        onUpdate();
                      },
                      child: Text(context.l10n.updateYes),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
