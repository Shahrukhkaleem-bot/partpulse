class VendorProfile {
  final String userId;
  String businessName;
  String businessType;
  DateTime yearsInBusiness;
  String whatsapp;
  String market;
  String deliveryRadius;
  String inventorySize;
  bool verified;
  DateTime createdAt;
  Set<String> categories;
  Set<String> makes;
  Set<String> conditions;

  VendorProfile({
    required this.userId,
    this.businessName = '',
    this.businessType = 'Retail Shop',
    required this.yearsInBusiness,
    this.whatsapp = '',
    this.market = 'Ladipo Market',
    this.deliveryRadius = 'Local',
    this.inventorySize = 'Medium',
    this.verified = false,
    required this.createdAt,
    Set<String>? categories,
    Set<String>? makes,
    Set<String>? conditions,
  })  : categories = categories ?? {},
        makes = makes ?? {},
        conditions = conditions ?? {};

  bool get isComplete => businessName.isNotEmpty && categories.isNotEmpty;
}
