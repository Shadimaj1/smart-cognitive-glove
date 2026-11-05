import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cognitive_glove/core/app_mode/data_source_mode.dart';
import 'package:smart_cognitive_glove/core/domain/research_enums.dart';
import 'package:smart_cognitive_glove/core/domain/session_record.dart';
import 'package:smart_cognitive_glove/core/providers/clock_provider.dart';
import 'package:smart_cognitive_glove/core/simulation/simulated_research_data.dart';
import 'package:smart_cognitive_glove/features/glove_dashboard/data/dashboard_repositories.dart';
import 'package:smart_cognitive_glove/features/glove_dashboard/domain/dashboard_aggregator.dart';
import 'package:smart_cognitive_glove/features/glove_dashboard/domain/dashboard_repository.dart';
import 'package:smart_cognitive_glove/features/glove_dashboard/domain/dashboard_snapshot.dart';
import 'package:smart_cognitive_glove/features/glove_dashboard/presentation/providers/dashboard_providers.dart';

final now = DateTime(2026, 11, 5, 12);

SessionRecord session(
  String id, {
  required DateTime at,
  String participant = 'P-001',
  List<double> rts = const [300, 320, 340],
  int trials = 4,
  int correct = 3,
  double? stability,
  TaskKind task = TaskKind.reactionTime,
}) =>
    SessionRecord(
      id: id,
      participantCode: participant,
      experimentName: 'Test protocol',
      task: task,
      startedAt: at,
      duration: const Duration(minutes: 3),
      origin: DataOrigin.simulated,
      trials: trials,
      correct: correct,
      missed: trials - correct,
      falseStarts: 0,
      reactionTimesMs: rts,
      stabilityPct: stability,
    );

DashboardSourceData source(List<SessionRecord> sessions) => DashboardSourceData(
      origin: DataOrigin.simulated,
      sessions: sessions,
      participants: [
        ParticipantSummary(
            code: 'P-001',
            createdAt: now.subtract(const Duration(days: 60)),
            origin: DataOrigin.simulated),
        ParticipantSummary(
            code: 'P-002',
            createdAt: now.subtract(const Duration(days: 2)),
            origin: DataOrigin.simulated),
        // Created "in the future" relative to now: must be ignored.
        ParticipantSummary(
            code: 'P-999',
            createdAt: now.add(const Duration(days: 1)),
            origin: DataOrigin.simulated),
      ],
      experimentCount: 2,
    );

