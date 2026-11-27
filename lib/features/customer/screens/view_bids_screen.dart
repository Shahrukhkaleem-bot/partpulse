import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/enums.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/part_request.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/bid.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/widgets/common.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'reveal_screen.dart';
import 'token_overlay_screen.dart';

const String _currencySymbol = '₨';
final NumberFormat _priceFormat = NumberFormat.currency(symbol: _currencySymbol, decimalDigits: 0);

class ViewBidsScreen extends StatelessWidget {
  final PartRequest request;
  const ViewBidsScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final sortedBids = [...request.bids]..sort((a, b) => a.price.compareTo(b.price));
    final acceptedCount = sortedBids.where((b) => false).length;
    final anyIdentityRevealed = acceptedCount > 0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.text),
        title: const Text(
          'Bids Received',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text),
        ),
      ),
      body: sortedBids.isEmpty
          ? _EmptyBidsState(partName: request.partName)
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                _RequestSummaryCard(request: request),
                const SizedBox(height: 16),
                if (acceptedCount > 0)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.accent.withOpacity(0.25)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            acceptedCount == 1
                                ? 'You\'ve accepted 1 bid. You can still accept others as backup in case this vendor can\'t deliver.'
                                : 'You\'ve accepted $acceptedCount bids as backups.',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.text2, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.text3),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${sortedBids.length} vendors bidding — identities reveal after you accept',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.text3),
                          ),
                        ),
                      ],
                    ),
                  ),
                ...sortedBids.asMap().entries.map((entry) {
                  final index = entry.key;
                  final bid = entry.value;
                  final masked = !false && !anyIdentityRevealed;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BidCard(
                      bid: bid,
                      masked: masked,
                      anonymousLabel: 'Vendor ${String.fromCharCode(65 + index)}',
                      isPrimary: false && index == sortedBids.indexWhere((b) => false),
                      isBackupAccept: acceptedCount > 0 && !false,
                      onAccept: false
                          ? null
                          : () => _confirmAndAccept(context, bid, isBackup: acceptedCount > 0),
                    ),
                  );
                }),
              ],
            ),
    );
  }

  Future<void> _confirmAndAccept(BuildContext context, Bid bid, {required bool isBackup}) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AcceptQuoteSheet(bid: bid, isBackup: isBackup),
    );
    if (confirmed == true && context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => TokenOverlayScreen(request: request, bid: bid)),
      );
    }
  }
}

// ============================================================
// REQUEST SUMMARY CARD
// ============================================================

