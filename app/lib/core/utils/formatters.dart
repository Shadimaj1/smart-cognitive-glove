import 'package:intl/intl.dart';

/// Display formatting for measurement values. Kept out of widgets so the
/// same rules apply on the dashboard, analytics and reports.
abstract final class Fmt {
  static String ms(double? v) => v == null ? '—' : v.round().toString();

  static String pct(double? v, {int decimals = 1}) =>
      v == null ? '—' : v.toStringAsFixed(decimals);

  static String count(int v) => NumberFormat.decimalPattern().format(v);

  /// Signed relative change, e.g. "+3.2%" / "−1.0%".
  static String change(double? pct) {
    if (pct == null) return '';
    final sign = pct > 0 ? '+' : (pct < 0 ? '−' : '±');
    return '$sign${pct.abs().toStringAsFixed(1)}%';
  }

  static String day(DateTime d) => DateFormat('d MMM').format(d);

  static String dayTime(DateTime d) => DateFormat('d MMM, HH:mm').format(d);

  /// "just now", "5 min ago", "3 h ago", "2 d ago", otherwise a date.
  static String relative(DateTime t, DateTime now) {
    final diff = now.difference(t);
    if (diff.isNegative || diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return day(t);
  }
}
