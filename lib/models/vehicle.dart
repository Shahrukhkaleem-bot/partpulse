class Vehicle {
  final String vehicleId;
  final String customerId;
  final int makeId;
  final int yearModel;
  final String? trim;
  final String? engine;
  final String? vin;
  final int? variantId;
  final String? fuelType;
  final String? transmission;
  final DateTime createdAt;

  const Vehicle({
    required this.vehicleId,
    required this.customerId,
    required this.makeId,
    required this.yearModel,
    this.trim,
    this.engine,
    this.vin,
    this.variantId,
    this.fuelType,
    this.transmission,
    required this.createdAt,
  });

  String get title => '$yearModel Model';
}
