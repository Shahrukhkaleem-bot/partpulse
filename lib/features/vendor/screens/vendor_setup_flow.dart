import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/enums.dart';
import 'package:partpulse/models/vendor_profile.dart';
import 'package:partpulse/state/app_state.dart';
import 'package:partpulse/widgets/common.dart';
import 'setup_complete_screen.dart';

class VendorSetupFlow extends StatefulWidget {
  const VendorSetupFlow({super.key});

  @override
  State<VendorSetupFlow> createState() => _VendorSetupFlowState();
}

class _VendorSetupFlowState extends State<VendorSetupFlow> {
  final _pageController = PageController();
  int _step = 1;

  final _businessNameCtrl = TextEditingController();
  String _businessType = 'Retail Shop';
  DateTime _yearsInBusiness = DateTime.now();
  final _whatsappCtrl = TextEditingController();

  String _market = 'Ladipo Market';
  String _deliveryRadius = 'Local';
  String _inventorySize = 'Medium';

  final Set<String> _categories = {};
  final Set<String> _makes = {};
  final Set<String> _conditions = {};
  bool _docUploaded = false;
  String? _docFileName;
  bool _docPicking = false;

  @override
  void dispose() {
    _pageController.dispose();
    _businessNameCtrl.dispose();
    _whatsappCtrl.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    setState(() => _step = step);
    _pageController.animateToPage(
      step - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  bool get _step1Valid => _businessNameCtrl.text.trim().isNotEmpty && _whatsappCtrl.text.trim().isNotEmpty;
  bool get _step3Valid => _categories.isNotEmpty;

  Future<void> _pickDocument() async {
    if (_docPicking) return;
    setState(() => _docPicking = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) {
      setState(() {
        _docFileName = 'VendorDocument.pdf';
        _docUploaded = true;
        _docPicking = false;
      });
    }
  }

  void _finish() {
    final profile = VendorProfile(
      userId: 'user-id-placeholder',
      businessName: _businessNameCtrl.text.trim(),
      businessType: _businessType,
      yearsInBusiness: _yearsInBusiness,
      whatsapp: _whatsappCtrl.text.trim(),
      market: _market,
      deliveryRadius: _deliveryRadius,
      inventorySize: _inventorySize,
      verified: _docUploaded,
      createdAt: DateTime.now(),
      categories: _categories,
      makes: _makes,
      conditions: _conditions,
    );
    context.read<AppState>().completeVendorSetup(profile);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SetupCompleteScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Vendor Setup',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Progress Indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: List.generate(4, (index) {
                final isActive = index + 1 <= _step;
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.accent : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Step Label
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Step $_step of 4',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text3,
                  ),
                ),
                Text(
                  _getStepLabel(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Page View
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildStep1(),
                _buildStep2(),
                _buildStep3(),
                _buildStep4(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStepLabel() {
    switch (_step) {
      case 1:
        return 'Business Info';
      case 2:
        return 'Location';
      case 3:
        return 'Specialization';
      case 4:
        return 'Inventory & Trust';
      default:
        return '';
    }
  }

  // ============================================================
  // STEP 1 - Business Info
  // ============================================================
  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tell customers who you are',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Complete your business profile',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 28),

          // Business Name
          Text(
            'Business Name',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _businessNameCtrl,
            decoration: InputDecoration(
              hintText: 'e.g. AutoPlus Parts Ltd',
              hintStyle: TextStyle(color: AppColors.text3),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),

          // Business Type
          Text(
            'Business Type',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Retail Shop',
              'Online Seller',
              'Workshop',
              'Importer',
              'Salvage Yard',
            ].map((item) {
              final isSelected = _businessType == item;
              return FilterChip(
                label: Text(item),
                selected: isSelected,
                onSelected: (_) => setState(() => _businessType = item),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Years in Business
          Text(
            'Years in Business',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [1, 3, 5, 10, 15].map((y) {
              final targetDate = DateTime.now().subtract(Duration(days: y * 365));
              final isSelected = _yearsInBusiness.year == targetDate.year;
              return FilterChip(
                label: Text('$y+'),
                selected: isSelected,
                onSelected: (_) => setState(() => _yearsInBusiness = targetDate),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // WhatsApp Number
          Text(
            'WhatsApp Business Number',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _whatsappCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: 'e.g. +234 802 111 2233',
              hintStyle: TextStyle(color: AppColors.text3),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 32),

          // Continue Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _step1Valid ? () => _goTo(2) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                disabledBackgroundColor: AppColors.border,
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STEP 2 - Location
  // ============================================================
  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Where do you operate?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Set your service area',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 28),

          // Market / Area
          Text(
            'Market / Area',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kMarkets.map((m) {
              final isSelected = _market == m;
              return FilterChip(
                label: Text(m),
                selected: isSelected,
                onSelected: (_) => setState(() => _market = m),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Delivery Radius
          Text(
            'Delivery Radius',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Local', 'State-wide', 'Nationwide', 'International'].map((r) {
              final isSelected = _deliveryRadius == r;
              return FilterChip(
                label: Text(r),
                selected: isSelected,
                onSelected: (_) => setState(() => _deliveryRadius = r),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Average Delivery Time
          Text(
            'Average Delivery Time',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Same day', '1-2 days', '3-5 days', '1-2 weeks'].map((t) {
              final isSelected = _deliveryRadius == t;
              return FilterChip(
                label: Text(t),
                selected: isSelected,
                onSelected: (_) => setState(() => _deliveryRadius = t),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // Navigation Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _goTo(1),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(
                    'Back',
                    style: TextStyle(
                      color: AppColors.text2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _goTo(3),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STEP 3 - Specialization
  // ============================================================
  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What do you specialize in?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Select categories and brands you work with',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 28),

          // Part Categories
          Text(
            'Part Categories',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kPartCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, i) {
              final cat = kPartCategories[i];
              final selected = _categories.contains(cat.name);
              return GestureDetector(
                onTap: () => setState(() {
                  selected ? _categories.remove(cat.name) : _categories.add(cat.name);
                }),
                child: Container(
                  decoration: BoxDecoration(
                    color: selected ? AppColors.accentTint : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.accent : AppColors.border,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        cat.icon,
                        color: selected ? AppColors.accent : AppColors.text3,
                        size: 28,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cat.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected ? AppColors.accent : AppColors.text2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Vehicle Brands
          Text(
            'Vehicle Brands',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kVehicleBrands.map((brandName) {
              final isSelected = _makes.contains(brandName);
              return FilterChip(
                label: Text(brandName),
                selected: isSelected,
                onSelected: (_) => setState(() {
                  isSelected ? _makes.remove(brandName) : _makes.add(brandName);
                }),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // Navigation Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _goTo(2),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(
                    'Back',
                    style: TextStyle(
                      color: AppColors.text2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _step3Valid ? () => _goTo(4) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(52),
                    disabledBackgroundColor: AppColors.border,
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STEP 4 - Inventory & Trust
  // ============================================================
  Widget _buildStep4() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set customer expectations',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Define your inventory and policies',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.text3,
            ),
          ),
          const SizedBox(height: 28),

          // Inventory Size
          Text(
            'Inventory Size',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Small', 'Medium', 'Large', 'Sourcing-only'].map((s) {
              final isSelected = _inventorySize == s;
              return FilterChip(
                label: Text(s),
                selected: isSelected,
                onSelected: (_) => setState(() => _inventorySize = s),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Conditions Available
          Text(
            'Conditions Available',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['New', 'Used', 'Reconditioned', 'Any'].map((c) {
              final isSelected = _conditions.contains(c);
              return FilterChip(
                label: Text(c),
                selected: isSelected,
                onSelected: (_) => setState(() {
                  isSelected ? _conditions.remove(c) : _conditions.add(c);
                }),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.accentTint,
                checkmarkColor: AppColors.accent,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.accent : AppColors.text2,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Document Upload
          GestureDetector(
            onTap: _docPicking ? null : _pickDocument,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _docUploaded ? AppColors.accentTint : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _docUploaded ? AppColors.accent : AppColors.border,
                  width: _docUploaded ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  _docPicking
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.accent,
                          ),
                        )
                      : Icon(
                          _docUploaded ? Icons.verified_rounded : Icons.upload_file_rounded,
                          color: _docUploaded ? AppColors.accent : AppColors.text3,
                          size: 24,
                        ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _docUploaded
                          ? 'Uploaded: ${_docFileName ?? "CAC document"} — Verified badge earned'
                          : 'Upload CAC / Business Registration',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _docUploaded ? AppColors.accent : AppColors.text2,
                      ),
                    ),
                  ),
                  if (!_docPicking)
                    Icon(
                      _docUploaded ? Icons.check_circle_rounded : Icons.arrow_forward_rounded,
                      color: _docUploaded ? AppColors.accent : AppColors.text3,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Navigation Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _goTo(3),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(
                    'Back',
                    style: TextStyle(
                      color: AppColors.text2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _finish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.storefront_rounded, size: 18),
                  label: const Text(
                    'Launch My Shop',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

