import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cognitive_glove/core/analytics/descriptive_stats.dart';
import 'package:smart_cognitive_glove/core/utils/formatters.dart';
import 'package:smart_cognitive_glove/shared/widgets/charts/chart_scale.dart';

void main() {
  group('DescriptiveStats', () {
    test('returns null for empty input', () {
      expect(DescriptiveStats.mean(const []), isNull);
      expect(DescriptiveStats.median(const []), isNull);
      expect(DescriptiveStats.standardDeviation(const []), isNull);
      expect(DescriptiveStats.min(const []), isNull);
      expect(DescriptiveStats.max(const []), isNull);
    });

    test('mean, min, max', () {
      expect(DescriptiveStats.mean([300, 320, 340]), 320);
      expect(DescriptiveStats.min([300, 250, 340]), 250);
      expect(DescriptiveStats.max([300, 250, 340]), 340);
    });

    test('median for odd and even counts', () {
      expect(DescriptiveStats.median([5, 1, 3]), 3);
      expect(DescriptiveStats.median([4, 1, 3, 2]), 2.5);
    });

    test('sample standard deviation', () {
      // Known example: sample SD of 2,4,4,4,5,5,7,9 is 2.138...
      expect(DescriptiveStats.standardDeviation([2, 4, 4, 4, 5, 5, 7, 9]),
          closeTo(2.13809, 1e-5));
      expect(DescriptiveStats.standardDeviation([42]), isNull);
    });

    test('percent change', () {
      expect(DescriptiveStats.percentChange(110, 100), closeTo(10, 1e-9));
      expect(DescriptiveStats.percentChange(90, 100), closeTo(-10, 1e-9));
      expect(DescriptiveStats.percentChange(null, 100), isNull);
      expect(DescriptiveStats.percentChange(5, 0), isNull);
    });
  });

  group('NiceScale', () {
    test('rounds to nice bounds and steps', () {
      final s = NiceScale.of(287, 362);
      expect(s.min, lessThanOrEqualTo(287));
      expect(s.max, greaterThanOrEqualTo(362));
      expect([1, 2, 2.5, 5, 10, 20, 25, 50], contains(s.step));
      expect(s.ticks.first, s.min);
      expect(s.ticks.last, closeTo(s.max, 1e-6));
    });

    test('respects ceiling for percentages', () {
      final s = NiceScale.of(88, 99.6, ceiling: 100);
      expect(s.max, 100);
    });

    test('handles a flat series', () {
      final s = NiceScale.of(50, 50);
      expect(s.max, greaterThan(s.min));
    });
  });

  group('Fmt', () {
    final now = DateTime(2026, 11, 5, 12);

    test('relative time', () {
      expect(Fmt.relative(now, now), 'just now');
      expect(Fmt.relative(now.subtract(const Duration(minutes: 5)), now),
          '5 min ago');
      expect(Fmt.relative(now.subtract(const Duration(hours: 3)), now),
          '3 h ago');
      expect(Fmt.relative(now.subtract(const Duration(days: 2)), now),
          '2 d ago');
    });

    test('change and values', () {
      expect(Fmt.change(3.21), '+3.2%');
      expect(Fmt.change(-1.04), '−1.0%');
      expect(Fmt.change(null), '');
      expect(Fmt.ms(312.6), '313');
      expect(Fmt.ms(null), '—');
      expect(Fmt.pct(93.456), '93.5');
    });
  });
}
