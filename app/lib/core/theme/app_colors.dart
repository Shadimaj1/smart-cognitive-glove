import 'package:flutter/material.dart';

/// Design tokens for the Smart Cognitive Glove interface.
///
/// The dark palette is the primary theme. Widgets read these tokens through
/// `Theme.of(context).extension<AppColors>()!` (or the [AppColorsX] shortcut)
/// instead of hard-coding colors, so light/dark switching stays consistent.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.backgroundSecondary,
    required this.card,
    required this.cardElevated,
    required this.border,
    required this.accent,
    required this.accentSecondary,
    required this.success,
    required this.warning,
    required this.error,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  final Color background;
  final Color backgroundSecondary;
  final Color card;
  final Color cardElevated;
  final Color border;
  final Color accent;
  final Color accentSecondary;
  final Color success;
  final Color warning;
  final Color error;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  /// Primary (dark) palette.
  static const AppColors dark = AppColors(
    background: Color(0xFF0B1120),
    backgroundSecondary: Color(0xFF111827),
    card: Color(0xFF172033),
    cardElevated: Color(0xFF1C2740),
    border: Color(0xFF243049),
    accent: Color(0xFF38BDF8),
    accentSecondary: Color(0xFFA78BFA),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF59E0B),
    error: Color(0xFFEF4444),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
  );

  /// Optional light palette. Accents are darkened to keep text contrast
  /// above WCAG AA on light surfaces.
  static const AppColors light = AppColors(
    background: Color(0xFFF8FAFC),
    backgroundSecondary: Color(0xFFF1F5F9),
    card: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFF8FAFC),
    border: Color(0xFFE2E8F0),
    accent: Color(0xFF0284C7),
    accentSecondary: Color(0xFF7C3AED),
    success: Color(0xFF16A34A),
    warning: Color(0xFFB45309),
    error: Color(0xFFDC2626),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF94A3B8),
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? backgroundSecondary,
    Color? card,
    Color? cardElevated,
    Color? border,
    Color? accent,
    Color? accentSecondary,
    Color? success,
    Color? warning,
    Color? error,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
  }) {
    return AppColors(
      background: background ?? this.background,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      backgroundSecondary:
          Color.lerp(backgroundSecondary, other.backgroundSecondary, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
    );
  }
}

/// Shortcut: `context.colors.accent`.
extension AppColorsX on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.dark;
}
