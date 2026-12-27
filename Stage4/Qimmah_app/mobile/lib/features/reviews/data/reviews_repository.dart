import 'dart:typed_data';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/review.dart';

// التقييمات + المتوسط + العدد الكلي
class ReviewsPage {
  final List<Review> reviews;
  final double? averageRating;
  final int total;

  const ReviewsPage({
    required this.reviews,
    required this.averageRating,
    required this.total,
  });
}

class ReviewsRepository {
  final ApiClient api;

  ReviewsRepository(this.api);

  // الرد: { "average_rating": 4.5, "reviews": [...], "page": 1, "total": 3 }
  Future<ReviewsPage> getReviews(int trailId, {int limit = 50}) async {
    final data = await api.get(
      '${ApiEndpoints.trailReviews(trailId)}?limit=$limit',
    );
    final List list = data['reviews'] ?? [];
    return ReviewsPage(
      reviews: list.map((item) => Review.fromJson(item)).toList(),
      averageRating: double.tryParse(data['average_rating'].toString()),
      total: data['total'] ?? list.length,
    );
  }

  // يحتاج تسجيل دخول (التوكن يروح تلقائي من ApiClient)
  Future<int> addReview(int trailId, int rating, String comment) async {
    final res = await api.post(ApiEndpoints.trailReviews(trailId), {
      'rating': rating,
      'comment': comment.trim(),
    });
    return res['id'] as int;
  }

  // السيرفر يسمح بس لصاحب التقييم
  Future<void> deleteReview(int reviewId) async {
    await api.delete(ApiEndpoints.review(reviewId));
  }

  // يعدّل تقييمي. السيرفر يسمح بس لصاحب التقييم
  Future<void> updateReview(
    int reviewId,
    int rating,
    String comment,
    List<String> keepImages,
  ) async {
    await api.put(ApiEndpoints.review(reviewId), {
      'rating': rating,
      'comment': comment.trim(),
      'images': keepImages,
    });
  }

  Future<void> uploadImages(int reviewId, List<Uint8List> images) async {
    await api.postFiles(
      '${ApiEndpoints.review(reviewId)}/images',
      'images',
      images,
    );
  }

  // التبليغ عن تقييم (يحتاج تسجيل دخول)
  Future<void> reportReview(int reviewId, String reason) async {
    await api.post(ApiEndpoints.reportReview(reviewId), {'reason': reason});
  }
}
