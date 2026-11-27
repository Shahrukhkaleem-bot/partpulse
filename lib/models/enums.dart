import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum UserRole { customer, vendor }

enum Urgency { urgent, normal, sourcing }

extension UrgencyX on Urgency {
  String get label => switch (this) {
        Urgency.urgent => 'Urgent',
        Urgency.normal => 'Normal',
        Urgency.sourcing => 'Sourcing',
      };

  IconData get icon => switch (this) {
        Urgency.urgent => Icons.bolt_rounded,
        Urgency.normal => Icons.schedule_rounded,
        Urgency.sourcing => Icons.travel_explore_rounded,
      };

  Color get color => switch (this) {
        Urgency.urgent => AppColors.red,
        Urgency.normal => AppColors.yellow,
        Urgency.sourcing => AppColors.blue,
      };

  Color get bg => switch (this) {
        Urgency.urgent => AppColors.redBg,
        Urgency.normal => AppColors.yellowBg,
        Urgency.sourcing => AppColors.blueBg,
      };
}

enum PartCondition { newPart, used, reconditioned, any }

extension PartConditionX on PartCondition {
  String get label => switch (this) {
        PartCondition.newPart => 'New',
        PartCondition.used => 'Used',
        PartCondition.reconditioned => 'Reconditioned',
        PartCondition.any => 'Any',
      };
}

enum RequestStatus { open, matched, closed }

enum BusinessType { retail, online, workshop, importer, salvage }

extension BusinessTypeX on BusinessType {
  String get label => switch (this) {
        BusinessType.retail => 'Retail Shop',
        BusinessType.online => 'Online Seller',
        BusinessType.workshop => 'Workshop',
        BusinessType.importer => 'Importer',
        BusinessType.salvage => 'Salvage Yard',
      };

  IconData get icon => switch (this) {
        BusinessType.retail => Icons.storefront_rounded,
        BusinessType.online => Icons.language_rounded,
        BusinessType.workshop => Icons.build_rounded,
        BusinessType.importer => Icons.local_shipping_rounded,
        BusinessType.salvage => Icons.recycling_rounded,
      };
}

enum DeliveryRadius { local, state, nationwide, international }

extension DeliveryRadiusX on DeliveryRadius {
  String get label => switch (this) {
        DeliveryRadius.local => 'Local',
        DeliveryRadius.state => 'State-wide',
        DeliveryRadius.nationwide => 'Nationwide',
        DeliveryRadius.international => 'International',
      };
}

enum InventorySize { small, medium, large, sourcingOnly }

extension InventorySizeX on InventorySize {
  String get label => switch (this) {
        InventorySize.small => 'Small',
        InventorySize.medium => 'Medium',
        InventorySize.large => 'Large',
        InventorySize.sourcingOnly => 'Sourcing-only',
      };
}

enum Availability { inStock, hours, days }

extension AvailabilityX on Availability {
  String get label => switch (this) {
        Availability.inStock => 'In Stock',
        Availability.hours => 'Ready in Hours',
        Availability.days => 'Days (Sourcing)',
      };
}

class PartCategory {
  final String name;
  final IconData icon;
  const PartCategory(this.name, this.icon);
}

const kPartCategories = <PartCategory>[
  PartCategory('Brake System', Icons.tire_repair_rounded),
  PartCategory('Engine Parts', Icons.settings_rounded),
  PartCategory('Cooling', Icons.ac_unit_rounded),
  PartCategory('Electrical', Icons.electrical_services_rounded),
  PartCategory('Body & Glass', Icons.directions_car_rounded),
  PartCategory('Exhaust', Icons.air_rounded),
  PartCategory('Suspension', Icons.height_rounded),
  PartCategory('Fuel System', Icons.local_gas_station_rounded),
  PartCategory('ECU / Sensors', Icons.memory_rounded),
  PartCategory('Transmission', Icons.settings_input_component_rounded),
  PartCategory('Lighting', Icons.lightbulb_rounded),
  PartCategory('Interior', Icons.airline_seat_recline_normal_rounded),
];

const kVehicleBrands = <String>[
  'Toyota', 'Honda', 'BMW', 'Mercedes', 'Ford', 'Nissan',
  'Hyundai', 'Kia', 'Lexus', 'Mazda', 'Volkswagen', 'Peugeot',
];

const kMarkets = <String>[
  'Ladipo Market', 'Apo Mechanic Village', 'Bridgehead Market',
  'Trade Fair Complex', 'Ariaria Market', 'Kantamanto',
];
