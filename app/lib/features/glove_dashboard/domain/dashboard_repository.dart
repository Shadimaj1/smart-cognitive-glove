import '../../../core/domain/research_enums.dart';
import '../../../core/domain/session_record.dart';

/// Raw records the dashboard is computed from.
class DashboardSourceData {
  const DashboardSourceData({
    required this.origin,
    required this.sessions,
    required this.participants,
    required this.experimentCount,
  });

  const DashboardSourceData.empty(this.origin)
      : sessions = const [],
        participants = const [],
        experimentCount = 0;

  final DataOrigin origin;
  final List<SessionRecord> sessions;
  final List<ParticipantSummary> participants;
  final int experimentCount;
}

/// Storage-agnostic access to dashboard data.
///
/// Implementations: `SimulatedDashboardRepository` (built-in simulator) and
/// `EmptyDashboardRepository` (hardware mode until local storage exists).
/// Phase 5 adds a persistent implementation backed by the local database.
abstract interface class DashboardRepository {
  Future<DashboardSourceData> loadSourceData();
}
