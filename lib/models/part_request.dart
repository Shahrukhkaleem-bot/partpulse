import 'bid.dart';

class PartRequest {
  final String requestId;
  final String vehicleId;
  final String customerId;
  final int categoryId;
  final String partName;
  final String description;
  final String requestedCondition;
  final String urgency;
  final int zoneId;
  final String requestStatus;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final List<Bid> bids;

  PartRequest({
    required this.requestId,
    required this.vehicleId,
    required this.customerId,
    required this.categoryId,
    required this.partName,
    required this.description,
    required this.requestedCondition,
    required this.urgency,
    required this.zoneId,
    required this.requestStatus,
    this.expiresAt,
    required this.createdAt,
    List<Bid>? bids,
  }) : bids = bids ?? [];

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
