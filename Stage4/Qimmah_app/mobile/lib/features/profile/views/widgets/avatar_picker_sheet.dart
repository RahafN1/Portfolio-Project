import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/viewmodels/auth_viewmodel.dart';
import 'user_avatar.dart';

// نافذة تغيير الصورة الشخصية
Future<void> showAvatarPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AvatarPickerSheet(pageContext: context),
  );
}

class _AvatarPickerSheet extends StatefulWidget {
  final BuildContext pageContext; // عشان التوست يطلع بعد ما تتسكر النافذة
  const _AvatarPickerSheet({required this.pageContext});

  @override
  State<_AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<_AvatarPickerSheet> {
  bool _busy = false;

  // يحفظ الاختيار: لو نجح يسكر النافذة، ولو فشل يعرض الخطأ
  Future<void> _save(Future<String?> Function() request) async {
    setState(() => _busy = true);
    final error = await request();
    if (!mounted) return;
    if (error != null) {
      setState(() => _busy = false);
      AppToast.error(context, error);
      return;
    }
    final message = context.l10n.avatarSaved;
    Navigator.pop(context);
    if (widget.pageContext.mounted) {
      AppToast.success(widget.pageContext, message);
    }
  }

  // صورة من الجوال ← قص ← رفع
  Future<void> _pickFromGallery() async {
    final auth = context.read<AuthViewModel>();
    final title = context.l10n.avatarCrop;
    final done = context.l10n.avatarDone;
    final cancel = MaterialLocalizations.of(context).cancelButtonLabel;

    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 2000,
        maxHeight: 2000,
      );
      if (picked == null) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        maxWidth: 800,
        maxHeight: 800,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title,
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: AppColors.primary,
            cropStyle: CropStyle.circle,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: title,
            doneButtonTitle: done,
            cancelButtonTitle: cancel,
            cropStyle: CropStyle.circle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );
      if (cropped == null) return; // المستخدم ألغى
      final bytes = await cropped.readAsBytes();
      if (!mounted) return;
      await _save(() => auth.uploadAvatar(bytes));
    } catch (e) {
      debugPrint('pick avatar error: $e');
      if (mounted) AppToast.error(context, context.l10n.avatarPickFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<AuthViewModel>().user?.avatar;
    final auth = context.read<AuthViewModel>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.avatarTitle,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // مكان ثابت لشريط التحميل عشان النافذة ما تتحرك
            SizedBox(
              height: 4,
              child: _busy ? const LinearProgressIndicator() : null,
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: UserAvatar.count,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemBuilder: (_, i) {
                final number = i + 1;
                final selected = current == 'avatar:$number';
                return GestureDetector(
                  onTap: _busy
                      ? null
                      : () => _save(() => auth.chooseAvatar(number)),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 2.5,
                        color: selected
                            ? AppColors.link(context)
                            : Colors.transparent,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(UserAvatar.asset(number),
                          fit: BoxFit.cover),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : _pickFromGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(context.l10n.avatarFromGallery),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
