import '../../../core/analytics/descriptive_stats.dart';
import '../../../core/domain/session_record.dart';
import 'dashboard_repository.dart';
import 'dashboard_snapshot.dart';

/// Turns raw session records into the [DashboardSnapshot] for one period.
///
/// Pure and deterministic (the current time is passed in), so it is fully
/// unit-tested and contains all dashboard business logic.
abstract final class DashboardAggregator {
  /// Number of bars in the "Session performance" chart.
  static const sessionPerformanceCount = 14;

  static DashboardSnapshot aggregate(
    DashboardSourceData source, {
    required DashboardRange range,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final periodStart = today.subtract(Duration(days: range.days - 1));
    final previousStart = periodStart.subtract(Duration(days: range.days));

    bool inRange(DateTime t, DateTime from, DateTime to) =>
        !t.isBefore(from) && t.isBefore(to);

    final tomorrow = today.add(const Duration(days: 1));
    final sorted = [...source.sessions]
      ..removeWhere((s) => s.startedAt.isAfter(now))
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final current =
        sorted.where((s) => inRange(s.startedAt, periodStart, tomorrow)).toList();
    final previous = sorted
        .where((s) => inRange(s.startedAt, previousStart, periodStart))
        .toList();

    PeriodMetric metric(double? Function(List<SessionRecord>) f) =>
        PeriodMetric(current: f(current), previous: f(previous));

    final participants = [...source.participants]
      ..removeWhere((p) => p.createdAt.isAfter(now))
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return DashboardSnapshot(
      origin: source.origin,
      range: range,
      periodStart: periodStart,
      periodEnd: today,
      totalParticipants: participants.length,
      totalExperiments: source.experimentCount,
      sessionsInPeriod: current.length,
      sessionsAllTime: sorted.length,
      meanReactionMs: metric((s) => DescriptiveStats.mean(_allRts(s))),
      medianReactionMs: metric((s) => DescriptiveStats.median(_allRts(s))),
      reactionSdMs:
          metric((s) => DescriptiveStats.standardDeviation(_allRts(s))),
      accuracyPct: metric(_pooledAccuracy),
      movementAccuracyPct: metric((s) => DescriptiveStats.mean(
          s.map((x) => x.movementAccuracyPct).whereType<double>())),
      stabilityPct: metric((s) => DescriptiveStats.mean(
          s.map((x) => x.stabilityPct).whereType<double>())),
      reactionTrend: _daily(
          current, (day) => DescriptiveStats.mean(_allRts(day))),
      accuracyTrend: _daily(current, _pooledAccuracy),
      movementAccuracyTrend: _daily(
          current,
          (day) => DescriptiveStats.mean(
              day.map((x) => x.movementAccuracyPct).whereType<double>())),
      stabilityTrend: _daily(
          current,
          (day) => DescriptiveStats.mean(
              day.map((x) => x.stabilityPct).whereType<double>())),
      sessionPerformance: current.length <= sessionPerformanceCount
          ? current
          : current.sublist(current.length - sessionPerformanceCount),
      recentSessions: sorted.reversed.take(6).toList(),
      recentParticipants: participants.take(5).toList(),
      sessionCountByParticipant: _countByParticipant(sorted),
    );
  }

  static Map<String, int> _countByParticipant(List<SessionRecord> sessions) {
    final counts = <String, int>{};
    for (final s in sessions) {
      counts.update(s.participantCode, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  /// All individual reaction times across sessions (trial-level pooling).
  static Iterable<double> _allRts(List<SessionRecord> sessions) =>
      sessions.expand((s) => s.reactionTimesMs);

  /// Correct responses / trials across sessions, 0-100.
  static double? _pooledAccuracy(List<SessionRecord> sessions) {
    final trials = sessions.fold<int>(0, (a, s) => a + s.trials);
    if (trials == 0) return null;
    final correct = sessions.fold<int>(0, (a, s) => a + s.correct);
    return correct / trials * 100;
  }

  /// Groups sessions by calendar day and evaluates [valueOf] per day.
  /// Days without sessions (or without a value) are omitted.
  static List<TrendPoint> _daily(
    List<SessionRecord> sessions,
    double? Function(List<SessionRecord>) valueOf,
  ) {
    final byDay = <DateTime, List<SessionRecord>>{};
    for (final s in sessions) {
      final d = DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day);
      (byDay[d] ??= []).add(s);
    }
    final days = byDay.keys.toList()..sort();
    return [
      for (final d in days)
        if (valueOf(byDay[d]!) case final v?) TrendPoint(day: d, value: v),
    ];
  }
}
