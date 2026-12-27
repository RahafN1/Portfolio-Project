// معاينة المسار وتعديله (نفس الشاشة للـ GPS والرسم اليدوي)
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../views/widgets/admin_helpers.dart';
import '../route_math.dart';
import '../route_store.dart';
import 'route_map.dart';

class RouteReviewResult {
  final List<LatLng> points;
  final String source;
  final bool redo; // يبي يعيد التسجيل أو الرسم

  const RouteReviewResult(this.points, this.source, {this.redo = false});
}

class RouteReviewScreen extends StatefulWidget {
  final List<LatLng> initialPoints;
  final String source; // gps أو manual
  final Duration? duration; // مدة التسجيل (GPS بس)
  final bool startEditing;
  final RouteStore store;

  const RouteReviewScreen({
    super.key,
    required this.initialPoints,
    required this.source,
    required this.store,
    this.duration,
    this.startEditing = false,
  });

  @override
  State<RouteReviewScreen> createState() => _RouteReviewScreenState();
}

class _RouteReviewScreenState extends State<RouteReviewScreen> {
  // أكثر من كذا نقطة ظاهرة = لازم تكبّر الخريطة عشان تعدل
  static const _maxHandles = 250;

  final _map = MapController();
  late List<LatLng> _points = List.of(widget.initialPoints);
  final List<List<LatLng>> _history = []; // للتراجع
  late bool _editing = widget.startEditing;
  int? _selected;
  LatLngBounds? _visible;

  void _change(List<LatLng> next) {
    setState(() {
      _history.add(_points);
      if (_history.length > 100) _history.removeAt(0);
      _points = next;
    });
    _persist();
  }

  // نحفظ كل تعديل على الجهاز عشان ما يضيع
  void _persist() {
    unawaited(widget.store.saveDraft(RouteDraft(
      source: widget.source,
      points: _points,
      elapsed: widget.duration ?? Duration.zero,
    )));
  }

  void _onTap(LatLng tapped) {
    if (!_editing) return;
    final point = roundPoint(tapped.latitude, tapped.longitude);
    final selected = _selected;
    if (selected == null) {
      _change([..._points, point]);
    } else {
      // فيه نقطة محددة: ننقلها للمكان الجديد
      _change([..._points]..[selected] = point);
      _selected = null;
    }
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      _points = _history.removeLast();
      _selected = null;
    });
    _persist();
  }

  // تحذف النقطة المحددة، وإذا ما فيه فآخر نقطة
  void _delete() {
    if (_points.isEmpty) return;
    final index = _selected ?? _points.length - 1;
    _selected = null;
    _change([..._points]..removeAt(index));
  }

  Future<void> _clear() async {
    final ok = await showConfirmDialog(
      context,
      title: context.l10n.routeClearTitle,
      message: context.l10n.routeClearMessage,
      confirmText: context.l10n.routeClear,
    );
    if (!ok || !mounted) return;
    _selected = null;
    _change([]);
  }

  void _close({bool redo = false}) => Navigator.pop(
      context, RouteReviewResult(_points, widget.source, redo: redo));

  Future<void> _redo() async {
    final ok = await showConfirmDialog(
      context,
      title: context.l10n.routeRedoTitle,
      message: context.l10n.routeRedoMessage,
      confirmText: context.l10n.routeRedo,
    );
    if (ok && mounted) _close(redo: true);
  }

  List<Marker> _handles() {
    if (!_editing) return const [];
    final bounds = _visible;
    final indexes = <int>[
      for (var i = 0; i < _points.length; i++)
        if (bounds == null || bounds.contains(_points[i])) i,
    ];
    if (indexes.length > _maxHandles) return const [];
    return [
      for (final i in indexes)
        Marker(
          point: _points[i],
          width: 28,
          height: 28,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () =>
                setState(() => _selected = _selected == i ? null : i),
            child: Center(
              child: Container(
                width: _selected == i ? 22 : 12,
                height: _selected == i ? 22 : 12,
                decoration: BoxDecoration(
                  color: _selected == i ? AppColors.accent : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
              ),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final handles = _handles();
    final tooMany = _editing && _points.isNotEmpty && handles.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title:
            Text(_editing ? l10n.routeEditTitle : l10n.routePreviewTitle),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: Column(
        children: [
          if (_editing)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                tooMany
                    ? l10n.routeZoomToEdit
                    : _selected == null
                        ? l10n.routeTapToAdd
                        : l10n.routeTapToMove,
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter:
                    _points.isEmpty ? defaultMapCenter : _points.first,
                initialZoom: _points.isEmpty ? 11 : 16,
                initialCameraFit: _points.length < 2
                    ? null
                    : CameraFit.coordinates(
                        coordinates: _points,
                        padding: const EdgeInsets.all(40),
                        maxZoom: 18,
                      ),
                onTap: (_, point) => _onTap(point),
                onMapEvent: (event) {
                  if (_editing && event is MapEventMoveEnd) {
                    setState(() => _visible = event.camera.visibleBounds);
                  }
                },
              ),
              children: [
                routeTiles(),
                routeLine(_points),
                MarkerLayer(markers: [...endMarkers(_points), ...handles]),
                osmAttribution,
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      RouteStat(
                          label: l10n.routeDistance,
                          value: (routeLengthMeters(_points) / 1000)
                              .toStringAsFixed(2)),
                      RouteStat(
                          label: l10n.routePoints,
                          value: '${_points.length}'),
                      RouteStat(
                          label: l10n.routeSource,
                          value: widget.source == 'gps'
                              ? 'GPS'
                              : l10n.routeManual),
                      if (widget.duration != null)
                        RouteStat(
                            label: l10n.routeDuration,
                            value: formatDuration(widget.duration!)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_editing) _editButtons() else _reviewButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editButtons() {
    final l10n = context.l10n;
    return Row(
      children: [
        IconButton.outlined(
          tooltip: l10n.routeUndo,
          onPressed: _history.isEmpty ? null : _undo,
          icon: const Icon(Icons.undo),
        ),
        IconButton.outlined(
          tooltip: l10n.routeDeletePoint,
          onPressed: _points.isEmpty ? null : _delete,
          icon: const Icon(Icons.backspace_outlined),
        ),
        IconButton.outlined(
          tooltip: l10n.routeClear,
          onPressed: _points.isEmpty ? null : _clear,
          icon: const Icon(Icons.delete_sweep_outlined),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: _points.length < 2
                ? null
                : () => setState(() {
                      _editing = false;
                      _selected = null;
                    }),
            child: Text(l10n.routeDone),
          ),
        ),
      ],
    );
  }

  Widget _reviewButtons() {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => setState(() {
              _editing = true;
              _visible = _map.camera.visibleBounds;
            }),
            child: Text(l10n.routeEdit),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton(onPressed: _redo, child: Text(l10n.routeRedo)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: _points.length < 2 ? null : _close,
            child: Text(l10n.routeApprove),
          ),
        ),
      ],
    );
  }
}
