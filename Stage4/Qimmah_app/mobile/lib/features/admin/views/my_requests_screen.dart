import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../data/admin_repository.dart';
import '../models/trail_request.dart';
import 'requests_screen.dart';
import 'widgets/admin_helpers.dart';

// الهايكر يشوف المسارات اللي رفعها وحالتها
class MyRequestsScreen extends StatefulWidget {
  final AdminRepository repository;

  const MyRequestsScreen({super.key, required this.repository});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  late Future<List<TrailRequest>> _requests = widget.repository.getMyRequests();

  Future<void> _reload() async {
    final next = widget.repository.getMyRequests();
    setState(() => _requests = next);
    try {
      await next;
    } catch (_) {
      // الخطأ يطلع في الصفحة
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myRequestsTitle)),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<TrailRequest>>(
          future: _requests,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snapshot.data ?? const <TrailRequest>[];
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (snapshot.hasError)
                  TextButton(
                    onPressed: _reload,
                    child: Text(l10n.trailsLoadMoreRetry(l10n.loadTrailsError)),
                  )
                else if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Center(child: Text(l10n.myRequestsEmpty)),
                  ),
                for (final request in list)
                  RequestCard(
                    trail: request.trail,
                    subtitle: request.trail.region,
                    trailing: _StatusChip(request.status),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'approved' => (context.l10n.statusApproved, AppColors.primary),
      'rejected' => (context.l10n.statusRejected, adminDanger),
      _ => (context.l10n.statusPending, AppColors.hardFg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
