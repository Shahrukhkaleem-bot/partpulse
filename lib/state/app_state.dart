import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../models/part_request.dart';
import '../models/bid.dart';
import '../models/vendor_profile.dart';
import 'mock_data.dart';

class AppState extends ChangeNotifier {
  UserRole? currentRole;

  int customerTokens = 50;
  int vendorTokens = 50;
  static const int matchCost = 5;

  final List<PartRequest> customerRequests = buildMockRequests();
  final List<PartRequest> vendorFeed = buildVendorFeedRequests();
  final List<Bid> vendorSentBids = [];

  late VendorProfile vendorProfile;
  bool vendorSetupDone = false;

  AppState() {
    _initializeVendorProfile();
  }

  void _initializeVendorProfile() {
    vendorProfile = VendorProfile(
      userId: 'user-placeholder',
      yearsInBusiness: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  void selectRole(UserRole role) {
    currentRole = role;
    notifyListeners();
  }

  void switchRole() {
    currentRole = currentRole == UserRole.customer ? UserRole.vendor : UserRole.customer;
    notifyListeners();
  }

  // -------- Customer actions --------

  void createRequest(PartRequest request) {
    customerRequests.insert(0, request);
    notifyListeners();
  }

  void acceptBid(PartRequest request, Bid bid) {
    customerTokens = (customerTokens - matchCost).clamp(0, 999);
    vendorTokens = (vendorTokens - matchCost).clamp(0, 999);
    notifyListeners();
  }

  // -------- Vendor actions --------

  void completeVendorSetup(VendorProfile profile) {
    vendorProfile = profile;
    vendorSetupDone = true;
    notifyListeners();
  }

  List<PartRequest> get matchingFeed {
    // TODO: Implement category-based filtering once ID-to-name mapping is available
    return vendorFeed;
  }

  void submitQuote(PartRequest request, Bid bid) {
    request.bids.add(bid);
    vendorSentBids.add(bid);
    notifyListeners();
  }

  void resetWallets() {
    customerTokens = 50;
    vendorTokens = 50;
    notifyListeners();
  }
}
