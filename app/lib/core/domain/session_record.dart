import 'package:freezed_annotation/freezed_annotation.dart';

import '../analytics/descriptive_stats.dart';
import 'research_enums.dart';

part 'session_record.freezed.dart';

/// One completed task session with its calculated results.
///
/// Raw sensor readings are stored separately (Phase 4/5); this record holds
/// only per-trial results and derived values.
@freezed
abstract class SessionRecord with _$SessionRecord {
  const SessionRecord._();

  const factory SessionRecord({
    required String id,
    required String participantCode,
    required String experimentName,
    required TaskKind task,
    required DateTime startedAt,
    required Duration duration,
    required DataOrigin origin,

    /// Number of stimuli / movement prompts presented.
    required int trials,
    required int correct,
    required int missed,
    required int falseStarts,

    /// Reaction time of each correct response in milliseconds.
    @Default(<double>[]) List<double> reactionTimesMs,

    /// Finger-movement accuracy (0-100), when the task measures movement.
    double? movementAccuracyPct,

    /// Hold-position stability (0-100, higher is steadier).
    double? stabilityPct,

    /// Mean time to reach the movement target in milliseconds.
    double? movementDurationMs,
  }) = _SessionRecord;

  /// Share of trials answered correctly, 0-100.
  double get accuracyPct => trials == 0 ? 0 : correct / trials * 100;

  /// Incorrect, missed and premature responses as a share of trials, 0-100.
  double get errorRatePct =>
      trials == 0 ? 0 : (trials - correct) / trials * 100;

  double? get meanReactionMs => DescriptiveStats.mean(reactionTimesMs);
  double? get medianReactionMs => DescriptiveStats.median(reactionTimesMs);
}

/// Minimal participant view used by the dashboard. Full participant
/// management (Phase 2) extends this.
@freezed
abstract class ParticipantSummary with _$ParticipantSummary {
  const factory ParticipantSummary({
    required String code,
    required DateTime createdAt,
    required DataOrigin origin,
    String? ageGroup,
  }) = _ParticipantSummary;
}
