import 'package:flutter/material.dart';

class AppTheme {
  static const brandCyan = Color(0xFF1D9BF0);
  static const brandCyanDark = Color(0xFF0E7490);
  static const brandLime = Color(0xFF84CC16);
  static const brandDark = Color(0xFF111418);

  // Soft, eye-comfortable surfaces (avoids harsh pure-white glare).
  static const surfaceBg = Color(0xFFE9EEF4);
  static const cardBg = Color(0xFFF6F8FB);
  static const imageBg = Color(0xFFE3E9F0);
  static const cardBorder = Color(0xFFD5DEE8);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF475569);

  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: brandCyan,
      onPrimary: Colors.white,
      secondary: brandLime,
      onSecondary: brandDark,
      surface: cardBg,
      onSurface: textPrimary,
      surfaceContainerHighest: imageBg,
      outline: cardBorder,
    ),
    scaffoldBackgroundColor: surfaceBg,
    textTheme: ThemeData.light().textTheme.apply(
          bodyColor: textPrimary,
          displayColor: textPrimary,
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surfaceBg,
      foregroundColor: textPrimary,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: textPrimary),
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: cardBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: cardBorder),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: cardBg,
      selectedColor: brandCyan.withValues(alpha: 0.16),
      side: const BorderSide(color: cardBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      labelStyle: const TextStyle(
        color: textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: const TextStyle(
        color: brandCyanDark,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: brandCyan,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
  );
}
