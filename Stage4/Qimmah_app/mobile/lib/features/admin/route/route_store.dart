// الحفظ على الجهاز: التسجيل الحالي (المسودة) + قائمة انتظار الرفع
import 'dart:convert';
import 'dart:io';

import 'package:latlong2/latlong.dart';

class RouteDraft {
  final String source; // gps أو manual
  final List<LatLng> points;
  final Duration elapsed;

  const RouteDraft({
    required this.source,
    required this.points,
    this.elapsed = Duration.zero,
  });
}

// مسار ينتظر الإنترنت عشان ينرفع
class PendingUpload {
  final String id;
  final int? trailId; // null = مسار جديد
  final Map<String, dynamic> data; // بيانات النموذج
  final Map<String, dynamic> route; // GeoJSON
  String? error; // السيرفر رفضه (ما نعيد المحاولة لحالنا)

  PendingUpload({
    required this.id,
    required this.trailId,
    required this.data,
    required this.route,
    this.error,
  });

  factory PendingUpload.fromJson(Map<String, dynamic> json) => PendingUpload(
        id: json['id'],
        trailId: json['trailId'],
        data: Map<String, dynamic>.from(json['data']),
        route: Map<String, dynamic>.from(json['route']),
        error: json['error'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'trailId': trailId,
        'data': data,
        'route': route,
        'error': error,
      };
}

class RouteStore {
  final Future<Directory> Function() directory;

  RouteStore(this.directory);

  // كل عمليات الملفات ورا بعض، عشان ما تتداخل
  Future<void> _last = Future.value();

  Future<T> _locked<T>(Future<T> Function() action) {
    final result = _last.then((_) => action());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<File> _file(String name) async =>
      File('${(await directory()).path}/$name');

  // نكتب بملف مؤقت ثم نبدله، عشان لو انقفل التطبيق بالنص ما يخرب القديم
  Future<void> _replace(String name, String text) async {
    final file = await _file(name);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(text, flush: true);
    await temp.rename(file.path);
  }

  String _line(LatLng p, Duration elapsed) =>
      '${jsonEncode([p.latitude, p.longitude, elapsed.inMilliseconds])}\n';

  // ---------- المسودة: سطر لكل نقطة ----------
  Future<void> saveDraft(RouteDraft draft) => _locked(() async {
        final text = StringBuffer('${jsonEncode({'source': draft.source})}\n');
        for (final p in draft.points) {
          text.write(_line(p, draft.elapsed));
        }
        await _replace('route_draft.jsonl', text.toString());
      });

  // إضافة نقطة وحدة أثناء التسجيل (أسرع من كتابة الملف كله)
  Future<void> appendPoint(LatLng point, Duration elapsed) =>
      _locked(() async {
        final file = await _file('route_draft.jsonl');
        await file.writeAsString(_line(point, elapsed),
            mode: FileMode.append, flush: true);
      });

  Future<RouteDraft?> loadDraft() => _locked(() async {
        final file = await _file('route_draft.jsonl');
        if (!await file.exists()) return null;
        final lines = await file.readAsLines();
        String source = 'gps';
        var elapsed = Duration.zero;
        final points = <LatLng>[];
        for (final line in lines) {
          try {
            final value = jsonDecode(line);
            if (value is Map) {
              source = value['source'] ?? source;
            } else {
              points.add(LatLng(
                  (value[0] as num).toDouble(), (value[1] as num).toDouble()));
              elapsed = Duration(milliseconds: (value[2] as num).toInt());
            }
          } catch (_) {
            // آخر سطر ممكن يكون ناقص لو انقفل التطبيق أثناء الكتابة
          }
        }
        if (points.isEmpty) return null;
        return RouteDraft(source: source, points: points, elapsed: elapsed);
      });

  Future<void> clearDraft() => _locked(() async {
        final file = await _file('route_draft.jsonl');
        if (await file.exists()) await file.delete();
      });

  // ---------- قائمة الانتظار ----------
  Future<List<PendingUpload>> _readQueue() async {
    final file = await _file('route_queue.json');
    if (!await file.exists()) return [];
    final list = jsonDecode(await file.readAsString()) as List;
    return [
      for (final item in list)
        PendingUpload.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<void> _writeQueue(List<PendingUpload> queue) => _replace(
      'route_queue.json', jsonEncode([for (final i in queue) i.toJson()]));

  Future<List<PendingUpload>> pending() => _locked(_readQueue);

  // نفس المسار (نفس id) يتبدل ولا يتكرر
  Future<void> put(PendingUpload item) => _locked(() async {
        final queue = await _readQueue();
        queue.removeWhere((i) =>
            i.id == item.id ||
            (item.trailId != null && i.trailId == item.trailId));
        queue.add(item);
        await _writeQueue(queue);
      });

  Future<void> remove(String id) => _locked(() async {
        final queue = await _readQueue();
        queue.removeWhere((i) => i.id == id);
        await _writeQueue(queue);
      });
}
