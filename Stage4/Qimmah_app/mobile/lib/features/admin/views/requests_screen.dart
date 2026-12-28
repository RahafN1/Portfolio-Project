import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/storage/image_cache.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../trails/models/trail.dart';
import '../../trails/views/widgets/photo_viewer.dart';
import '../models/trail_request.dart';
import '../route/views/route_map.dart';
import '../viewmodels/admin_viewmodel.dart';
import 'widgets/admin_helpers.dart';

String difficultyLabel(BuildContext context, String value) => switch (value) {
  'easy' => context.l10n.difficultyEasy,
  'hard' => context.l10n.difficultyHard,
  _ => context.l10n.difficultyModerate,
};

// كرت مسار مرسل (يستخدمه الأدمن والهايكر)
class RequestCard extends StatelessWidget {
  final Trail trail;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const RequestCard({
    super.key,
    required this.trail,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.primaryLight,
      child: Icon(Icons.terrain, color: AppColors.disabled),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 56,
            height: 56,
            child: trail.coverImage == null
                ? placeholder
                : CachedNetworkImage(
                    imageUrl: trail.coverImage!,
                    fit: BoxFit.cover,
                    memCacheWidth: 200,
                    cacheManager: AppImageCache.instance,
                    errorWidget: (_, __, ___) => placeholder,
                  ),
          ),
        ),
        title: Text(
          trail.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: trailing,
      ),
    );
  }
}

// تبويب الطلبات في لوحة التحكم
class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();

    return RefreshIndicator(
      onRefresh: () => vm.load(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          if (vm.requests.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 60),
              child: Center(child: Text(context.l10n.adminNoRequests)),
            ),
          for (final request in vm.requests)
            RequestCard(
              trail: request.trail,
              subtitle:
                  '${request.trail.region} · ${request.creatorName ?? ''}',
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: vm,
                    child: _RequestDetails(request: request),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// تفاصيل الطلب: يشوف كل شي قبل ما يوافق
class _RequestDetails extends StatefulWidget {
  final TrailRequest request;

  const _RequestDetails({required this.request});

  @override
  State<_RequestDetails> createState() => _RequestDetailsState();
}

class _RequestDetailsState extends State<_RequestDetails> {
  bool _saving = false;

  Future<void> _review(bool approve) async {
    final l10n = context.l10n;
    if (!approve) {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.adminRejectTitle,
        message: l10n.adminRejectMessage,
        confirmText: l10n.adminReject,
      );
      if (!confirmed || !mounted) return;
    }
    setState(() => _saving = true);
    final ok = await context.read<AdminViewModel>().reviewTrail(
      widget.request,
      approve,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    showAdminToast(
      context,
      !ok
          ? l10n.adminGenericError
          : approve
          ? l10n.adminTrailPublished
          : l10n.adminRequestRejected,
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trail = widget.request.trail;
    final points = trail.routePoints;
    const heading = TextStyle(fontWeight: FontWeight.bold, fontSize: 15);

    return Scaffold(
      appBar: AppBar(title: Text(trail.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (trail.images.isNotEmpty)
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: trail.images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => showPhotoViewer(context, trail.images, i),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: CachedNetworkImage(
                      imageUrl: trail.images[i],
                      width: 160,
                      fit: BoxFit.cover,
                      memCacheWidth: 500,
                      cacheManager: AppImageCache.instance,
                    ),
                  ),
                ),
              ),
            )
          else
            Text(
              l10n.adminNoPhotos,
              style: const TextStyle(color: adminDanger),
            ),
          const SizedBox(height: 16),
          Text('${trail.nameAr}\n${trail.nameEn}', style: heading),
          const SizedBox(height: 8),
          Text(
            '${trail.region} · ${difficultyLabel(context, trail.difficulty)}'
            ' · ${trail.distanceText} km · ${trail.estimatedDuration}',
          ),
          if (widget.request.creatorName != null)
            Text(l10n.trailsAddedBy(widget.request.creatorName!)),
          const SizedBox(height: 16),
          if (points.length > 1)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 240,
                child: FlutterMap(
                  options: MapOptions(
                    initialCameraFit: CameraFit.coordinates(
                      coordinates: points,
                      padding: const EdgeInsets.all(32),
                      maxZoom: 16,
                    ),
                  ),
                  children: [
                    routeTiles(),
                    routeLine(points),
                    MarkerLayer(markers: endMarkers(points)),
                    osmAttribution,
                  ],
                ),
              ),
            ),
          if (trail.mapUrl != null)
            TextButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(trail.mapUrl!),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.adminMapLink),
            ),
          const SizedBox(height: 8),
          Text(l10n.adminTrailAbout, style: heading),
          Text(trail.descriptionAr, textDirection: TextDirection.rtl),
          const SizedBox(height: 16),
          Text(l10n.descriptionEnLabel, style: heading),
          Text(trail.descriptionEn, textDirection: TextDirection.ltr),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: adminDanger,
                  ),
                  onPressed: _saving ? null : () => _review(false),
                  child: Text(l10n.adminReject),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _saving ? null : () => _review(true),
                  child: Text(l10n.adminApprove),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