void main() {
  group('SessionRecord', () {
    test('derived accuracy, error rate and RT statistics', () {
      final s = session('S-1', at: now, rts: [300, 310, 350], trials: 4, correct: 3);
      expect(s.accuracyPct, 75);
      expect(s.errorRatePct, 25);
      expect(s.meanReactionMs, closeTo(320, 1e-9));
      expect(s.medianReactionMs, 310);
    });
  });

  group('DashboardAggregator', () {
    test('splits current and previous period and computes metrics', () {
      final data = source([
        // Current 7-day window (includes today).
        session('S-1', at: now.subtract(const Duration(hours: 2)),
            rts: [300, 300], trials: 2, correct: 2),
        session('S-2', at: now.subtract(const Duration(days: 3)),
            rts: [400, 400], trials: 2, correct: 1, participant: 'P-002'),
        // Previous 7-day window.
        session('S-0', at: now.subtract(const Duration(days: 10)),
            rts: [500, 500], trials: 2, correct: 1),
        // Future session must be ignored.
        session('S-X', at: now.add(const Duration(hours: 1))),
      ]);

      final snap = DashboardAggregator.aggregate(data,
          range: DashboardRange.week, now: now);

      expect(snap.sessionsInPeriod, 2);
      expect(snap.sessionsAllTime, 3);
      expect(snap.totalParticipants, 2);
      expect(snap.totalExperiments, 2);
      expect(snap.meanReactionMs.current, 350);
      expect(snap.meanReactionMs.previous, 500);
      expect(snap.meanReactionMs.changePct, closeTo(-30, 1e-9));
      expect(snap.accuracyPct.current, 75); // 3 of 4 trials (pooled)
      expect(snap.accuracyPct.previous, 50);
      expect(snap.reactionTrend.length, 2); // two distinct days
      expect(snap.recentSessions.first.id, 'S-1');
      expect(snap.recentParticipants.first.code, 'P-002');
      expect(snap.sessionCountByParticipant, {'P-001': 2, 'P-002': 1});
    });

    test('daily trend is sorted and one point per day', () {
      final d = DateTime(2026, 11, 3, 9);
      final snap = DashboardAggregator.aggregate(
        source([
          session('A', at: d, rts: [300]),
          session('B', at: d.add(const Duration(hours: 3)), rts: [500]),
          session('C', at: d.subtract(const Duration(days: 1)), rts: [200]),
        ]),
        range: DashboardRange.week,
        now: now,
      );
      expect(snap.reactionTrend.map((p) => p.value).toList(), [200, 400]);
      expect(snap.reactionTrend.first.day.isBefore(snap.reactionTrend.last.day),
          isTrue);
    });

    test('empty source gives null metrics, not zeros', () {
      final snap = DashboardAggregator.aggregate(
          const DashboardSourceData.empty(DataOrigin.hardware),
          range: DashboardRange.month,
          now: now);
      expect(snap.isEmpty, isTrue);
      expect(snap.meanReactionMs.current, isNull);
      expect(snap.accuracyPct.current, isNull);
      expect(snap.accuracyPct.changePct, isNull);
      expect(snap.reactionTrend, isEmpty);
    });

    test('session performance is capped to the most recent sessions', () {
      final many = [
        for (var i = 0; i < 30; i++)
          session('S-$i', at: now.subtract(Duration(hours: i * 5))),
      ];
      final snap = DashboardAggregator.aggregate(source(many),
          range: DashboardRange.month, now: now);
      expect(snap.sessionPerformance.length,
          DashboardAggregator.sessionPerformanceCount);
      expect(snap.sessionPerformance.last.id, 'S-0'); // newest last
    });
  });

  group('SimulatedResearchData', () {
    test('is deterministic for the same seed and time', () {
      final a = SimulatedResearchData(now: now);
      final b = SimulatedResearchData(now: now);
      expect(a.sessions.length, b.sessions.length);
      expect(a.sessions.first, b.sessions.first);
      expect(a.sessions.last, b.sessions.last);
    });

    test('produces plausible, clearly simulated records', () {
      final data = SimulatedResearchData(now: now);
      expect(data.participants, isNotEmpty);
      expect(data.sessions.length, greaterThan(50));
      for (final s in data.sessions) {
        expect(s.origin, DataOrigin.simulated);
        expect(s.startedAt.isAfter(now), isFalse);
        expect(s.correct, inInclusiveRange(0, s.trials));
        expect(s.reactionTimesMs.every((rt) => rt >= 160 && rt < 1500),
            isTrue);
        if (s.stabilityPct != null) {
          expect(s.stabilityPct, inInclusiveRange(0, 100));
        }
      }
      final allRts = data.sessions.expand((s) => s.reactionTimesMs).toList();
      final mean = allRts.reduce((a, b) => a + b) / allRts.length;
      expect(mean, inInclusiveRange(250, 450));
      expect(data.participants.every((p) => p.origin.isSimulated), isTrue);
    });
  });

  group('dashboard providers', () {
    test('simulation mode yields simulated snapshot', () async {
      final container = ProviderContainer(
          overrides: [clockProvider.overrideWithValue(() => now)]);
      addTearDown(container.dispose);

      final snap = await container.read(dashboardSnapshotProvider.future);
      expect(snap.origin, DataOrigin.simulated);
      expect(snap.sessionsAllTime, greaterThan(0));
      expect(snap.range, DashboardRange.month);
    });

    test('range selection recomputes the snapshot', () async {
      final container = ProviderContainer(
          overrides: [clockProvider.overrideWithValue(() => now)]);
      addTearDown(container.dispose);

      final month = await container.read(dashboardSnapshotProvider.future);
      container
          .read(dashboardRangeProvider.notifier)
          .select(DashboardRange.week);
      final week = await container.read(dashboardSnapshotProvider.future);
      expect(week.range, DashboardRange.week);
      expect(week.sessionsInPeriod, lessThanOrEqualTo(month.sessionsInPeriod));
    });

    test('hardware mode uses the empty repository (no fake data)', () async {
      final container = ProviderContainer(overrides: [
        clockProvider.overrideWithValue(() => now),
        hardwareTransportAvailableProvider.overrideWithValue(true),
      ]);
      addTearDown(container.dispose);

      container
          .read(dataSourceModeProvider.notifier)
          .select(DataSourceMode.hardware);
      expect(container.read(dashboardRepositoryProvider),
          isA<EmptyDashboardRepository>());
      final snap = await container.read(dashboardSnapshotProvider.future);
      expect(snap.origin, DataOrigin.hardware);
      expect(snap.isEmpty, isTrue);
    });
  });
}
