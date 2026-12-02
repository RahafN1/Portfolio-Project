import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';

enum DistanceUnit { km, mi }

/// وحدة المسافة (كيلومتر / ميل). تنحفظ في الجهاز. الافتراضي كيلومتر.
/// الباك إند يخزّن بالكيلومتر دايماً، والتحويل هنا وقت العرض بس.
class UnitsViewModel extends ChangeNotifier {
  static const String _prefsKey = 'distance_unit';
  static const double _metersPerMile = 1609.344;
  static const double _feetPerMeter = 3.28084;

  DistanceUnit _unit = DistanceUnit.km;

  DistanceUnit get unit => _unit;
  bool get isMiles => _unit == DistanceUnit.mi;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_prefsKey) == 'mi') {
        _unit = DistanceUnit.mi;
        notifyListeners();
      }
    } catch (_) {
      // لو فشلت القراءة نكمل بالكيلومتر
    }
  }

  Future<void> setUnit(DistanceUnit unit) async {
    if (unit == _unit) return;
    _unit = unit;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, unit.name);
    } catch (_) {
      // الحفظ ما نجح: الوحدة تشتغل بس ما تنحفظ
    }
  }

  // 3.40 تصير 3.4، و9.00 تصير 9
  String _trim(double v, [int digits = 2]) =>
      v.toStringAsFixed(digits).replaceFirst(RegExp(r'\.?0+$'), '');

  double _convert(double km) => isMiles ? km * 1000 / _metersPerMile : km;

  /// الرقم فقط بدون وحدة (للإحصائيات)
  String number(double km) => _trim(_convert(km), 1);

  /// "5.47 كم" أو "3.4 ميل"
  String format(AppLocalizations l10n, double km) =>
      '${_trim(_convert(km))} ${isMiles ? l10n.unitMiShort : l10n.unitKmShort}';

  /// للمسافات القصيرة (المتبقي في المسار): متر/قدم، وبعدها كم/ميل
  String formatMeters(AppLocalizations l10n, double meters) {
    if (isMiles) {
      final feet = meters * _feetPerMeter;
      if (feet < 1000) return l10n.mapDistanceFeet(feet.round());
      return '${(meters / _metersPerMile).toStringAsFixed(1)} ${l10n.unitMiShort}';
    }
    if (meters < 1000) return l10n.mapDistanceMeters(meters.round());
    return '${(meters / 1000).toStringAsFixed(1)} ${l10n.unitKmShort}';
  }
}
