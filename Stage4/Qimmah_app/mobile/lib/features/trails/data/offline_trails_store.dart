import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trail.dart';

// المسارات المحمّلة على الجهاز عشان تنفتح بدون نت
// مفتاحها غير مفتاح كاش الـ API، فما تنمسح مع clearCache
class OfflineTrailsStore {
  OfflineTrailsStore._();

  static const String _key = 'offline_trails';
  static SharedPreferences? _prefs;

  // الشاشات تسمع هذي وتتحدّث لما نحمّل أو نحذف
  static final ValueNotifier<List<Trail>> trails = ValueNotifier(const []);

  // تنادى مرة وحدة في main()
  static Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      trails.value = (_prefs!.getStringList(_key) ?? const [])
          .map((raw) => Trail.fromJson(jsonDecode(raw)))
          .toList();
    } catch (_) {
      // بيانات تالفة: نبدأ بقائمة فاضية
    }
  }

  static bool isDownloaded(int id) => trails.value.any((t) => t.id == id);

  static Future<bool> save(Trail trail) =>
      _write([...trails.value.where((t) => t.id != trail.id), trail]);

  static Future<bool> remove(int id) =>
      _write(trails.value.where((t) => t.id != id).toList());

  static Future<bool> _write(List<Trail> list) async {
    final prefs = _prefs;
    if (prefs == null) return false;
    final ok = await prefs.setStringList(
      _key,
      list.map((t) => jsonEncode(_toJson(t))).toList(),
    );
    if (ok) trails.value = list;
    return ok;
  }

  // نفس الشكل اللي يقراه Trail.fromJson
  static Map<String, dynamic> _toJson(Trail t) => {
        'id': t.id,
        'name_ar': t.nameAr,
        'name_en': t.nameEn,
        'region_ar': t.regionAr,
        'region_en': t.regionEn,
        'difficulty': t.difficulty,
        'distance': t.distance,
        'estimated_duration_ar': t.durationAr,
        'estimated_duration_en': t.durationEn,
        'average_rating': t.averageRating,
        'is_certified': t.isCertified,
        'map_url': t.mapUrl,
        'added_by': t.addedBy,
        'cover_image': t.coverImage,
        'description_ar': t.descriptionAr,
        'description_en': t.descriptionEn,
        'images': t.images,
        'start_point': {'lat': t.startLat, 'lng': t.startLng},
        'safety_tips_ar': t.tipsAr.join('\n'),
        'safety_tips_en': t.tipsEn.join('\n'),
        'route_coordinates': {
          'type': 'FeatureCollection',
          'features': [
            {
              'geometry': {
                'type': 'LineString',
                // GeoJSON ترتيبه [lng, lat]
                'coordinates': [
                  for (final p in t.routePoints) [p.longitude, p.latitude],
                ],
              },
            },
          ],
        },
      };
}
