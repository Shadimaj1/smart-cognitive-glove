/// Spacing, radius and layout constants shared by every screen.
///
/// Uses a 4-pt base grid so paddings stay consistent across modules.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal page gutter for compact (phone) widths.
  static const double gutterCompact = 16;

  /// Horizontal page gutter for desktop widths.
  static const double gutterWide = 32;

  /// Max readable width for page content on very wide monitors.
  static const double maxContentWidth = 1440;
}

abstract final class AppRadius {
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double pill = 999;
}

/// Width breakpoints for the application shell.
abstract final class AppBreakpoints {
  /// Below this the sidebar becomes a drawer.
  static const double compact = 720;

  /// At or above this the sidebar shows labels.
  static const double expanded = 1100;
}
