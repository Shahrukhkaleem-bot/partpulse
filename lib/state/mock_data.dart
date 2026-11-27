import '../models/part_request.dart';
import '../models/bid.dart';

/// Seed data so the dashboards feel alive on first launch.
List<PartRequest> buildMockRequests() {
  final now = DateTime.now();

  final r1 = PartRequest(
    requestId: 'REQ-1001',
    vehicleId: 'VEH-1001',
    customerId: 'CUST-1001',
    categoryId: 1,
    partName: 'Front Brake Pads',
    description: 'OEM quality brake pads for Toyota Camry 2020',
    requestedCondition: 'New',
    urgency: 'Urgent',
    zoneId: 1,
    requestStatus: 'open',
    expiresAt: now.add(const Duration(days: 7)),
    createdAt: now.subtract(const Duration(minutes: 40)),
    bids: [
      Bid(
        id: 'B-1',
        requestId: 'REQ-1001',
        vendorId: 'VENDOR-1',
        price: 18500,
        currency: 'NGN',
        condition: 'New',
        availability: 'In Stock',
        warrantyMonths: 6,
        returnPolicy: '30-day returns',
        status: 'pending',
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
      Bid(
        id: 'B-2',
        requestId: 'REQ-1001',
        vendorId: 'VENDOR-2',
        price: 16200,
        currency: 'NGN',
        condition: 'New',
        availability: 'Ready in Hours',
        warrantyMonths: 3,
        returnPolicy: '14-day returns',
        status: 'pending',
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      Bid(
        id: 'B-3',
        requestId: 'REQ-1001',
        vendorId: 'VENDOR-3',
        price: 19999,
        currency: 'NGN',
        condition: 'New',
        availability: 'In Stock',
        warrantyMonths: 12,
        returnPolicy: '60-day returns',
        status: 'pending',
        createdAt: now.subtract(const Duration(minutes: 20)),
      ),
    ],
  );

  final r2 = PartRequest(
    requestId: 'REQ-1002',
    vehicleId: 'VEH-1002',
    customerId: 'CUST-1001',
    categoryId: 3,
    partName: 'Radiator Assembly',
    description: 'Radiator assembly for Honda Accord 2018 model',
    requestedCondition: 'Any',
    urgency: 'Normal',
    zoneId: 2,
    requestStatus: 'open',
    expiresAt: now.add(const Duration(days: 5)),
    createdAt: now.subtract(const Duration(hours: 5)),
  );

  final r3 = PartRequest(
    requestId: 'REQ-1003',
    vehicleId: 'VEH-1003',
    customerId: 'CUST-1001',
    categoryId: 9,
    partName: 'ECU Module',
    description: 'Engine Control Unit for Mercedes C300 2016',
    requestedCondition: 'Used',
    urgency: 'Sourcing',
    zoneId: 1,
    requestStatus: 'open',
    expiresAt: now.add(const Duration(days: 14)),
    createdAt: now.subtract(const Duration(days: 1, hours: 3)),
  );

  return [r1, r2, r3];
}

/// Extra open requests used to populate the vendor's matching feed.
List<PartRequest> buildVendorFeedRequests() {
  final now = DateTime.now();
  return [
    PartRequest(
      requestId: 'REQ-2001',
      vehicleId: 'VEH-2001',
      customerId: 'CUST-2001',
      categoryId: 9,
      partName: 'Alternator',
      description: 'Alternator for Ford Explorer 2019',
      requestedCondition: 'Reconditioned',
      urgency: 'Urgent',
      zoneId: 1,
      requestStatus: 'open',
      expiresAt: now.add(const Duration(days: 3)),
      createdAt: now.subtract(const Duration(minutes: 12)),
    ),
    PartRequest(
      requestId: 'REQ-2002',
      vehicleId: 'VEH-2002',
      customerId: 'CUST-2002',
      categoryId: 7,
      partName: 'Shock Absorbers (Pair)',
      description: 'Front shock absorbers for Toyota Hilux 2021',
      requestedCondition: 'New',
      urgency: 'Normal',
      zoneId: 3,
      requestStatus: 'open',
      expiresAt: now.add(const Duration(days: 10)),
      createdAt: now.subtract(const Duration(hours: 2)),
    ),
    PartRequest(
      requestId: 'REQ-2003',
      vehicleId: 'VEH-2003',
      customerId: 'CUST-2003',
      categoryId: 11,
      partName: 'Headlight Assembly',
      description: 'LED headlight assembly for Nissan Altima 2017',
      requestedCondition: 'Any',
      urgency: 'Sourcing',
      zoneId: 1,
      requestStatus: 'open',
      expiresAt: now.add(const Duration(days: 21)),
      createdAt: now.subtract(const Duration(hours: 9)),
    ),
  ];
}
