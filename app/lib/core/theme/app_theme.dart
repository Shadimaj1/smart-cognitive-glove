import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Builds the Material 3 themes from the [AppColors] tokens.
///
/// Fonts are bundled (see pubspec `fonts:`) so the UI does not depend on
/// network font fetching: Inter for UI text, JetBrains Mono for numeric
/// sensor read-outs (see [AppTheme.mono]).
abstract final class AppTheme {
  static const String fontFamily = 'Inter';
  static const String monoFontFamily = 'JetBrainsMono';

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  /// Tabular monospace style for live numeric values.
  static TextStyle mono(BuildContext context,
      {double size = 14, FontWeight weight = FontWeight.w500, Color? color}) {
    return TextStyle(
      fontFamily: monoFontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color ?? context.colors.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: brightness == Brightness.dark
          ? const Color(0xFF04131F)
          : Colors.white,
      secondary: c.accentSecondary,
      onSecondary: brightness == Brightness.dark
          ? const Color(0xFF140B2B)
          : Colors.white,
      error: c.error,
      onError: Colors.white,
      surface: c.backgroundSecondary,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.backgroundSecondary,
      surfaceContainer: c.card,
      surfaceContainerHigh: c.cardElevated,
      surfaceContainerHighest: c.cardElevated,
      outline: c.border,
      outlineVariant: c.border,
      primaryContainer: c.accent.withValues(alpha: 0.16),
      onPrimaryContainer: c.accent,
      secondaryContainer: c.accentSecondary.withValues(alpha: 0.16),
      onSecondaryContainer: c.accentSecondary,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.border,
      extensions: [c],
    );

    final text = base.textTheme.apply(
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
      fontFamily: fontFamily,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );

    return base.copyWith(
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2),
        titleLarge: text.titleLarge
            ?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.1),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
        bodySmall: text.bodySmall?.copyWith(color: c.textSecondary),
        labelSmall: text.labelSmall
            ?.copyWith(color: c.textSecondary, letterSpacing: 0.4),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: c.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      drawerTheme: DrawerThemeData(
        backgroundColor: c.backgroundSecondary,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: c.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 40),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: shape,
          textStyle: const TextStyle(
              fontFamily: fontFamily, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 40),
          elevation: 0,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 40),
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.border),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: shape),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.backgroundSecondary,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.accent, width: 1.5),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: c.backgroundSecondary,
        side: BorderSide(color: c.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        shape: shape,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.cardElevated,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: c.border),
        ),
        textStyle: TextStyle(color: c.textPrimary, fontSize: 12),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.cardElevated,
        contentTextStyle: TextStyle(color: c.textPrimary),
        shape: shape,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.backgroundSecondary,
        indicatorColor: c.accent.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.backgroundSecondary,
        indicatorColor: c.accent.withValues(alpha: 0.16),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          side: BorderSide(color: c.border),
          selectedBackgroundColor: c.accent.withValues(alpha: 0.16),
          selectedForegroundColor: c.accent,
        ),
      ),
    );
  }
}
