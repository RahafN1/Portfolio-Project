import 'package:flutter/material.dart';

import 'app.dart';
import 'core/locale/locale_viewmodel.dart';
import 'core/widgets/collapsible_section.dart';
import 'features/trails/data/offline_trails_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // نقرأ اللغة المحفوظة قبل أول شاشة
  final localeViewModel = LocaleViewModel();
  await localeViewModel.load();

  // نقرأ الأقسام المسفوطة
  await CollapsibleSection.load();
  // المسارات المحمّلة للاستخدام بدون نت
  await OfflineTrailsStore.load();
  runApp(QimmahApp(localeViewModel: localeViewModel));
}
