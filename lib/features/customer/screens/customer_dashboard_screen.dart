import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/models/enums.dart';
import 'package:partpulse/models/part_request.dart';
import 'package:partpulse/state/app_state.dart';
import 'package:partpulse/widgets/common.dart';
import 'package:partpulse/features/shared/widgets/app_bottom_nav.dart';
import 'package:partpulse/features/shared/screens/role_selection_screen.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'create_request_flow.dart';
import 'view_bids_screen.dart';

enum _RequestFilter { all, active, matched }

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  int _navIndex = 0;
  _RequestFilter _filter = _RequestFilter.all;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final allRequests = appState.customerRequests;
    final active = allRequests.where((r) => r.requestStatus == 'open').length;
    final matched = allRequests.where((r) => r.requestStatus == 'matched').length;

    final requests = allRequests.where((r) {
      final matchesFilter = switch (_filter) {
        _RequestFilter.all => true,
        _RequestFilter.active => r.requestStatus == 'open',
        _RequestFilter.matched => r.requestStatus == 'matched',
      };
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          r.partName.toLowerCase().contains(q) ||
          r.partName.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();

    final responsive = context.responsive;
    final horizontalPadding = responsive.horizontalPadding;
    final verticalPadding = responsive.verticalPadding;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 600));
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: FadeInWidget(
                  child: _Header(tokens: appState.customerTokens),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(horizontalPadding, verticalPadding, horizontalPadding, 12),
                  child: SlideInWidget(
                    child: _StatsRow(active: active, matched: matched, tokens: appState.customerTokens),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, 8),
                  child: SlideInWidget(
                    begin: const Offset(0, 0.1),
                    child: _SearchBar(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, verticalPadding),
                  child: SlideInWidget(
                    begin: const Offset(0, 0.15),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _FilterTabs(
                        filter: _filter,
                        counts: {
                          _RequestFilter.all: allRequests.length,
                          _RequestFilter.active: active,
                          _RequestFilter.matched: matched,
                        },
                        onChanged: (f) => setState(() => _filter = f),
                      ),
                    ),
                  ),
                ),
              ),
              if (requests.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ScaleInWidget(
                    begin: 0.9,
                    child: _EmptyState(hasQuery: _query.isNotEmpty || _filter != _RequestFilter.all),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontalPadding, 0, horizontalPadding, 100),
                  sliver: SliverList.separated(
                    itemCount: requests.length,
                    separatorBuilder: (_, __) => SizedBox(height: responsive.isMd ? 8 : 12),
                    itemBuilder: (_, i) => SlideInWidget(
                      duration: Duration(milliseconds: 200 + (i * 50)),
                      child: _RequestCard(request: requests[i]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _navIndex,
        onTap: (i) => _handleNav(context, i),
        items: kCustomerNavItems,
      ),
    );
  }

  void _handleNav(BuildContext context, int i) {
    if (i == 3) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
        (route) => route.isFirst,
      );
      return;
    }
    if (i == 1) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CreateRequestFlow()),
      );
      return;
    }
    setState(() => _navIndex = i);
  }
}

// ============================================================
// HEADER
// ============================================================

class _Header extends StatelessWidget {
  final int tokens;
  const _Header({required this.tokens});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: const TextStyle(fontSize: 13, color: AppColors.text3, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Your Requests',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.4),
                ),
              ],
            ),
          ),
          _CircleIconButton(icon: Icons.notifications_none_rounded, onTap: () {}),
          const SizedBox(width: 10),
          _CircleIconButton(icon: Icons.person_outline_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.text.withOpacity(0.05),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: AppColors.text),
        ),
      ),
    );
  }
}

// ============================================================
// STATS ROW
// ============================================================

