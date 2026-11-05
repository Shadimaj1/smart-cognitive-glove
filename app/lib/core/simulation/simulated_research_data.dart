import 'dart:math' as math;

import '../domain/research_enums.dart';
import '../domain/session_record.dart';

/// Deterministic generator of realistic-looking research records for UI
/// development and demos.
///
/// Everything produced here is marked [DataOrigin.simulated]. The numbers are
/// plausible (simple reaction times ~250-450 ms, small practice effect,
/// occasional misses and false starts) but are NOT measurements and must
/// never be reported as research results.
///
/// The same [seed] and [now] always produce the same data, which keeps the
/// dashboard stable between launches and makes tests reproducible.
class SimulatedResearchData {
  SimulatedResearchData({required this.now, this.seed = 2026, this.days = 120});

  final DateTime now;
  final int seed;

  /// How many days of history to generate.
  final int days;

  static const experiments = [
    'Baseline Motor Assessment',
    'Reaction Time Protocol A',
    'Fine Motor Coordination',
    'Grip Stability Study',
  ];

  static const _ageGroups = ['18-24', '25-34', '35-44', '45-54', '55-64'];

  late final _Generated _data = _generate();

  List<ParticipantSummary> get participants => _data.participants;
  List<SessionRecord> get sessions => _data.sessions;
  int get experimentCount => experiments.length;

  _Generated _generate() {
    final rng = math.Random(seed);
    final today = DateTime(now.year, now.month, now.day);
    final start = today.subtract(Duration(days: days - 1));

    // Participants join progressively; each has a personal baseline.
    const participantCount = 14;
    final participants = <ParticipantSummary>[];
    final baselines = <String, _Baseline>{};
    for (var i = 0; i < participantCount; i++) {
      final joinedDay = (i * (days - 10) / participantCount).round();
      final code = 'P-${(i + 1).toString().padLeft(3, '0')}';
      participants.add(ParticipantSummary(
        code: code,
        createdAt: start.add(Duration(days: joinedDay, hours: 9 + rng.nextInt(8))),
        origin: DataOrigin.simulated,
        ageGroup: _ageGroups[rng.nextInt(_ageGroups.length)],
      ));
      baselines[code] = _Baseline(
        reactionMs: 285 + rng.nextDouble() * 95,
        jitterMs: 32 + rng.nextDouble() * 22,
        motorAccuracy: 80 + rng.nextDouble() * 10,
        stability: 72 + rng.nextDouble() * 14,
      );
    }

    final sessions = <SessionRecord>[];
    var sessionNo = 1;
    for (var d = 0; d < days; d++) {
      final day = start.add(Duration(days: d));
      // Fewer sessions at weekends.
      final weekend = day.weekday >= DateTime.saturday;
      if (rng.nextDouble() > (weekend ? 0.2 : 0.7)) continue;
      final count = 1 + rng.nextInt(weekend ? 1 : 3);
      final available = participants
          .where((p) => !p.createdAt.isAfter(day.add(const Duration(hours: 23))))
          .toList();
      if (available.isEmpty) continue;

      for (var k = 0; k < count; k++) {
        final p = available[rng.nextInt(available.length)];
        final base = baselines[p.code]!;
        final startedAt = day.add(Duration(
            hours: 9 + rng.nextInt(8), minutes: rng.nextInt(60)));
        if (startedAt.isAfter(now)) continue;

        // Practice effect: ~0.12 ms faster per study day, capped.
        final practice = math.min(d * 0.12, 18.0);
        final task = TaskKind.values[rng.nextInt(TaskKind.values.length)];
        const trials = 20;
        final rts = <double>[];
        var missed = 0;
        var falseStarts = 0;
        var errors = 0;
        for (var t = 0; t < trials; t++) {
          final roll = rng.nextDouble();
          if (roll < 0.025) {
            missed++;
            continue;
          }
          if (roll < 0.05) {
            falseStarts++;
            continue;
          }
          if (roll < 0.08) {
            errors++;
            continue;
          }
          // Right-skewed RT distribution (normal core + exponential tail).
          final rt = base.reactionMs -
              practice +
              _gaussian(rng) * base.jitterMs +
              _exponential(rng, 28);
          rts.add(double.parse(math.max(160, rt).toStringAsFixed(1)));
        }
        final correct = trials - missed - falseStarts - errors;
        final measuresMovement = task != TaskKind.reactionTime;

        sessions.add(SessionRecord(
          id: 'S-${(sessionNo++).toString().padLeft(4, '0')}',
          participantCode: p.code,
          experimentName: experiments[rng.nextInt(experiments.length)],
          task: task,
          startedAt: startedAt,
          duration: Duration(seconds: 150 + rng.nextInt(240)),
          origin: DataOrigin.simulated,
          trials: trials,
          correct: correct,
          missed: missed,
          falseStarts: falseStarts,
          reactionTimesMs: rts,
          movementAccuracyPct: measuresMovement
              ? _clamp(base.motorAccuracy + practice * 0.2 + _gaussian(rng) * 4,
                  50, 99.5)
              : null,
          stabilityPct: task == TaskKind.holdPosition ||
                  task == TaskKind.fingerMovement
              ? _clamp(base.stability + practice * 0.25 + _gaussian(rng) * 5,
                  40, 99)
              : null,
          movementDurationMs: measuresMovement
              ? _clamp(820 - practice * 3 + _gaussian(rng) * 90, 420, 1400)
              : null,
        ));
      }
    }
    return _Generated(participants, sessions);
  }

  static double _gaussian(math.Random rng) {
    // Box-Muller transform.
    final u1 = math.max(rng.nextDouble(), 1e-12);
    final u2 = rng.nextDouble();
    return math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
  }

  static double _exponential(math.Random rng, double mean) =>
      -mean * math.log(math.max(rng.nextDouble(), 1e-12));

  static double _clamp(double v, double lo, double hi) =>
      double.parse(v.clamp(lo, hi).toStringAsFixed(1));
}

class _Baseline {
  const _Baseline({
    required this.reactionMs,
    required this.jitterMs,
    required this.motorAccuracy,
    required this.stability,
  });
  final double reactionMs;
  final double jitterMs;
  final double motorAccuracy;
  final double stability;
}

class _Generated {
  const _Generated(this.participants, this.sessions);
  final List<ParticipantSummary> participants;
  final List<SessionRecord> sessions;
}
