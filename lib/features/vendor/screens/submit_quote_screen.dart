import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
import 'package:partpulse/state/app_state.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/widgets/common.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';

class SubmitQuoteScreen extends StatefulWidget {
  final PartRequest request;
  const SubmitQuoteScreen({super.key, required this.request});

  @override
  State<SubmitQuoteScreen> createState() => _SubmitQuoteScreenState();
}

class _SubmitQuoteScreenState extends State<SubmitQuoteScreen> {
  final _priceCtrl = TextEditingController();
  Availability _availability = Availability.inStock;
  int _warranty = 6;

  @override
  void dispose() {
    _priceCtrl.dispose();
    super.dispose();
  }

  bool get _valid => _priceCtrl.text.trim().isNotEmpty && int.tryParse(_priceCtrl.text.trim()) != null;

  Future<void> _submit() async {
    if (!mounted) return;
    final appState = context.read<AppState>();
    final profile = appState.vendorProfile;
    final bid = Bid(
      id: 'B-${DateTime.now().millisecondsSinceEpoch % 100000}',
      requestId: widget.request.requestId,
      vendorId: profile.userId,
      price: int.parse(_priceCtrl.text.trim()).toDouble(),
      condition: 'New',
      availability: _availability.label,
      warrantyMonths: _warranty,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    appState.submitQuote(widget.request, bid);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Quote submitted — bidding is free!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Quote')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(r.partName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
                    Text(r.urgency),
                  ],
                ),
                const SizedBox(height: 6),
                Text('${r.partName}', style: const TextStyle(fontSize: 12.5, color: AppColors.text3)),
                const SizedBox(height: 6),
                Text('Condition wanted: ${"Any"}', style: const TextStyle(fontSize: 12.5, color: AppColors.text3)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('Your Price (₦)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text2)),
          const SizedBox(height: 8),
          TextField(
            controller: _priceCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Numeric price only', prefixText: '₦ '),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          const Text('Availability', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text2)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: Availability.values
                .map((a) => SelectableChip(label: a.label, selected: _availability == a, onTap: () => setState(() => _availability = a)))
                .toList(),
          ),
          const SizedBox(height: 20),
          const Text('Warranty', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.text2)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [0, 3, 6, 12]
                .map((m) => SelectableChip(label: m == 0 ? 'None' : '$m months', selected: _warranty == m, onTap: () => setState(() => _warranty = m)))
                .toList(),
          ),
          const SizedBox(height: 22),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.diamond_rounded, color: AppColors.accent, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Submitting a quote is free. You\'ll pay 5 tokens only if the customer accepts it.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.text2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _valid ? _submit : null,
              icon: const Icon(Icons.send_rounded, size: 17),
              label: const Text('Submit Quote'),
            ),
          ),
        ],
      ),
    );
  }
}


