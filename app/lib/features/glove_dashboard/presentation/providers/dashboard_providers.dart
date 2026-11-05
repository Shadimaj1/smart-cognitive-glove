import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/app_mode/data_source_mode.dart';
import '../../../../core/providers/clock_provider.dart';
import '../../../../core/simulation/simulated_research_data.dart';
import '../../data/dashboard_repositories.dart';
import '../../domain/dashboard_aggregator.dart';
import '../../domain/dashboard_repository.dart';
import '../../domain/dashboard_snapshot.dart';

/// Simulator instance shared by all simulated repositories. Generated once
/// per app run so numbers stay stable while navigating.
final simulatedResearchDataProvider = Provider<SimulatedResearchData>((ref) {
  return SimulatedResearchData(now: ref.watch(clockProvider)());
});

/// Picks the repository for the active data-source mode (dependency
/// injection point; tests override this provider).
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final mode = ref.watch(dataSourceModeProvider);
  switch (mode) {
    case DataSourceMode.simulation:
      return SimulatedDashboardRepository(
          ref.watch(simulatedResearchDataProvider));
    case DataSourceMode.hardware:
      return const EmptyDashboardRepository();
  }
});

final dashboardSourceProvider = FutureProvider<DashboardSourceData>((ref) {
  return ref.watch(dashboardRepositoryProvider).loadSourceData();
});

/// Selected dashboard time window.
class DashboardRangeController extends Notifier<DashboardRange> {
  @override
  DashboardRange build() => DashboardRange.month;

  void select(DashboardRange range) => state = range;
}

final dashboardRangeProvider =
    NotifierProvider<DashboardRangeController, DashboardRange>(
  DashboardRangeController.new,
);

/// The calculated dashboard for the selected range.
final dashboardSnapshotProvider = FutureProvider<DashboardSnapshot>((ref) async {
  final source = await ref.watch(dashboardSourceProvider.future);
  final range = ref.watch(dashboardRangeProvider);
  final now = ref.watch(clockProvider)();
  return DashboardAggregator.aggregate(source, range: range, now: now);
});
