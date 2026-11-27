import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/enums.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/bid.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/state/app_state.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/widgets/common.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';

class ActiveBidsScreen extends StatelessWidget {
  const ActiveBidsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bids = context.watch<AppState>().vendorSentBids;

    return Scaffold(
      appBar: AppBar(title: const Text('Your Bids')),
      body: bids.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No quotes submitted yet. Head to a matching request to bid.',
                    textAlign: TextAlign.center, style: TextStyle(color: AppColors.text3)),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bids.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _BidRow(bid: bids[bids.length - 1 - i]),
            ),
    );
  }
}

class _BidRow extends StatelessWidget {
  final Bid bid;
  const _BidRow({required this.bid});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quote #${bid.id}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('₦${bid.price} · ${bid.availability}', style: const TextStyle(fontSize: 12.5, color: AppColors.text3)),
              ],
            ),
          ),
          false
              ? const StatusBadge(label: 'Accepted', color: AppColors.green, bg: AppColors.greenBg, icon: Icons.check_circle_rounded)
              : const StatusBadge(label: 'Pending', color: AppColors.yellow, bg: AppColors.yellowBg, icon: Icons.hourglass_top_rounded),
        ],
      ),
    );
  }
}


