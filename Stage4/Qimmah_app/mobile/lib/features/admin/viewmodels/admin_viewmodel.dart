import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../trails/data/trails_repository.dart';
import '../../trails/models/trail.dart';
import '../data/admin_repository.dart';
import '../models/admin_models.dart';
import '../models/trail_request.dart';

// كل بيانات لوحة التحكم: الأرقام + المسارات + التقييمات + المستخدمين
class AdminViewModel extends ChangeNotifier {
  final AdminRepository repository;
  final TrailsRepository trailsRepository;

  final bool hikerMode; // الهايكر ما يحمّل بيانات لوحة التحكم

  AdminViewModel(this.repository, this.trailsRepository,
      {this.hikerMode = false});

  int trailsCount = 0;
  int reviewsCount = 0;
  int usersCount = 0;

  List<Trail> trails = [];
  List<AdminReview> reviews = [];
  List<AdminUser> users = [];
  String userQuery = ''; // بحث المستخدمين
  List<TrailRequest> requests = []; // مسارات تنتظر الموافقة

  bool isLoading = true;
  Object? lastError; // آخر خطأ في الحفظ (نعرف منه هل السبب النت)
  String? errorMessage;

  // silent = true: نحدّث البيانات بدون ما نخفي الشاشة بدائرة تحميل
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      errorMessage = null;
      notifyListeners();
    }
    try {
      final results = await Future.wait([
        repository.getStats(),
        trailsRepository.getTrails(limit: 100),
        repository.getReviews(),
        repository.getUsers(query: userQuery),
      ]);
      final stats = results[0] as AdminStats;
      trailsCount = stats.trails;
      reviewsCount = stats.reviews;
      usersCount = stats.users;
      trails = (results[1] as TrailsPage).trails;
      reviews = results[2] as List<AdminReview>;
      users = results[3] as List<AdminUser>;
      errorMessage = null;
      // لحالها: لو فشلت ما تعطل باقي اللوحة
      try {
        requests = await repository.getTrailRequests();
      } catch (_) {}
    } catch (_) {
      if (!silent) errorMessage = L10n.tr.adminLoadError;
    }
    isLoading = false;
    notifyListeners();
  }

  // البحث في السيرفر، عشان يشمل كل المستخدمين مو أول 100 بس
  Future<bool> searchUsers(String query) async {
    userQuery = query.trim();
    final sent = userQuery;
    try {
      final result = await repository.getUsers(query: sent);
      if (sent != userQuery) return true; // كتب شي ثاني أثناء الطلب
      users = result;
    } catch (_) {
      return false;
    }
    notifyListeners();
    return true;
  }

  // كل الدوال ترجّع true لو نجحت


   // إضافة مسار جديد (ومعه الصور لو فيه)
  Future<bool> addTrail(
    Map<String, dynamic> data, {
    List<Uint8List> images = const [],
  }) async {
    try {
      final trailId = await repository.addTrail(data);
      if (images.isNotEmpty && trailId != null) {
        await repository.uploadTrailImages(trailId, images);
      }
    } catch (e) {
      lastError = e;
      return false;
    }
    if (!hikerMode) await load(silent: true);
    return true;
  }

  // تعديل مسار موجود (ومعه صور جديدة لو فيه)
  Future<bool> updateTrail(
    Trail trail,
    Map<String, dynamic> data, {
    List<Uint8List> images = const [],
    Map<String, dynamic>? route,
  }) async {
    try {
      await repository.updateTrail(trail.id, data);
      if (route != null) {
        await repository.updateTrailRoute(trail.id, route, data['distance']);
      }
      if (images.isNotEmpty) {
        await repository.uploadTrailImages(trail.id, images);
      }
    } catch (e) {
      lastError = e;
      return false;
    }
    await load(silent: true);
    return true;
  }

  Future<bool> reviewTrail(TrailRequest request, bool approve) async {
    try {
      await repository.reviewTrail(request.trail.id, approve);
    } catch (_) {
      return false;
    }
    requests.remove(request);
    notifyListeners();
    await load(silent: true);
    return true;
  }

  Future<bool> deleteReview(AdminReview review) async {
    try {
      await repository.deleteReview(review.id);
    } catch (_) {
      return false;
    }
    reviews.removeWhere((r) => r.id == review.id);
    if (reviewsCount > 0) reviewsCount--;
    notifyListeners();
    return true;
  }

  Future<bool> toggleSuspend(AdminUser user) async {
    final suspend = !user.isSuspended;
    try {
      await repository.setSuspended(user.id, suspend);
    } catch (_) {
      return false;
    }
    user.isSuspended = suspend;
    notifyListeners();
    return true;
  }

  Future<bool> toggleTrailPermission(AdminUser user) async {
    final allowed = !user.canAddTrails;
    try {
      await repository.setTrailPermission(user.id, allowed);
    } catch (_) {
      return false;
    }
    user.canAddTrails = allowed;
    notifyListeners();
    return true;
  }

  Future<bool> deleteTrail(Trail trail) async {
    try {
      await repository.deleteTrail(trail.id);
    } catch (_) {
      return false;
    }
    trails.removeWhere((t) => t.id == trail.id);
    notifyListeners();
    // تقييمات المسار انحذفت معه، فنجيب الأرقام والقوائم من جديد
    await load(silent: true);
    return true;
  }
}
