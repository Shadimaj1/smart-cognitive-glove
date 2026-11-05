import 'dart:math' as math;

/// Descriptive statistics used by the dashboard and (later) analytics.
///
/// All functions return `null` for empty input instead of 0 so callers can
/// show "no data" rather than a misleading number.
abstract final class DescriptiveStats {
  static double? mean(Iterable<num> values) {
    var count = 0;
    var sum = 0.0;
    for (final v in values) {
      sum += v;
      count++;
    }
    return count == 0 ? null : sum / count;
  }

  static double? median(Iterable<num> values) {
    final sorted = values.map((v) => v.toDouble()).toList()..sort();
    if (sorted.isEmpty) return null;
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2;
  }

  /// Sample standard deviation (n - 1). Null for fewer than two values.
  static double? standardDeviation(Iterable<num> values) {
    final list = values.map((v) => v.toDouble()).toList();
    if (list.length < 2) return null;
    final m = list.reduce((a, b) => a + b) / list.length;
    final variance =
        list.map((v) => (v - m) * (v - m)).reduce((a, b) => a + b) /
            (list.length - 1);
    return math.sqrt(variance);
  }

  static double? min(Iterable<num> values) =>
      values.isEmpty ? null : values.map((v) => v.toDouble()).reduce(math.min);

  static double? max(Iterable<num> values) =>
      values.isEmpty ? null : values.map((v) => v.toDouble()).reduce(math.max);

  /// Relative change from [previous] to [current] in percent.
  /// Null when either side is missing or previous is zero.
  static double? percentChange(double? current, double? previous) {
    if (current == null || previous == null || previous == 0) return null;
    return (current - previous) / previous * 100;
  }
}
