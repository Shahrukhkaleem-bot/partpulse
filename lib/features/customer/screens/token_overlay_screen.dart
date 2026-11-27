import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/part_request.dart';
import 'package:partpulse/models/bid.dart';
import 'package:partpulse/state/app_state.dart';
import 'reveal_screen.dart';

class TokenOverlayScreen extends StatefulWidget {
  final PartRequest request;
  final Bid bid;
  const TokenOverlayScreen({super.key, required this.request, required this.bid});

  @override
  State<TokenOverlayScreen> createState() => _TokenOverlayScreenState();
}

class _TokenOverlayScreenState extends State<TokenOverlayScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    context.read<AppState>().acceptBid(widget.request, widget.bid);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => RevealScreen(bid: widget.bid)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              // Close affordance — this reads as a modal/overlay flow
              Row(
                children: [
                  _CloseButton(onTap: () => Navigator.of(context).pop()),
                ],
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.text.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.text.withOpacity(0.07)),
                ),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final drop = Curves.bounceOut.transform(_controller.value);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _CoinColumn(label: 'You', drop: drop),
                            const SizedBox(width: 24),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppColors.text.withOpacity(0.06),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.sync_alt_rounded, color: AppColors.text3, size: 17),
                            ),
                            const SizedBox(width: 24),
                            _CoinColumn(label: 'Vendor', drop: drop),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'Both sides commit 5 tokens',
                      style: TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'This creates mutual commitment and unlocks each other\'s contact details.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.text3, fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _PrimaryButton(
                label: 'Confirm Match',
                icon: Icons.handshake_rounded,
                onPressed: _confirm,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.text3, fontSize: 14.5, fontWeight: FontWeight.w600),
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
// COIN COLUMN
// ============================================================

class _CoinColumn extends StatelessWidget {
  final String label;
  final double drop;
  const _CoinColumn({required this.label, required this.drop});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Transform.translate(
          offset: Offset(0, -30 * (1 - drop)),
          child: Opacity(
            opacity: drop.clamp(0, 1),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.14),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.accent.withOpacity(0.25), blurRadius: 20, spreadRadius: 2),
                ],
              ),
              child: const Icon(Icons.diamond_rounded, color: AppColors.accent, size: 28),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('-5', style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.text3, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ============================================================
// CLOSE BUTTON
// ============================================================

class _CloseButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.text.withOpacity(0.05),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(10),
          child: Icon(Icons.close_rounded, size: 20, color: AppColors.text),
        ),
      ),
    );
  }
}

// ============================================================
// PRIMARY BUTTON (shared visual language with the rest of the app)
// ============================================================

class _PrimaryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  const _PrimaryButton({required this.label, required this.icon, required this.onPressed});

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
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
              BoxShadow(color: AppColors.accent.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.black, size: 19),
              const SizedBox(width: 8),
              Text(widget.label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.black)),
            ],
          ),
        ),
      ),
    );
  }
}

