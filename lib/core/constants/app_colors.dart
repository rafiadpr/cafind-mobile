import 'package:flutter/material.dart';

/// Cafind Design System — Color Tokens
/// Supports cohesive Dark & Light palettes inspired by cafe aesthetics.
class AppColors {
  AppColors._();

  // ─── Brand Colors ──────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFE8A838);           // Signature warm amber
  static const Color primaryLightMode = Color(0xFFD48B14);  // Deeper amber with AA contrast on light bg
  static const Color primaryDark = Color(0xFFC4891C);
  static const Color primaryLight = Color(0xFFF5C97A);
  static const Color accent = Color(0xFF6B4F3A);            // Espresso brown

  // ─── Dark Theme Tokens ─────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F0D0B);      // Near-black warm
  static const Color darkSurface = Color(0xFF1C1814);         // Dark warm surface
  static const Color darkSurfaceElevated = Color(0xFF252019); // Dark card
  static const Color darkTextPrimary = Color(0xFFF5F0EB);
  static const Color darkTextSecondary = Color(0xFFB0A898);
  static const Color darkTextHint = Color(0xFF6B6055);
  static const Color darkBorder = Color(0xFF2A2420);
  static const Color darkDivider = Color(0xFF1E1A17);

  // ─── Light Theme Tokens ────────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFFBF8F4);     // Warm cream paper
  static const Color lightSurface = Color(0xFFFFFFFF);        // Pure white card
  static const Color lightSurfaceElevated = Color(0xFFF4ECE1);// Elevated warm card
  static const Color lightTextPrimary = Color(0xFF1E1712);    // Deep espresso black
  static const Color lightTextSecondary = Color(0xFF6D6358);  // Warm slate grey
  static const Color lightTextHint = Color(0xFFA09689);
  static const Color lightBorder = Color(0xFFE5DDD0);
  static const Color lightDivider = Color(0xFFEDE5D8);

  // ─── Backward-Compatible Defaults (Dark Palette) ───────────────────────────
  static const Color background = darkBackground;
  static const Color surface = darkSurface;
  static const Color surfaceElevated = darkSurfaceElevated;
  static const Color surfaceGlass = Color(0x1AFFFFFF);
  static const Color textPrimary = darkTextPrimary;
  static const Color textSecondary = darkTextSecondary;
  static const Color textHint = darkTextHint;
  static const Color border = darkBorder;
  static const Color divider = darkDivider;

  // ─── Semantic Colors ───────────────────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF29B6F6);

  // ─── Rating & Sentiment ────────────────────────────────────────────────────
  static const Color starFilled = Color(0xFFE8A838);
  static const Color starEmpty = Color(0xFF3D3530);
  static const Color starEmptyLight = Color(0xFFD6CBC0);

  // Sentiment chips (ABSA)
  static const Color sentimentPositive = Color(0xFF2E7D32);
  static const Color sentimentNegative = Color(0xFFC62828);
  static const Color sentimentNeutral = Color(0xFF37474F);

  // ─── Context-Aware Color Helpers ───────────────────────────────────────────
  static Color backgroundOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBackground : lightBackground;

  static Color surfaceOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSurface : lightSurface;

  static Color surfaceElevatedOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSurfaceElevated : lightSurfaceElevated;

  static Color textPrimaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextPrimary : lightTextPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextSecondary : lightTextSecondary;

  static Color textHintOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkTextHint : lightTextHint;

  static Color borderOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorder : lightBorder;

  static Color dividerOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkDivider : lightDivider;
}

/// Convenience extensions on BuildContext for clean theme access
extension ThemeContextExtension on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  Color get backgroundColor => AppColors.backgroundOf(this);
  Color get surfaceColor => AppColors.surfaceOf(this);
  Color get surfaceElevatedColor => AppColors.surfaceElevatedOf(this);
  Color get textPrimaryColor => AppColors.textPrimaryOf(this);
  Color get textSecondaryColor => AppColors.textSecondaryOf(this);
  Color get textHintColor => AppColors.textHintOf(this);
  Color get borderColor => AppColors.borderOf(this);
  Color get dividerColor => AppColors.dividerOf(this);
}
