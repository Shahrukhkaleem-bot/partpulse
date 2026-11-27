import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/enums.dart';
import 'package:partpulse/models/part_request.dart';
import 'package:partpulse/state/app_state.dart';
import 'package:partpulse/widgets/common.dart';
import 'package:partpulse/features/shared/widgets/app_bottom_nav.dart';
import 'package:partpulse/features/shared/screens/role_selection_screen.dart';
import 'submit_quote_screen.dart';
import 'active_bids_screen.dart';

// ============================================================
// VENDOR DASHBOARD SCREEN
// ============================================================
class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final feed = appState.matchingFeed;
    final profile = appState.vendorProfile;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Matching Requests',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accentTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monetization_on_rounded,
                      size: 16,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${appState.vendorTokens}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh logic here
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            // ============================================================
            // STATS ROW - NO ICONS
            // ============================================================
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Open',
                    value: '${feed.length}',
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Bids Sent',
                    value: '${appState.vendorSentBids.length}',
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    label: 'Matches',
                    value: '${appState.vendorSentBids.where((b) => false).length}',
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // ============================================================
            // CATEGORY FILTERS - WHITE BACKGROUND & BLACK TEXT
            // ============================================================
            if (profile.categories.isNotEmpty) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: profile.categories.map((c) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          c,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // ============================================================
            // SECTION TITLE
            // ============================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Open Requests',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  '${feed.length} requests',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.text3,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // ============================================================
            // REQUESTS LIST
            // ============================================================
            if (feed.isEmpty) ...[
              _EmptyState(),
            ] else ...[
              ...feed.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _FeedCard(request: r),
                  )),
            ],
            
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _navIndex,
        onTap: (i) => _handleNav(context, i),
        items: kVendorNavItems,
      ),
    );
  }

  void _handleNav(BuildContext context, int i) {
    if (i == 1) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ActiveBidsScreen()),
      );
      return;
    }
    if (i == 3) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
        (route) => route.isFirst,
      );
      return;
    }
    setState(() => _navIndex = i);
  }
}

// ============================================================
// STAT CARD COMPONENT - NO ICON
// ============================================================
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.text3,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FEED CARD COMPONENT - With Colored Urgency Tags
// ============================================================
class _FeedCard extends StatelessWidget {
  final PartRequest request;
  const _FeedCard({required this.request});

  Color _getUrgencyColor(String urgency) {
    final lower = urgency.toLowerCase();
    if (lower.contains('low') || lower.contains('normal')) {
      return AppColors.green;
    } else if (lower.contains('medium') || lower.contains('moderate')) {
      return const Color(0xFFE65100);
    } else if (lower.contains('high') || lower.contains('urgent')) {
      return AppColors.red;
    } else {
      return AppColors.text3;
    }
  }

  Color _getUrgencyBgColor(String urgency) {
    final lower = urgency.toLowerCase();
    if (lower.contains('low') || lower.contains('normal')) {
      return const Color(0xFFE8F5E9);
    } else if (lower.contains('medium') || lower.contains('moderate')) {
      return const Color(0xFFFFF3E0);
    } else if (lower.contains('high') || lower.contains('urgent')) {
      return const Color(0xFFFFEBEE);
    } else {
      return AppColors.surface;
    }
  }

  String _getDisplayLabel(String urgency) {
    final lower = urgency.toLowerCase();
    if (lower.contains('low') || lower.contains('normal')) {
      return 'NORMAL';
    } else if (lower.contains('medium') || lower.contains('moderate')) {
      return 'MEDIUM';
    } else if (lower.contains('high') || lower.contains('urgent')) {
      return 'URGENT';
    } else {
      return urgency.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final urgencyString = request.urgency is String 
        ? request.urgency as String 
        : request.urgency.toString().split('.').last;

    final bgColor = _getUrgencyBgColor(urgencyString);
    final textColor = _getUrgencyColor(urgencyString);
    final displayLabel = _getDisplayLabel(urgencyString);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SubmitQuoteScreen(request: request),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.partName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                      letterSpacing: -0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: textColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    displayLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 6),
            
            Text(
              '${request.partName} · ${"Part"}',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.text3,
              ),
            ),
            
            const SizedBox(height: 10),
            
            Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  size: 14,
                  color: AppColors.text3,
                ),
                const SizedBox(width: 4),
                Text(
                  "Nationwide",
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.text3,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: AppColors.text3,
                ),
                const SizedBox(width: 4),
                Text(
                  request.timeAgo,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.text3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 48,
            color: AppColors.text3,
          ),
          const SizedBox(height: 12),
          Text(
            'No open requests',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Check back later for new matching requests',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.text3,
            ),
          ),
        ],
      ),
    );
  }
}



