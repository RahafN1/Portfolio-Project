import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';

// الرياض، لو ما عندنا أي نقطة
const LatLng defaultMapCenter = LatLng(24.7136, 46.6753);

TileLayer routeTiles() => TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.qimmah.app',
    );

// خط المسار
PolylineLayer routeLine(List<LatLng> points) => PolylineLayer(
      polylines: [
        if (points.length > 1)
          Polyline(
              points: List.of(points),
              strokeWidth: 5,
              color: AppColors.primary),
      ],
    );

// علامة البداية (خضراء) والنهاية (برتقالية)
List<Marker> endMarkers(List<LatLng> points) => [
      if (points.isNotEmpty)
        _pin(points.first, Icons.play_arrow, AppColors.primary),
      if (points.length > 1) _pin(points.last, Icons.flag, AppColors.accent),
    ];

Marker _pin(LatLng point, IconData icon, Color color) => Marker(
      point: point,
      width: 30,
      height: 30,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    );

const Widget osmAttribution = SimpleAttributionWidget(
  source: Text('OpenStreetMap contributors'),
);

// رقم مع عنوان صغير
class RouteStat extends StatelessWidget {
  final String label;
  final String value;

  const RouteStat({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              textDirection: TextDirection.ltr,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label,
              style: TextStyle(fontSize: 12, color: AppColors.muted(context))),
        ],
      ),
    );
  }
}
