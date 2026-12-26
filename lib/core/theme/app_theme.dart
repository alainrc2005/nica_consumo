import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Temas claro y oscuro de NicaConsumo (Material 3).
///
/// Inter se usa para la interfaz y Lora para textos de lectura, títulos y PDF.
abstract final class AppTheme {
  static const _sans = 'Inter';
  static const _serif = 'Lora';

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.navySurface,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCE8F5),
      onPrimaryContainer: AppColors.navy,
      secondary: AppColors.blue,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFDCEAFE),
      onSecondaryContainer: Color(0xFF0B2A55),
      tertiary: AppColors.emerald,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFD3F3E4),
      onTertiaryContainer: Color(0xFF043D2B),
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: AppColors.paper,
      surfaceContainer: Color(0xFFF5F2EB),
      surfaceContainerHigh: AppColors.sand,
      surfaceContainerHighest: Color(0xFFEAE5DA),
      outline: Color(0xFFC9C2B4),
      outlineVariant: Color(0xFFE2DCD0),
      inverseSurface: AppColors.navy,
      onInverseSurface: AppColors.darkText,
      inversePrimary: AppColors.blueSoft,
      shadow: Color(0xFF0B192C),
      scrim: Color(0xFF0B192C),
    );
    return _build(scheme);
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.blue,
      onPrimary: Colors.white,
      primaryContainer: AppColors.navySurface,
      onPrimaryContainer: Color(0xFFDCEAFE),
      secondary: AppColors.cyanBright,
      onSecondary: AppColors.navy,
      secondaryContainer: Color(0xFF0E3A4A),
      onSecondaryContainer: Color(0xFFCFF7FF),
      tertiary: AppColors.aqua,
      onTertiary: AppColors.navy,
      tertiaryContainer: Color(0xFF0B3B38),
      onTertiaryContainer: Color(0xFFC8FFF5),
      error: Color(0xFFF87171),
      onError: Color(0xFF3B0A0A),
      errorContainer: Color(0xFF4A1515),
      onErrorContainer: Color(0xFFFECACA),
      surface: AppColors.navy,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkTextMuted,
      surfaceContainerLowest: Color(0xFF07111F),
      surfaceContainerLow: Color(0xFF0D1F35),
      surfaceContainer: AppColors.navy,
      surfaceContainerHigh: AppColors.navySurface,
      surfaceContainerHighest: AppColors.navyElevated,
      outline: Color(0xFF2D4A6B),
      outlineVariant: Color(0xFF1D3654),
      inverseSurface: AppColors.cream,
      onInverseSurface: AppColors.ink,
      inversePrimary: AppColors.navySurface,
      shadow: Colors.black,
      scrim: Colors.black,
    );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      fontFamily: _sans,
      scaffoldBackgroundColor: scheme.surface,
    );
    final text = base.textTheme.apply(
      fontFamily: _sans,
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final textTheme = text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(
        fontFamily: _serif,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontFamily: _serif,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontFamily: _serif,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: text.titleLarge?.copyWith(fontFamily: _serif, fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.1),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        shadowColor: scheme.shadow.withValues(alpha: 0.12),
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontFamily: _sans,
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontFamily: _sans, fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: scheme.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontFamily: _sans, fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontFamily: _sans, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest.withValues(
          alpha: scheme.brightness == Brightness.dark ? 0.55 : 1,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.72)),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: scheme.brightness == Brightness.dark ? 0.22 : 0.12),
        elevation: 3,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: _sans,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary.withValues(alpha: 0.16),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(
          fontFamily: _sans,
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: scheme.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.brightness == Brightness.dark
            ? AppColors.navyElevated
            : AppColors.navySurface,
        contentTextStyle: const TextStyle(fontFamily: _sans, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  /// Estilo serif para lectura de la ley y guías.
  static TextStyle serif(BuildContext context, {double? fontSize, FontWeight? fontWeight, double? height}) {
    return TextStyle(
      fontFamily: _serif,
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.w400,
      height: height,
      color: Theme.of(context).colorScheme.onSurface,
    );
  }
}
