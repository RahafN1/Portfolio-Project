import 'package:flutter/material.dart';

import '../data/trails_repository.dart';
import '../models/trail.dart';
import '../../../l10n/l10n.dart';

// صفحة التفاصيل: نبدأ ببيانات القائمة وبعدين نجيب التفاصيل الكاملة
class TrailDetailsViewModel extends ChangeNotifier {
  final TrailsRepository repository;

  Trail trail;
  bool isLoading = true; // نبدأ بتحميل لأن load() تنطلب مباشرة
  String? errorMessage;

  TrailDetailsViewModel(this.repository, this.trail);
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

  Future<void> load() async {
    try {
      final fresh = await repository.getTrail(trail.id);
      // شارة "معتمد" تجي من القائمة، فنحافظ عليها
      trail = fresh.copyWith(isCertified: trail.isCertified);
      errorMessage = null;
    } catch (_) {
      errorMessage = L10n.tr.trailsDetailsLoadError;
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
}
