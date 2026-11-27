import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:partpulse/theme/app_theme.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/state/app_state.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'package:partpulse/widgets/common.dart';
import 'package:partpulse/core/utils/responsive.dart';
import 'package:partpulse/core/utils/animations.dart';
import 'vendor_dashboard_screen.dart';

class SetupCompleteScreen extends StatelessWidget {
  const SetupCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.vendorProfile;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(color: AppColors.accentTint, shape: BoxShape.circle),
                child: Icon(Icons.check_rounded, color: AppColors.accent, size: 46),
              ),
              const SizedBox(height: 20),
              const Text('Your Shop is Live!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('${profile.businessName} is now visible to matching customer requests.',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, color: AppColors.text3)),
              const SizedBox(height: 28),
              Row(
                children: [
                  StatBox(label: 'Categories', value: '${profile.categories.length}', icon: Icons.category_rounded),
                  const SizedBox(width: 10),
                  StatBox(label: 'Brands', value: '${profile.makes.length}', icon: Icons.directions_car_rounded),
                  const SizedBox(width: 10),
                  StatBox(label: 'Tokens', value: '${appState.vendorTokens}', icon: Icons.diamond_rounded),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const VendorDashboardScreen()),
                    (route) => false,
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('View Matching Requests'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

