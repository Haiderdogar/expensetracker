import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final canvas = dark ? AppColors.darkBackground : AppColors.lightBackground;
    final sheet = dark ? AppColors.darkSurface : Colors.white;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryEmerald,
      brightness: brightness,
      primary: dark ? AppColors.mintAccent : AppColors.primaryEmerald,
      onPrimary: dark ? AppColors.gray900 : Colors.white,
      surface: sheet,
      surfaceContainerLow: sheet,
      surfaceContainerHighest: dark
          ? const Color(0xff26334f)
          : const Color(0xffecf0fa),
      onSurface: dark ? const Color(0xfff1f5ff) : const Color(0xff121e40),
      onSurfaceVariant: dark
          ? const Color(0xffb3c1de)
          : const Color(0xff586782),
      outlineVariant: dark ? const Color(0xff33405c) : const Color(0xffe0e6f3),
      error: dark ? const Color(0xffff9897) : const Color(0xffbb263e),
    );
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: 'Jakarta',
      useMaterial3: true,
    );
    final type = base.textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
    );
    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );
    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      textTheme: type.copyWith(
        titleMedium: type.titleMedium?.copyWith(
          letterSpacing: -.4,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: type.titleLarge?.copyWith(
          letterSpacing: -.7,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: type.headlineMedium?.copyWith(
          letterSpacing: -1,
          fontWeight: FontWeight.w800,
        ),
        bodySmall: type.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 4,
        titleTextStyle: type.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -.7,
          color: scheme.onSurface,
        ),
      ),
      dividerColor: scheme.outlineVariant,
      cardTheme: CardThemeData(
        color: sheet,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .72)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: sheet,
        border: outline(scheme.outlineVariant),
        enabledBorder: outline(scheme.outlineVariant),
        focusedBorder: outline(scheme.primary, 1.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: type.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          textStyle: type.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryEmerald,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: shape,
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: TextStyle(
          fontFamily: 'Jakarta',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        shape: const StadiumBorder(),
        backgroundColor: sheet,
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.primary.withValues(alpha: .15),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
    );
  }
}
