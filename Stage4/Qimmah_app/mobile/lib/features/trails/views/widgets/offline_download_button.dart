import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../../../../core/storage/image_cache.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../l10n/l10n.dart';
import '../../data/offline_trails_store.dart';
import '../../models/trail.dart';
import '../offline_trails_screen.dart';

// زر أخضر فوق الخريطة: يحمّل المسار على الجهاز
class OfflineDownloadButton extends StatefulWidget {
  final Trail trail;

  const OfflineDownloadButton({super.key, required this.trail});

  @override
  State<OfflineDownloadButton> createState() => _OfflineDownloadButtonState();
}

class _OfflineDownloadButtonState extends State<OfflineDownloadButton> {
  bool _busy = false; // عشان ما ينضغط مرتين

  static const _textStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );

  // نفس الشكل للتنبيهين: مربع بزوايا دائرية وبنفس المقاس
  Widget _toastBox(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: AppColors.primaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.primary),
        ),
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: children),
          ),
        ),
      ),
    );
  }

  Future<void> _download() async {
    if (_busy) return;

    final trail = widget.trail;

    // محمّل من قبل: ما نحمّل مرة ثانية
    if (OfflineTrailsStore.isDownloaded(trail.id)) {
      _showDone(L10n.isEnglish ? 'Already downloaded' : 'المسار محمّل من قبل');
      return;
    }

    setState(() => _busy = true);

    // 1) تنبيه "جاري التحميل"
    toastification.dismissAll();
    final loading = toastification.showCustom(
      context: context,
      alignment: Alignment.topCenter,
      // احتياط: يقفل لحاله لو ما انقفل
      autoCloseDuration: const Duration(seconds: 20),
      builder: (context, item) => _toastBox([
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          L10n.isEnglish ? 'Downloading...' : 'جاري التحميل...',
          style: _textStyle,
        ),
      ]),
    );

    // أقل مدة يظهر فيها، عشان نقدر نقفله بعدها
    final minimumTime = Future<void>.delayed(const Duration(seconds: 1));

    // 2) نحفظ خط المسار، وبعدها الصور
    final ok = await OfflineTrailsStore.save(trail);
    if (ok) {
      try {
        await Future.wait(
          trail.images.map(AppImageCache.instance.getSingleFile),
        ).timeout(const Duration(seconds: 15));
      } catch (_) {
        // الصور إضافية: لو ما نزلت، خط المسار محفوظ
      }
    }

    await minimumTime;
    toastification.dismiss(loading);
    if (!mounted) return;
    setState(() => _busy = false);

    if (!ok) {
      AppToast.error(
        context,
        L10n.isEnglish ? 'Download failed' : 'ما قدرنا نحمّل المسار',
      );
      return;
    }

    // 3) تنبيه النجاح
    _showDone(L10n.isEnglish ? 'Route downloaded' : 'تم تحميل المسار');
  }

  // تنبيه النجاح: سطر واحد وجنبه "عرض"
  void _showDone(String message) {
    final navigator = Navigator.of(context);

    // نشيل أي تنبيه قبله عشان ما يتكدسون
    toastification.dismissAll();

    toastification.showCustom(
      context: context,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 4),
      builder: (context, item) => _toastBox([
        const Icon(Icons.check_circle_outline,
            size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(message, style: _textStyle),
        const SizedBox(width: 8),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.accent),
          onPressed: () {
            toastification.dismiss(item);
            navigator.push(
              MaterialPageRoute(builder: (_) => const OfflineTrailsScreen()),
            );
          },
          child: Text(
            L10n.isEnglish ? 'View' : 'عرض',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: OfflineTrailsStore.trails,
      builder: (context, _, __) {
        final done = OfflineTrailsStore.isDownloaded(widget.trail.id);
        return IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          tooltip: L10n.isEnglish ? 'Download route' : 'تحميل المسار',
          onPressed: _download,
          icon: Icon(
            done ? Icons.cloud_done_outlined : Icons.cloud_download_outlined,
          ),
        );
      },
    );
  }
}