class _StatsRow extends StatelessWidget {
  final int active;
  final int matched;
  final int tokens;
  const _StatsRow({required this.active, required this.matched, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.text.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.text.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Expanded(child: _StatItem(label: 'Active', value: '$active')),
          _VDivider(),
          Expanded(child: _StatItem(label: 'Matched', value: '$matched')),
          _VDivider(),
          Expanded(child: _StatItem(label: 'Tokens', value: '$tokens')),
        ],
      ),
    );
  }
}

class _VDivider extends StatelessWidget {
  const _VDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 36, color: AppColors.text.withOpacity(0.08));
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.text3, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ============================================================
// SEARCH
// ============================================================

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.text.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.text.withOpacity(0.07)),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14.5, color: AppColors.text),
        decoration: InputDecoration(
          hintText: 'Search part or vehicle...',
          hintStyle: TextStyle(fontSize: 14, color: AppColors.text3.withOpacity(0.8)),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.text3),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

// ============================================================
// FILTER TABS
// ============================================================

class _FilterTabs extends StatelessWidget {
  final _RequestFilter filter;
  final Map<_RequestFilter, int> counts;
  final ValueChanged<_RequestFilter> onChanged;
  const _FilterTabs({required this.filter, required this.counts, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _RequestFilter.values.map((f) {
        final selected = f == filter;
        final label = switch (f) {
          _RequestFilter.all => 'All',
          _RequestFilter.active => 'Active',
          _RequestFilter.matched => 'Matched',
        };
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onChanged(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: selected ? AppColors.accent : AppColors.text.withOpacity(0.08)),
              ),
              child: Text(
                '$label  ${counts[f]}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.accent : AppColors.text3,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ============================================================
// REQUEST CARD
// ============================================================

class _RequestCard extends StatelessWidget {
  final PartRequest request;
  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final matched = request.requestStatus == 'matched';
    final hasBids = request.bids.isNotEmpty;

    return Semantics(
      button: hasBids,
      label: '${request.partName}, ${request.bids.length} bids, ${request.timeAgo}'
          '${matched ? ', matched' : ''}',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: hasBids
              ? () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => ViewBidsScreen(request: request)))
              : null,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.text.withOpacity(0.03),
              borderRadius: BorderRadius.circular(18),
              border: Border(left: BorderSide(color: _getUrgencyColor(request.urgency), width: 3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getUrgencyColor(request.urgency).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.directions_car_filled_rounded, size: 20, color: _getUrgencyColor(request.urgency)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.partName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.text),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            request.partName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5, color: AppColors.text3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(request.urgency),
                  ],
                ),
                const SizedBox(height: 12),
                Container(height: 1, color: AppColors.text.withOpacity(0.06)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.local_offer_rounded, size: 14, color: AppColors.text3),
                    const SizedBox(width: 4),
                    Text(
                      '${request.bids.length} bids',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.text3, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(request.timeAgo, style: const TextStyle(fontSize: 12, color: AppColors.text3)),
                    const SizedBox(width: 8),
                    if (matched)
                      const StatusBadge(
                        label: 'Matched',
                        color: AppColors.green,
                        bg: AppColors.greenBg,
                        icon: Icons.check_circle_rounded,
                      )
                    else if (hasBids)
                      Icon(Icons.chevron_right_rounded, color: AppColors.text3.withOpacity(0.6), size: 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getUrgencyColor(String urgency) {
    final lower = urgency.toLowerCase();
    if (lower.contains('urgent')) return AppColors.red;
    if (lower.contains('normal')) return AppColors.yellow;
    if (lower.contains('sourc')) return AppColors.blue;
    return AppColors.text3;
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _EmptyState extends StatelessWidget {
  final bool hasQuery;
  const _EmptyState({required this.hasQuery});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasQuery ? Icons.search_off_rounded : Icons.inventory_2_rounded,
                size: 36,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              hasQuery ? 'No matching requests' : 'No requests yet',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text),
            ),
            const SizedBox(height: 6),
            Text(
              hasQuery
                  ? 'Try a different search term or filter.'
                  : 'Tap the + button below to post your first part request and start getting bids from sellers.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.text3, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}


