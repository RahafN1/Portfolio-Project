// شاشة التسجيل المباشر بالـ GPS
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../views/widgets/admin_helpers.dart';
import '../route_math.dart';
import '../route_recorder.dart';
import '../route_store.dart';
import 'route_map.dart';
import 'route_review_screen.dart';

class RouteRecordScreen extends StatefulWidget {
  final RouteStore store;

  const RouteRecordScreen({super.key, required this.store});

  @override
  State<RouteRecordScreen> createState() => _RouteRecordScreenState();
}

class _RouteRecordScreenState extends State<RouteRecordScreen> {
  late final RouteRecorder _recorder = RouteRecorder(widget.store);
  final _map = MapController();
  bool _mapReady = false;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _recorder.addListener(_follow);
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerDraft());
  }

  // فيه تسجيل محفوظ؟ نكمله أو نحذفه
  Future<void> _offerDraft() async {
    final draft = await widget.store.loadDraft();
    if (draft == null || draft.source != 'gps' || !mounted) return;
    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.routeDraftTitle),
        content: Text(ctx.l10n.routeDraftMessage(draft.points.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.routeDiscard),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.routeContinue),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (resume == true) {
      _recorder.restore(draft);
    } else {
      await widget.store.clearDraft();
    }
  }

  // الخريطة تمشي مع الأدمن
  void _follow() {
    final here = _recorder.currentPosition;
    if (_mapReady && here != null) _map.move(here, _map.camera.zoom);
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    final problem = await _recorder.start();
    _starting = false;
    if (problem == null || !mounted) return;
    showAdminToast(
      context,
      problem == RecorderProblem.gpsOff
          ? context.l10n.routeGpsOff
          : context.l10n.routeNoPermission,
    );
  }

  Future<void> _finish() async {
    await _recorder.finish();
    if (!mounted) return;
    if (_recorder.points.length < 2) {
      showAdminToast(context, context.l10n.routeTooShort);
      return;
    }
    await _review();
  }

  Future<void> _review() async {
    final result = await Navigator.push<RouteReviewResult>(
      context,
      MaterialPageRoute(
        builder: (_) => RouteReviewScreen(
          initialPoints: _recorder.points,
          source: 'gps',
          duration: _recorder.elapsed,
          store: widget.store,
        ),
      ),
    );
    if (!mounted) return;
    if (result == null) {
      // رجع بدون اعتماد: نقرأ تعديلاته ونخليها موقوفة
      final draft = await widget.store.loadDraft();
      if (draft != null && mounted) _recorder.restore(draft);
    } else if (result.redo) {
      await widget.store.clearDraft();
      _recorder.reset();
    } else {
      Navigator.pop(context, result);
    }
  }

  // ما نطلع وهو يسجل بالغلط
  Future<void> _onBack() async {
    if (_recorder.status == RecorderStatus.recording) {
      final ok = await showConfirmDialog(
        context,
        title: context.l10n.routeLeaveTitle,
        message: context.l10n.routeLeaveMessage,
        confirmText: context.l10n.routeLeave,
      );
      if (!ok) return;
      await _recorder.pause();
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _recorder.removeListener(_follow);
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.routeRecordTitle),
          leading: BackButton(onPressed: _onBack),
        ),
        body: ListenableBuilder(
          listenable: _recorder,
          builder: (context, _) {
            final points = _recorder.points;
            final here = _recorder.currentPosition;
            return Column(
              children: [
                if (_recorder.weakSignal)
                  Container(
                    width: double.infinity,
                    color: AppColors.hardBg,
                    padding: const EdgeInsets.all(8),
                    child: Text(l10n.routeWeakSignal,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.hardFg)),
                  ),
                Expanded(
                  child: FlutterMap(
                    mapController: _map,
                    options: MapOptions(
                      initialCenter:
                          points.isEmpty ? defaultMapCenter : points.last,
                      initialZoom: 17,
                      onMapReady: () => _mapReady = true,
                    ),
                    children: [
                      routeTiles(),
                      routeLine(points),
                      MarkerLayer(markers: [
                        ...endMarkers(points),
                        if (here != null)
                          Marker(
                            point: here,
                            width: 20,
                            height: 20,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 3),
                              ),
                            ),
                          ),
                      ]),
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
                        Row(children: [
                          RouteStat(
                              label: l10n.routeDistance,
                              value:
                                  (_recorder.meters / 1000).toStringAsFixed(2)),
                          RouteStat(
                              label: l10n.routeDuration,
                              value: formatDuration(_recorder.elapsed)),
                          RouteStat(
                              label: l10n.routePoints,
                              value: '${points.length}'),
                        ]),
                        const SizedBox(height: 12),
                        _buttons(),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buttons() {
    final l10n = context.l10n;
    final style = FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      minimumSize: const Size.fromHeight(48),
    );
    if (_recorder.status == RecorderStatus.idle) {
      return FilledButton.icon(
        style: style,
        onPressed: _start,
        icon: const Icon(Icons.fiber_manual_record),
        label: Text(l10n.routeStart),
      );
    }
    final recording = _recorder.status == RecorderStatus.recording;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style:
                OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: recording ? _recorder.pause : _start,
            icon: Icon(recording ? Icons.pause : Icons.play_arrow),
            label: Text(recording ? l10n.routePause : l10n.routeResume),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            style: style,
            onPressed: _finish,
            icon: const Icon(Icons.stop),
            label: Text(l10n.routeFinish),
          ),
        ),
      ],
    );
  }
}