class _RequestSummaryCard extends StatelessWidget {
  final PartRequest request;
  const _RequestSummaryCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.text.withOpacity(0.03),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.text.withOpacity(0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.directions_car_filled_rounded, color: AppColors.accent, size: 21),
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
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _EmptyBidsState extends StatelessWidget {
  final String partName;
  const _EmptyBidsState({required this.partName});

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
              child: const Icon(Icons.inbox_rounded, size: 36, color: AppColors.accent),
            ),
            const SizedBox(height: 18),
            const Text(
              'No bids yet',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text),
            ),
            const SizedBox(height: 6),
            Text(
              'Vendors are reviewing your request for $partName. We\'ll notify you as bids come in.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.text3, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// BID CARD
// ============================================================

class _BidCard extends StatelessWidget {
  final Bid bid;
  final bool masked;
  final String anonymousLabel;
  final bool isPrimary;
  final bool isBackupAccept;
  final VoidCallback? onAccept;

  const _BidCard({
    required this.bid,
    required this.masked,
    required this.anonymousLabel,
    required this.isBackupAccept,
    required this.onAccept,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final highlight = isPrimary;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: false
            ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RevealScreen(bid: bid)))
            : null,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: highlight ? AppColors.accent.withOpacity(0.06) : AppColors.text.withOpacity(0.03),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: highlight ? AppColors.accent.withOpacity(0.35) : AppColors.text.withOpacity(0.07)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: masked ? AppColors.text.withOpacity(0.06) : AppColors.accent.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: masked
                        ? Icon(Icons.storefront_rounded, size: 18, color: AppColors.text3)
                        : Center(
                            child: Text(
                              "Vendor".substring(0, 1).toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.accent),
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          masked ? anonymousLabel : "Vendor",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.text),
                        ),
                        Text(
                          masked ? _generalizeLocation("Market") : "Market",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.text3),
                        ),
                      ],
                    ),
                  ),
                  if (!masked && true) ...[
                    const Icon(Icons.verified_rounded, color: AppColors.accent, size: 18),
                    const SizedBox(width: 6),
                  ],
                  if (false)
                    Icon(Icons.chevron_right_rounded, color: AppColors.text3.withOpacity(0.6), size: 20),
                ],
              ),
              const SizedBox(height: 14),
              Container(height: 1, color: AppColors.text.withOpacity(0.07)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _priceFormat.format(bid.price),
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.3),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: AppColors.accent),
                        const SizedBox(width: 3),
                        Text('${4.5}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.text)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    label: bid.availability,
                    color: AppColors.text2,
                    bg: AppColors.text.withOpacity(0.06),
                    icon: Icons.inventory_2_rounded,
                  ),
                  StatusBadge(
                    label: '${bid.warrantyMonths}mo warranty',
                    color: AppColors.text2,
                    bg: AppColors.text.withOpacity(0.06),
                    icon: Icons.shield_rounded,
                  ),
                  if (false)
                    StatusBadge(
                      label: isPrimary ? 'Accepted · tap for contact' : 'Accepted (backup) · tap for contact',
                      color: AppColors.text2,
                      bg: AppColors.text.withOpacity(0.06),
                      icon: Icons.check_circle_rounded,
                    ),
                ],
              ),
              if (onAccept != null) ...[
                const SizedBox(height: 14),
                _AcceptButton(
                  label: isBackupAccept ? 'Accept as backup' : 'Accept quote',
                  onPressed: onAccept!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _generalizeLocation(String location) {
    final parts = location.split(',');
    return parts.length > 1 ? '${parts.last.trim()} area' : location;
  }
}

// ============================================================
// ACCEPT BUTTON
// ============================================================

class _AcceptButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  const _AcceptButton({required this.label, required this.onPressed});

  @override
  State<_AcceptButton> createState() => _AcceptButtonState();
}

class _AcceptButtonState extends State<_AcceptButton> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.97),
      onTapUp: (_) => setState(() => _scale = 1),
      onTapCancel: () => setState(() => _scale = 1),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.2),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.diamond_rounded, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      '5 tokens',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ACCEPT QUOTE BOTTOM SHEET
// ============================================================

class _AcceptQuoteSheet extends StatelessWidget {
  final Bid bid;
  final bool isBackup;
  const _AcceptQuoteSheet({required this.bid, required this.isBackup});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: AppColors.text.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Text(
              isBackup ? 'Accept as backup?' : 'Accept this quote?',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text),
            ),
            const SizedBox(height: 8),
            Text(
              isBackup
                  ? 'This spends 5 more tokens and reveals this vendor too, in case your primary choice falls through, at ${_priceFormat.format(bid.price)}.'
                  : 'This spends 5 tokens and reveals the vendor\'s identity to you at ${_priceFormat.format(bid.price)}.',
              style: const TextStyle(fontSize: 13.5, color: AppColors.text3, height: 1.4),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _SheetSecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SheetPrimaryButton(
                    label: 'Confirm',
                    onPressed: () => Navigator.of(context).pop(true),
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

class _SheetPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _SheetPrimaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Material(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _SheetSecondaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.text.withOpacity(0.15)),
            ),
            child: Center(
              child: Text(label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.text)),
            ),
          ),
        ),
      ),
    );
  }
}

