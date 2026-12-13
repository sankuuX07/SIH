import 'package:flutter/material.dart';
import 'package:crop_guard_ai/theme/app_theme.dart';
import 'package:crop_guard_ai/screens/splash_screen.dart';

class CropGuardApp extends StatelessWidget {
  const CropGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CropGuard AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
