
import 'dart:typed_data';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/admin_models.dart';
import '../models/trail_request.dart';

// أرقام لوحة التحكم
class AdminStats {
  final int trails;
  final int reviews;
  final int users;

  const AdminStats({
    required this.trails,
    required this.reviews,
    required this.users,
  });
}

class AdminRepository {
  final ApiClient api;

  AdminRepository(this.api);

  Future<AdminStats> getStats() async {
    final data = await api.get(ApiEndpoints.adminStats);

    return AdminStats(
      trails: data['trails'] ?? 0,
      reviews: data['reviews'] ?? 0,
      users: data['users'] ?? 0,
    );
  }

  Future<List<AdminReview>> getReviews() async {
    final data = await api.get(
      '${ApiEndpoints.adminReviews}?limit=100',
    );

    final List list = data['reviews'] ?? [];

    return list
        .map((item) => AdminReview.fromJson(item))
        .toList();
  }

  Future<List<AdminUser>> getUsers({String query = ''}) async {
    final search =
        query.isEmpty ? '' : '&q=${Uri.encodeQueryComponent(query)}';
    final data = await api.get(
      '${ApiEndpoints.adminUsers}?limit=100$search',
      fresh: query.isNotEmpty,
    );

    final List list = data['users'] ?? [];

    return list
        .map((item) => AdminUser.fromJson(item))
        .toList();
  }

  Future<void> deleteReview(int reviewId) async {
    await api.delete(
      '${ApiEndpoints.adminReviews}/$reviewId',
    );
  }

  // suspended = true يوقف المستخدم
  // suspended = false يلغي الإيقاف
  Future<void> setSuspended(
    int userId,
    bool suspended,
  ) async {
    final action = suspended ? 'suspend' : 'unsuspend';

    await api.patch(
      '${ApiEndpoints.adminUsers}/$userId/$action',
    );
  }

  // صلاحية إضافة المسارات
  Future<void> setTrailPermission(int userId, bool allowed) async {
    await api.patch(
      '${ApiEndpoints.adminUsers}/$userId/trail-permission',
      {'can_add_trails': allowed},
    );
  }

  // مسارات الهايكرز اللي تنتظر الموافقة
  Future<List<TrailRequest>> getTrailRequests() =>
      _requests('/api/admin/trail-requests');

  // مساراتي أنا (للهايكر)
  Future<List<TrailRequest>> getMyRequests() =>
      _requests('${ApiEndpoints.trails}/mine');

  Future<List<TrailRequest>> _requests(String path) async {
    final data = await api.get(path, fresh: true);
    final List list = data['trails'] ?? [];
    return list.map((item) => TrailRequest.fromJson(item)).toList();
  }

  Future<void> reviewTrail(int trailId, bool approve) async {
    await api.patch(
      '${ApiEndpoints.adminTrails}/$trailId/${approve ? 'approve' : 'reject'}',
    );
  }

  // إضافة مسار جديد وإرجاع رقمه
  Future<int?> addTrail(Map<String, dynamic> data) async {
    final res = await api.post(
      ApiEndpoints.adminTrails,
      data,
    );

    final id = res['id'] ?? res['trail']?['id'];

    return id as int?;
  }

  // رفع صور المسار
  Future<void> uploadTrailImages(
    int trailId,
    List<Uint8List> images,
  ) async {
    await api.postFiles(
      '${ApiEndpoints.adminTrails}/$trailId/images',
      'images',
      images,
    );
  }

  // تعديل مسار موجود
  Future<void> updateTrail(
    int trailId,
    Map<String, dynamic> data,
  ) async {
    await api.put(
      '${ApiEndpoints.adminTrails}/$trailId',
      data,
    );
  }

  // استبدال خط المسار (ترتيب النقاط محفوظ) مع المسافة
  Future<void> updateTrailRoute(
    int trailId,
    Map<String, dynamic> route,
    num distance,
  ) async {
    await api.put(
      '${ApiEndpoints.adminTrails}/$trailId/route',
      {'route_coordinates': route, 'distance': distance},
    );
  }

  // حذف مسار
  Future<void> deleteTrail(int trailId) async {
    await api.delete(
      '${ApiEndpoints.adminTrails}/$trailId',
    );
  }
}

// الهايكر: نفس الإضافة ورفع الصور، بس على روابط المسارات العامة
class HikerRepository extends AdminRepository {
  HikerRepository(super.api);

  @override
  Future<int?> addTrail(Map<String, dynamic> data) async {
    final res = await api.post(ApiEndpoints.trails, data);
    return res['trail']?['id'] as int?;
  }

  @override
  Future<void> uploadTrailImages(int trailId, List<Uint8List> images) async {
    await api.postFiles(
      '${ApiEndpoints.trails}/$trailId/images',
      'images',
      images,
    );
  }
}
