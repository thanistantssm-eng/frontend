import 'package:flutter/material.dart';

class WaColors {
  static const ivory = Color(0xFFFFF9F7);
  static const ivory2 = Color(0xFFFFF2F0);
  static const blush = Color(0xFFFBE7EA);
  static const blushStrong = Color(0xFFF5CCD5);
  static const burgundy = Color(0xFF7D1437);
  static const burgundyDark = Color(0xFF541129);
  static const rose = Color(0xFFD8738B);
  static const ink = Color(0xFF3A252C);
  static const muted = Color(0xFF8A737A);
  static const line = Color(0xFFEEDADD);
  static const success = Color(0xFF4F7A63);
  static const warning = Color(0xFFA66B2D);
  static const danger = Color(0xFFB44356);
}

ThemeData buildWhileAwayTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: WaColors.burgundy,
    brightness: Brightness.light,
    surface: WaColors.ivory,
  ).copyWith(
    primary: WaColors.burgundy,
    secondary: WaColors.rose,
    surface: WaColors.ivory,
    error: WaColors.danger,
    onSurface: WaColors.ink,
  );

  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: WaColors.ivory,
    fontFamily: null,
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineLarge: const TextStyle(
        fontSize: 31,
        height: 1.08,
        fontWeight: FontWeight.w800,
        color: WaColors.ink,
        letterSpacing: -0.7,
      ),
      headlineMedium: const TextStyle(
        fontSize: 25,
        height: 1.1,
        fontWeight: FontWeight.w800,
        color: WaColors.ink,
      ),
      titleLarge: const TextStyle(
        fontSize: 20,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: WaColors.ink,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: WaColors.ink,
      ),
      bodyLarge: const TextStyle(fontSize: 16, height: 1.45, color: WaColors.ink),
      bodyMedium: const TextStyle(fontSize: 14, height: 1.42, color: WaColors.ink),
      bodySmall: const TextStyle(fontSize: 12, height: 1.35, color: WaColors.muted),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white.withValues(alpha: 0.8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: WaColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.76),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: const TextStyle(color: WaColors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WaColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WaColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WaColors.burgundy, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: WaColors.danger),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: WaColors.burgundy,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: WaColors.burgundy,
        minimumSize: const Size.fromHeight(50),
        side: const BorderSide(color: WaColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white.withValues(alpha: 0.92),
      indicatorColor: WaColors.blush,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? WaColors.burgundy : WaColors.muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? WaColors.burgundy : WaColors.muted);
      }),
    ),
    dividerColor: WaColors.line,
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: WaColors.burgundy),
  );
}
