class Bid {
  final String id;
  final String requestId;
  final String vendorId;
  final double price;
  final String currency;
  final String condition;
  final String availability;
  final int warrantyMonths;
  final String? returnPolicy;
  final String status;
  final DateTime createdAt;

  Bid({
    required this.id,
    required this.requestId,
    required this.vendorId,
    required this.price,
    this.currency = 'NGN',
    required this.condition,
    required this.availability,
    required this.warrantyMonths,
    this.returnPolicy,
    required this.status,
    required this.createdAt,
  });
}
