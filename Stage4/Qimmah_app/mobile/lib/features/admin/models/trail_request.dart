import '../../trails/models/trail.dart';

// مسار أرسله هايكر، مع حالته
class TrailRequest {
  final Trail trail;
  final String status; // pending أو approved أو rejected
  final String? creatorName; // يجي للأدمن بس

  TrailRequest({required this.trail, required this.status, this.creatorName});

  factory TrailRequest.fromJson(Map<String, dynamic> json) => TrailRequest(
    trail: Trail.fromJson(json),
    status: json['status'] ?? 'pending',
    creatorName: json['creator_name'],
  );
}
