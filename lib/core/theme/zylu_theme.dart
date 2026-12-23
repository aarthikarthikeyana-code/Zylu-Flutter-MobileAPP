import 'package:flutter/material.dart';

/// Brand tokens and Material 3 theme configuration for Zylu Employee Management.
class ZyluColors {
  ZyluColors._();

  static const Color primaryRed = Color(0xFFE50914);
  static const Color primaryRedDark = Color(0xFFB91C1C);
  static const Color primaryRedSoft = Color(0xFFFEE2E2);
  static const Color primaryRedTint = Color(0xFFFFF1F2);

  static const Color background = Color(0xFFFFFFFF);
  static const Color blushTop = Color(0xFFFFE5E9);
  static const Color blushMid = Color(0xFFFFF4F6);
  static const Color surfaceLight = Color(0xFFF5F6F8);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE5E7EB);

  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);

  /// Exclusive green reserved strictly for active employees with > 5 years tenure.
  static const Color eligibleGreen = Color(0xFF16A34A);
  static const Color eligibleGreenSurface = Color(0xFFE6F9ED);
  static const Color eligibleGreenBorder = Color(0xFFA7F3D0);
}

/// Layered 3D shadow presets for Zylu cards and interactive surfaces.
class ZyluShadows {
  ZyluShadows._();

  static List<BoxShadow> get card => [
        BoxShadow(
          color: ZyluColors.textPrimary.withValues(alpha: 0.055),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: ZyluColors.primaryRed.withValues(alpha: 0.03),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get elevated => [
        BoxShadow(
          color: ZyluColors.textPrimary.withValues(alpha: 0.09),
          blurRadius: 26,
          offset: const Offset(0, 12),
        ),
        BoxShadow(
          color: ZyluColors.primaryRed.withValues(alpha: 0.06),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get redGlow => [
        BoxShadow(
          color: ZyluColors.primaryRed.withValues(alpha: 0.34),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get greenGlow => [
        BoxShadow(
          color: ZyluColors.eligibleGreen.withValues(alpha: 0.16),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}

class ZyluTheme {
  ZyluTheme._();

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: ZyluColors.primaryRed,
      onPrimary: Colors.white,
      secondary: ZyluColors.textPrimary,
      onSecondary: Colors.white,
      surface: ZyluColors.background,
      onSurface: ZyluColors.textPrimary,
      error: ZyluColors.primaryRed,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ZyluColors.background,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: ZyluColors.background,
        foregroundColor: ZyluColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: ZyluColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: ZyluColors.textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.15,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: ZyluColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: ZyluColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: ZyluColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(
          color: ZyluColors.textSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
        ),
        bodySmall: TextStyle(
          color: ZyluColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ZyluColors.surfaceLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ZyluColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ZyluColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ZyluColors.primaryRed,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ZyluColors.primaryRed),
        ),
        hintStyle: const TextStyle(
          color: ZyluColors.textMuted,
          fontSize: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ZyluColors.primaryRed,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: ZyluColors.primaryRed.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
