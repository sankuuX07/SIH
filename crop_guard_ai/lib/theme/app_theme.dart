import 'package:flutter/material.dart';

class AppTheme {
  // ── Premium Green Palette ──────────────────────────────────────────────────
  static const Color primaryGreen   = Color(0xFF176B4D); // Deep Emerald
  static const Color sageGreen      = Color(0xFFA8C3A0); // Sage Green
  static const Color background     = Color(0xFFFAF8F1); // Warm Ivory
  static const Color surface        = Color(0xFFFFFFFF); // Pure White
  static const Color textPrimary    = Color(0xFF26332C); // Dark Charcoal
  static const Color textSecondary  = Color(0xFF68756D); // Muted Green-Gray
  static const Color accent         = Color(0xFFD9A441); // Soft Gold
  static const Color success        = Color(0xFF3F8F62); // Success Green
  static const Color warning        = Color(0xFFD99A2B); // Warning Amber
  static const Color danger         = Color(0xFFC95A52); // Danger / High Risk

  // Legacy aliases (kept so existing code referencing them compiles)
  static const Color lightGreen     = sageGreen;
  static const Color darkNavy       = textPrimary;
  static const Color white          = surface;

  // ── Risk Helper ────────────────────────────────────────────────────────────
  static Color riskColor(String level) {
    switch (level.toUpperCase()) {
      case 'HIGH':   return danger;
      case 'MEDIUM': return warning;
      case 'LOW':    return success;
      default:       return textSecondary;
    }
  }

  static Widget riskBadge(String level, {double fontSize = 12}) {
    final color = riskColor(level);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        '${level.toUpperCase()} RISK',
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ── ThemeData ──────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: background,
      primaryColor: primaryGreen,
      colorScheme: ColorScheme.light(
        primary: primaryGreen,
        secondary: sageGreen,
        surface: surface,
        onPrimary: surface,
        onSecondary: textPrimary,
        onSurface: textPrimary,
        error: danger,
      ),

      // AppBar — white with emerald text
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),

      // Cards — white, 20px radius, subtle shadow
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: EdgeInsets.zero,
      ),

      // Elevated buttons — deep emerald fill
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),

      // Outlined buttons — emerald border
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGreen,
          side: const BorderSide(color: primaryGreen, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Text buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryGreen,
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: const TextStyle(color: textSecondary, fontSize: 15),
        hintStyle: TextStyle(color: textSecondary.withValues(alpha: 0.6), fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDDE5DC), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDDE5DC), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: danger, width: 2),
        ),
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: sageGreen.withValues(alpha: 0.3),
        thickness: 1,
        space: 1,
      ),

      // Text theme
      textTheme: const TextTheme(
        displayLarge:  TextStyle(color: textPrimary, fontWeight: FontWeight.bold,  fontSize: 32, letterSpacing: -0.5),
        headlineLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold,  fontSize: 28, letterSpacing: -0.5),
        headlineMedium:TextStyle(color: textPrimary, fontWeight: FontWeight.w600,  fontSize: 24, letterSpacing: -0.3),
        headlineSmall: TextStyle(color: textPrimary, fontWeight: FontWeight.w600,  fontSize: 20, letterSpacing: -0.2),
        titleLarge:    TextStyle(color: textPrimary, fontWeight: FontWeight.w600,  fontSize: 18),
        titleMedium:   TextStyle(color: textPrimary, fontWeight: FontWeight.w600,  fontSize: 16),
        titleSmall:    TextStyle(color: textSecondary,fontWeight: FontWeight.w500,  fontSize: 14),
        bodyLarge:     TextStyle(color: textPrimary, fontWeight: FontWeight.normal, fontSize: 16, height: 1.5),
        bodyMedium:    TextStyle(color: textPrimary, fontWeight: FontWeight.normal, fontSize: 14, height: 1.5),
        bodySmall:     TextStyle(color: textSecondary,fontWeight: FontWeight.normal, fontSize: 12),
        labelLarge:    TextStyle(color: surface,     fontWeight: FontWeight.w600,  fontSize: 16),
        labelMedium:   TextStyle(color: textSecondary,fontWeight: FontWeight.w500,  fontSize: 13),
      ),

      // Bottom nav bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primaryGreen,
        unselectedItemColor: Color(0xFF9CA8A0),
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w400, fontSize: 11),
      ),
    );
  }
}
