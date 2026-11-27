import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/models/enums.dart';
import 'package:partpulse/models/bid.dart';
import 'package:partpulse/widgets/common.dart';
import 'customer_dashboard_screen.dart';

class RevealScreen extends StatefulWidget {
  final Bid bid;
  const RevealScreen({super.key, required this.bid});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 550), vsync: this);
    _fade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.7, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bid = widget.bid;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Match Confirmed',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.text),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              ScaleTransition(
                scale: _scale,
                child: FadeTransition(
                  opacity: _fade,
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.14),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.accent.withOpacity(0.25), blurRadius: 28, spreadRadius: 4),
                      ],
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 42),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: _fade,
                child: Column(
                  children: [
                    const Text(
                      'Identities Unmasked',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text, letterSpacing: -0.3),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'You can now contact the vendor directly.',
                      style: TextStyle(fontSize: 13.5, color: AppColors.text3),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              FadeTransition(
                opacity: _fade,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.text.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.text.withOpacity(0.07)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                "Vendor".substring(0, 1).toUpperCase(),
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.accent),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        "Vendor",
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (true) ...[
                                      const SizedBox(width: 6),
                                      const Icon(Icons.verified_rounded, color: AppColors.blue, size: 16),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Icon(Icons.location_on_rounded, size: 13, color: AppColors.text3),
                                    const SizedBox(width: 3),
                                    Text("Market", style: const TextStyle(fontSize: 12.5, color: AppColors.text3)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(height: 1, color: AppColors.text.withOpacity(0.07)),
                      const SizedBox(height: 18),
                      _detailRow(Icons.attach_money_rounded, 'Agreed Price', 'Rs ${bid.price}'),
                      const SizedBox(height: 14),
                      _detailRow(Icons.star_rounded, 'Rating', '${4.5} / 5.0'),
                      const SizedBox(height: 14),
                      _detailRow(Icons.shield_rounded, 'Warranty', '${bid.warrantyMonths} months'),
                      const SizedBox(height: 14),
                      _detailRow(Icons.inventory_2_rounded, 'Availability', bid.availability),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: _fade,
                child: Column(
                  children: [
                    _PrimaryActionButton(
                      label: 'Message on WhatsApp',
                      sublabel: "+234 800 000 0000",
                      icon: Icons.chat_rounded,
                      color: AppColors.whatsapp,
                      onPressed: () => _openWhatsapp("+234 800 000 0000"),
                    ),
                    const SizedBox(height: 12),
                    _SecondaryActionButton(
                      label: 'Back to Dashboard',
                      onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const CustomerDashboardScreen()),
                        (route) => false,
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

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.text.withOpacity(0.05),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 15, color: AppColors.text3),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.text3, fontWeight: FontWeight.w500)),
        ),
        Text(value, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.text)),
      ],
    );
  }

  Future<void> _openWhatsapp(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$digits');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

// ============================================================
// PRIMARY ACTION BUTTON (WhatsApp CTA)
// ============================================================

class _PrimaryActionButton extends StatefulWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _PrimaryActionButton({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  State<_PrimaryActionButton> createState() => _PrimaryActionButtonState();
}

class _PrimaryActionButtonState extends State<_PrimaryActionButton> {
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
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: widget.color.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  Text(
                    widget.sublabel,
                    style: TextStyle(fontSize: 11.5, color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// SECONDARY ACTION BUTTON
// ============================================================

class _SecondaryActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _SecondaryActionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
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
              child: Text(
                label,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

