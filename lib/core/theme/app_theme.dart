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
      onPrimary: dark ? AppColors.deepForest : Colors.white,
      surface: sheet,
      surfaceContainerLow: sheet,
      surfaceContainerHighest: dark
          ? const Color(0xff29312e)
          : const Color(0xffeef2f0),
      onSurface: dark ? const Color(0xfff3f6f5) : const Color(0xff101a17),
      onSurfaceVariant: dark
          ? const Color(0xffa7b5af)
          : const Color(0xff5b6965),
      primaryContainer: dark
          ? const Color(0xff133e33)
          : const Color(0xffd9f5eb),
      onPrimaryContainer: dark
          ? const Color(0xffabf2d9)
          : const Color(0xff004734),
      outlineVariant: dark ? const Color(0xff303a35) : const Color(0xffe4e9e7),
      error: dark ? const Color(0xffff9897) : const Color(0xffb23832),
    );
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: 'Inter',
      useMaterial3: true,
    );
    final type = base.textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );
    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      textTheme: type.copyWith(
        titleMedium: type.titleMedium?.copyWith(
          letterSpacing: -.4,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: type.titleLarge?.copyWith(
          letterSpacing: -.7,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: type.headlineMedium?.copyWith(
          letterSpacing: -1,
          fontWeight: FontWeight.w600,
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
        titleSpacing: 6,
        titleTextStyle: type.titleLarge?.copyWith(
          fontSize: 21,
          fontWeight: FontWeight.w600,
          letterSpacing: -.7,
          color: scheme.onSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        space: 1,
        thickness: 0.8,
        color: scheme.outlineVariant,
      ),
      dividerColor: scheme.outlineVariant,
      cardTheme: CardThemeData(
        color: sheet,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .72)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: .58),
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
          textStyle: type.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: const CircleBorder(),
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        shape: const StadiumBorder(),
        backgroundColor: sheet,
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.primary.withValues(alpha: .15),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: type.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -.7,
          color: scheme.onSurface,
        ),
        contentTextStyle: type.bodyMedium?.copyWith(
          height: 1.5,
          color: scheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: sheet,
        modalBackgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: sheet,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black26,
        elevation: 7,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        position: PopupMenuPosition.under,
        textStyle: type.bodyMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
        headerHeadlineStyle: type.headlineMedium?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -1,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: sheet,
        dialBackgroundColor: scheme.surfaceContainerHighest,
        dayPeriodBorderSide: BorderSide(color: scheme.outlineVariant),
        dayPeriodColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primaryContainer
              : scheme.surface,
        ),
        dayPeriodTextColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          textStyle: type.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: type.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: shape,
      ),
    );
  }
}
