// قسم الإحداثيات داخل نموذج إضافة/تعديل المسار
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../route_math.dart';
import '../route_store.dart';
import '../route_sync_service.dart';
import 'route_record_screen.dart';
import 'route_review_screen.dart';

class RouteSection extends StatefulWidget {
  final List<LatLng> points;
  final String source;
  final void Function(List<LatLng> points, String source) onApproved;

  const RouteSection({
    super.key,
    required this.points,
    required this.source,
    required this.onApproved,
  });

  @override
  State<RouteSection> createState() => _RouteSectionState();
}

class _RouteSectionState extends State<RouteSection> {
  late final RouteStore _store = context.read<RouteSyncService>().store;
  RouteDraft? _draft;

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final draft = await _store.loadDraft();
    if (mounted) setState(() => _draft = draft);
  }

  Future<void> _open(Widget screen) async {
    final result = await Navigator.push<RouteReviewResult>(
        context, MaterialPageRoute(builder: (_) => screen));
    if (!mounted) return;
    if (result != null && result.redo) {
      await _store.clearDraft();
      if (!mounted) return;
      await _open(result.source == 'gps'
          ? RouteRecordScreen(store: _store)
          : _editor(const [], 'manual', editing: true));
      return;
    }
    if (result != null) widget.onApproved(result.points, result.source);
    await _loadDraft();
  }

  Widget _editor(List<LatLng> points, String source,
          {bool editing = false, Duration? duration}) =>
      RouteReviewScreen(
        initialPoints: points,
        source: source,
        store: _store,
        startEditing: editing,
        duration: duration,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final points = widget.points;
    final draft = _draft;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.routeSectionTitle,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            points.length < 2
                ? l10n.routeNone
                : l10n.routeSummary(
                    routeKm(points).toStringAsFixed(2), points.length),
            style: TextStyle(color: AppColors.muted(context)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _open(RouteRecordScreen(store: _store)),
                  icon: const Icon(Icons.gps_fixed, size: 18),
                  label: Text(l10n.routeRecordGps),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _open(_editor(
                      points, points.isEmpty ? 'manual' : widget.source,
                      editing: true)),
                  icon: const Icon(Icons.draw_outlined, size: 18),
                  label: Text(l10n.routeDraw),
                ),
              ),
            ],
          ),
          if (points.length > 1)
            TextButton(
              onPressed: () => _open(_editor(points, widget.source)),
              child: Text(l10n.routePreviewTitle),
            ),
          // مسار محفوظ على الجهاز وما انرفع
          if (draft != null && draft.points.length > 1)
            TextButton.icon(
              onPressed: () => _open(_editor(draft.points, draft.source,
                  duration: draft.source == 'gps' ? draft.elapsed : null)),
              icon: const Icon(Icons.history),
              label: Text(l10n.routeUseDraft(draft.points.length)),
            ),
        ],
      ),
    );
  }
}
