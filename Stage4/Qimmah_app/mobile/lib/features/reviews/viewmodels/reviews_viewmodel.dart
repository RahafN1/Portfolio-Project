import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../l10n/l10n.dart';
import '../data/reviews_repository.dart';
import '../models/review.dart';

// تقييمات مسار واحد: نجيبها، ننشر، نعدّل، ونحذف
class ReviewsViewModel extends ChangeNotifier {
  final ReviewsRepository repository;
  final int trailId;
  final int currentUserId; // 0 = ضيف

  ReviewsViewModel(this.repository, this.trailId, this.currentUserId);
  // ما نحدّث الشاشة بعد ما تنقفل
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  List<Review> reviews = [];
  double? averageRating;
  int total = 0;
  bool isLoading = true;
  bool hasLoaded = false; // صار عندنا بيانات من السيرفر
  String? errorMessage;
  bool photosFailed = false; // التقييم انحفظ بس الصور ما انرفعت

  // تقييمي أنا (لو كتبت تقييم لهذا المسار)
  Review? get myReview {
    if (currentUserId == 0) return null;
    for (final r in reviews) {
      if (r.userId == currentUserId) return r;
    }
    return null;
  }

  Future<void> _upload(int reviewId, List<Uint8List> images) async {
    if (images.isEmpty) return;
    try {
      await repository.uploadImages(reviewId, images);
    } catch (_) {
      photosFailed = true;
    }
  }

  Future<void> load() async {
    try {
      final page = await repository.getReviews(trailId);
      reviews = page.reviews;
      averageRating = page.averageRating;
      total = page.total;
      errorMessage = null;
      hasLoaded = true;
    } catch (_) {
      errorMessage = L10n.tr.reviewsLoadError;
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> retry() {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    return load();
  }

  // ينشر التقييم. يرجّع null لو نجح، أو رسالة الخطأ لو فشل
  Future<String?> submit({
    required int rating,
    required String comment,
    List<Uint8List> newImages = const [],
  }) async {
    photosFailed = false;
    try {
      final id = await repository.addReview(trailId, rating, comment);
      await _upload(id, newImages);
    } on ApiException catch (e) {
      if (e.statusCode == 401) return L10n.tr.reviewsSessionExpired;
      return e.message;
    } catch (_) {
      return L10n.tr.reviewsPublishFailed;
    }
    await load(); // نحدّث القائمة والمتوسط
    return null;
  }

  // يعدّل تقييمي. يرجّع null لو نجح، أو رسالة الخطأ لو فشل
  Future<String?> updateReview({
    required Review review,
    required int rating,
    required String comment,
    required List<String> keepImages,
    List<Uint8List> newImages = const [],
  }) async {
    photosFailed = false;
    try {
      await repository.updateReview(review.id, rating, comment, keepImages);
      await _upload(review.id, newImages);
    } on ApiException catch (e) {
      if (e.statusCode == 401) return L10n.tr.reviewsSessionExpired;
      return e.message;
    } catch (_) {
      return L10n.tr.reviewsPublishFailed;
    }
    await load(); // نحدّث القائمة والمتوسط
    return null;
  }

  // يرجّع true لو انحذف
  Future<bool> deleteReview(Review review) async {
    try {
      await repository.deleteReview(review.id);
    } catch (_) {
      return false;
    }
    await load();
    return true;
  }

  // يرجّع null لو نجح، أو رسالة الخطأ لو فشل
  Future<String?> reportReview(Review review, String reason) async {
    try {
      await repository.reportReview(review.id, reason);
    } on ApiException catch (e) {
      if (e.statusCode == 401) return L10n.tr.reviewsSessionExpired;
      if (e.statusCode == 409) return L10n.tr.reportAlready;
      return L10n.tr.reportFailed;
    } catch (_) {
      return L10n.tr.reportFailed;
    }
    return null;
  }
}
