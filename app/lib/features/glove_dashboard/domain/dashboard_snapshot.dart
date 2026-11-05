import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/analytics/descriptive_stats.dart';
import '../../../core/domain/research_enums.dart';
import '../../../core/domain/session_record.dart';

part 'dashboard_snapshot.freezed.dart';

/// Time window the dashboard summarises.
enum DashboardRange {
  week(7, '7 days', '7d'),
  month(30, '30 days', '30d'),
  quarter(90, '90 days', '90d');

  const DashboardRange(this.days, this.label, this.shortLabel);
  final int days;
  final String label;
  final String shortLabel;
}

/// A metric for the selected period plus the same metric for the preceding
/// period of equal length (used for the trend arrow).
@freezed
abstract class PeriodMetric with _$PeriodMetric {
  const PeriodMetric._();

  const factory PeriodMetric({double? current, double? previous}) =
      _PeriodMetric;

  double? get changePct => DescriptiveStats.percentChange(current, previous);
}

/// One point of a daily trend line.
@freezed
abstract class TrendPoint with _$TrendPoint {
  const factory TrendPoint({required DateTime day, required double value}) =
      _TrendPoint;
}

/// Everything the dashboard renders, already calculated. Widgets only format.
@freezed
abstract class DashboardSnapshot with _$DashboardSnapshot {
  const DashboardSnapshot._();

  const factory DashboardSnapshot({
    required DataOrigin origin,
    required DashboardRange range,
    required DateTime periodStart,
    required DateTime periodEnd,
    required int totalParticipants,
    required int totalExperiments,
    required int sessionsInPeriod,
    required int sessionsAllTime,
    required PeriodMetric meanReactionMs,
    required PeriodMetric medianReactionMs,
    required PeriodMetric reactionSdMs,
    required PeriodMetric accuracyPct,
    required PeriodMetric movementAccuracyPct,
    required PeriodMetric stabilityPct,
    required List<TrendPoint> reactionTrend,
    required List<TrendPoint> accuracyTrend,
    required List<TrendPoint> movementAccuracyTrend,
    required List<TrendPoint> stabilityTrend,

    /// Most recent sessions in the period, oldest first (for the bar chart).
    required List<SessionRecord> sessionPerformance,

    /// Most recent sessions, newest first.
    required List<SessionRecord> recentSessions,

    /// Most recently added participants, newest first.
    required List<ParticipantSummary> recentParticipants,

    /// All-time session count per participant code.
    required Map<String, int> sessionCountByParticipant,
  }) = _DashboardSnapshot;

  bool get isEmpty => sessionsAllTime == 0 && totalParticipants == 0;
}
