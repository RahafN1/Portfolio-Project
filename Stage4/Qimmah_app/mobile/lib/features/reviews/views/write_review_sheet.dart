import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../l10n/l10n.dart';
import '../models/review.dart';
import '../viewmodels/reviews_viewmodel.dart';
import 'widgets/star_rating.dart';

// يفتح ورقة "اكتب تقييمك". يرجّع true لو اننشر أو تعدّل التقييم
// لو مررنا existingReview تصير الورقة ورقة تعديل
Future<bool?> showWriteReviewSheet(
  BuildContext context, {
  required ReviewsViewModel vm,
  required String trailName,
  Review? existingReview,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true, // عشان الكيبورد ما يغطي الحقل
    showDragHandle: true,
    builder: (_) => _WriteReviewSheet(
      vm: vm,
      trailName: trailName,
      existingReview: existingReview,
    ),
  );
}

class _WriteReviewSheet extends StatefulWidget {
  final ReviewsViewModel vm;
  final String trailName;
  final Review? existingReview; // null = تقييم جديد، غير كذا = تعديل

  const _WriteReviewSheet({
    required this.vm,
    required this.trailName,
    this.existingReview,
  });

  @override
  State<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<_WriteReviewSheet> {
  final TextEditingController _controller = TextEditingController();
  int _rating = 0;
  bool _submitting = false;
  String? _error;
  final _picker = ImagePicker();
  final List<String> _keptImages = []; // صور قديمة
  final List<Uint8List> _newImages = []; // صور جديدة

  int get _slots => 3 - _keptImages.length - _newImages.length;

  Future<void> _pickImages() async {
    // التصغير يخلي الصورة أقل من 5 ميقا
    final files =
        await _picker.pickMultiImage(maxWidth: 1600, imageQuality: 80);
    final bytes =
        await Future.wait(files.take(_slots).map((f) => f.readAsBytes()));
    if (!mounted) return;
    setState(() => _newImages.addAll(bytes));
  }

  Widget _thumb(Widget image, VoidCallback onRemove) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(width: 80, height: 80, child: image),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: GestureDetector(
            onTap: _submitting ? null : onRemove,
            child: const CircleAvatar(
              radius: 12,
              backgroundColor: Colors.black54,
              child: Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  // هل نحن في وضع التعديل؟
  bool get _isEditing => widget.existingReview != null;

  // الزر ينفتح لما نختار نجوم ونكتب تعليق
  bool get _canSubmit =>
      _rating > 0 && _controller.text.trim().isNotEmpty && !_submitting;

  @override
  void initState() {
    super.initState();
    // لو نعدّل، نعبّي النجوم والتعليق القديم
    final old = widget.existingReview;
    if (old != null) {
      _rating = old.rating;
      _controller.text = old.comment;
      _keptImages.addAll(old.images);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    // نختار الدالة حسب الوضع: تعديل أو نشر جديد
    final String? error = _isEditing
        ? await widget.vm.updateReview(
            review: widget.existingReview!,
            rating: _rating,
            comment: _controller.text,
            keepImages: _keptImages,
            newImages: _newImages,
          )
        : await widget.vm.submit(
            rating: _rating,
            comment: _controller.text,
            newImages: _newImages,
          );

    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true); // اننشر أو تعدّل
    } else {
      setState(() {
        _submitting = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ارتفاع الكيبورد، عشان نرفع المحتوى فوقه
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + keyboard),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.reviewsWriteTitle,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              widget.trailName,
              style: const TextStyle(color: AppColors.grey, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.reviewsYourRating,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            StarRating(
              rating: _rating,
              size: 40,
              onChanged: (value) => setState(() => _rating = value),
            ),
            const SizedBox(height: 20),
            Text(
              context.l10n.reviewsYourComment,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              maxLines: 4,
              onChanged: (_) => setState(() {}), // يحدّث حالة الزر
              decoration: InputDecoration(
                hintText: context.l10n.reviewsCommentHint,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final url in _keptImages)
                  _thumb(
                    Image.network(url, fit: BoxFit.cover),
                    () => setState(() => _keptImages.remove(url)),
                  ),
                for (final img in _newImages)
                  _thumb(
                    Image.memory(img, fit: BoxFit.cover),
                    () => setState(() => _newImages.remove(img)),
                  ),
              ],
            ),
            if (_slots > 0)
              TextButton.icon(
                onPressed: _submitting ? null : _pickImages,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: Text(context.l10n.reviewsAddPhotos),
              ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: AppColors.hardFg)),
            ],
            const SizedBox(height: 16),
            PrimaryButton(
              text: context.l10n.reviewsPublish,
              isLoading: _submitting,
              onPressed: _canSubmit ? _submit : null,
            ),
            Center(
              child: TextButton(
                onPressed:
                    _submitting ? null : () => Navigator.pop(context, false),
                child: Text(context.l10n.reviewsCancel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
