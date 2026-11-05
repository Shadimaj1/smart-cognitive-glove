import 'dart:math' as math;

/// Axis range rounded to "nice" tick values (1, 2, 2.5, 5 x 10^n).
class NiceScale {
  const NiceScale(this.min, this.max, this.step);

  final double min;
  final double max;
  final double step;

  List<double> get ticks {
    final result = <double>[];
    for (var v = min; v <= max + step / 1000; v += step) {
      result.add(double.parse(v.toStringAsFixed(6)));
    }
    return result;
  }

  /// Builds a scale covering [lo]..[hi] with about [targetTicks] intervals.
  /// Optional [floor]/[ceiling] clamp the result (e.g. 0..100 for percent).
  factory NiceScale.of(double lo, double hi,
      {int targetTicks = 4, double? floor, double? ceiling}) {
    if (lo > hi) {
      final t = lo;
      lo = hi;
      hi = t;
    }
    if (lo == hi) {
      final pad = lo == 0 ? 1.0 : lo.abs() * 0.1;
      lo -= pad;
      hi += pad;
    }
    final step = _niceStep((hi - lo) / targetTicks);
    var niceMin = (lo / step).floor() * step;
    var niceMax = (hi / step).ceil() * step;
    if (floor != null) niceMin = math.max(niceMin, floor);
    if (ceiling != null) niceMax = math.min(niceMax, ceiling);
    if (niceMax <= niceMin) niceMax = niceMin + step;
    return NiceScale(niceMin, niceMax, step);
  }

  static double _niceStep(double raw) {
    final exponent = (math.log(raw) / math.ln10).floor();
    final base = math.pow(10, exponent).toDouble();
    final fraction = raw / base;
    final double nice;
    if (fraction <= 1) {
      nice = 1;
    } else if (fraction <= 2) {
      nice = 2;
    } else if (fraction <= 2.5) {
      nice = 2.5;
    } else if (fraction <= 5) {
      nice = 5;
    } else {
      nice = 10;
    }
    return nice * base;
  }
}
