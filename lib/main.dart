import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'features/shared/screens/splash_screen.dart';

void main() {
  runApp(const PartPulseApp());
}

class PartPulseApp extends StatelessWidget {
  const PartPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'PartPulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system, // Use system preference
        home: const SplashScreen(),
      ),
    );
  }
}
