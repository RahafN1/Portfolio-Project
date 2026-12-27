// يرفع المسارات المحفوظة لما يرجع الإنترنت
import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/network/api_exception.dart';
import '../data/admin_repository.dart';
import 'route_store.dart';

// خطأ نت أو سيرفر مؤقت؟ (نعيد المحاولة بعدين)
bool isTemporaryError(Object e) =>
    e is! ApiException ||
    e.statusCode == 401 ||
    e.statusCode == 408 ||
    e.statusCode == 429 ||
    e.statusCode >= 500;

class RouteSyncService extends ChangeNotifier with WidgetsBindingObserver {
  final RouteStore store;
  final AdminRepository repository;
  final bool Function() isAdmin;

  RouteSyncService({
    required this.store,
    required this.repository,
    required this.isAdmin,
  });

  List<PendingUpload> pending = [];
  bool isSyncing = false;
  Timer? _timer;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    // ما نحتاج مكتبة لفحص النت: نجرّب كل 30 ثانية طالما فيه شي ينتظر
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (pending.isNotEmpty) sync();
    });
    sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) sync();
  }

  Future<void> refresh() async {
    pending = await store.pending();
    notifyListeners();
  }

  Future<void> enqueue(PendingUpload item) async {
    await store.put(item);
    await refresh();
  }

  Future<void> remove(String id) async {
    await store.remove(id);
    await refresh();
  }

  Future<void> sync() async {
    if (isSyncing) return;
    isSyncing = true;
    try {
      pending = await store.pending();
      if (!isAdmin()) return;
      notifyListeners();
      for (final item in List.of(pending)) {
        if (item.error != null) continue;
        try {
          await _upload(item);
          await store.remove(item.id);
        } catch (e) {
          if (isTemporaryError(e)) break;
          item.error = (e as ApiException).message;
          await store.put(item);
        }
      }
      pending = await store.pending();
    } catch (e) {
      debugPrint('Route sync failed: $e');
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _upload(PendingUpload item) async {
    final trailId = item.trailId;
    if (trailId == null) {
      // السيرفر ما يكرر المسار لو وصله نفس الاسم ونفس الخط
      await repository.addTrail({...item.data, 'route_coordinates': item.route});
    } else {
      await repository.updateTrail(trailId, item.data);
      await repository.updateTrailRoute(
          trailId, item.route, item.data['distance']);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
