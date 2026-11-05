import '../../../core/domain/research_enums.dart';
import '../../../core/simulation/simulated_research_data.dart';
import '../domain/dashboard_repository.dart';

/// Dashboard data produced by the built-in simulator. Clearly simulated.
class SimulatedDashboardRepository implements DashboardRepository {
  SimulatedDashboardRepository(this._data);

  final SimulatedResearchData _data;

  @override
  Future<DashboardSourceData> loadSourceData() async {
    return DashboardSourceData(
      origin: DataOrigin.simulated,
      sessions: _data.sessions,
      participants: _data.participants,
      experimentCount: _data.experimentCount,
    );
  }
}

/// Used in hardware mode until persistent storage exists (Phase 5): there are
/// no recorded real sessions yet, so it honestly returns nothing.
class EmptyDashboardRepository implements DashboardRepository {
  const EmptyDashboardRepository();

  @override
  Future<DashboardSourceData> loadSourceData() async =>
      const DashboardSourceData.empty(DataOrigin.hardware);
}
