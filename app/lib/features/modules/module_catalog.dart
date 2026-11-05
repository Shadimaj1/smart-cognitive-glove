import 'package:flutter/foundation.dart';

import '../../core/router/app_routes.dart';

/// Describes an application module and the development phase that delivers it.
///
/// Used by [PlannedModulePage] so routes for modules that are not built yet
/// show an honest roadmap instead of fake functionality.
@immutable
class ModuleInfo {
  const ModuleInfo({
    required this.path,
    required this.title,
    required this.summary,
    required this.phase,
    required this.capabilities,
  });

  final String path;
  final String title;
  final String summary;
  final String phase;
  final List<String> capabilities;
}

const Map<String, ModuleInfo> moduleCatalog = {
  AppRoutes.participants: ModuleInfo(
    path: AppRoutes.participants,
    title: 'Participants',
    summary:
        'Manage research participants with anonymous codes and only the data '
        'the study needs.',
    phase: 'Phase 2 - Core UI',
    capabilities: [
      'Add, edit and delete participants (with confirmation)',
      'Anonymous participant codes by default',
      'Search and filter',
      'Per-participant session history',
    ],
  ),
  AppRoutes.experiments: ModuleInfo(
    path: AppRoutes.experiments,
    title: 'Experiments',
    summary:
        'Define experiments, attach tasks and run the guided workflow from '
        'participant selection to saved results.',
    phase: 'Phase 2 - Core UI',
    capabilities: [
      'States: Draft, Ready, Running, Completed, Cancelled',
      'Task configuration per experiment',
      'Hardware check and calibration before start',
      'Results saved per session',
    ],
  ),
  AppRoutes.tasks: ModuleInfo(
    path: AppRoutes.tasks,
    title: 'Cognitive & Motor Tasks',
    summary:
        'Reusable task engine with scoring logic kept separate from the UI.',
    phase: 'Phase 3 - Task Engine',
    capabilities: [
      'Reaction Time Test (randomised delay, false-start detection)',
      'Finger Movement Task',
      'Coordination (sequence) Task',
      'Hold Position Task',
    ],
  ),
  AppRoutes.liveMonitor: ModuleInfo(
    path: AppRoutes.liveMonitor,
    title: 'Live Sensor Monitor',
    summary:
        'Real-time accelerometer, gyroscope and flex-sensor streams with '
        'quality indicators. Simulated data is always labelled.',
    phase: 'Phase 4 - Sensor System',
    capabilities: [
      'MPU6050 accel / gyro X, Y, Z',
      'Flex sensor channels (configurable count)',
      'Sampling frequency and data-quality indicators',
      'Start / stop / pause / reset / export',
    ],
  ),
  AppRoutes.calibration: ModuleInfo(
    path: AppRoutes.calibration,
    title: 'Calibration',
    summary:
        'Per-participant flex-sensor range capture and MPU6050 baseline '
        'offsets, recorded from real or simulated readings - never invented.',
    phase: 'Phase 5 - Calibration & Storage',
    capabilities: [
      'Record relaxed and fully bent values per finger',
      'Normalised 0-1 conversion from the captured range',
      'MPU6050 baseline / offset capture',
      'Calibration profiles saved locally',
    ],
  ),
  AppRoutes.history: ModuleInfo(
    path: AppRoutes.history,
    title: 'Session History',
    summary: 'Browse every recorded session and its raw measurements.',
    phase: 'Phase 6 - Analytics',
    capabilities: [
      'Filter by participant, experiment and date',
      'Session detail with task results',
      'Raw sensor data kept separate from calculated metrics',
    ],
  ),
  AppRoutes.analytics: ModuleInfo(
    path: AppRoutes.analytics,
    title: 'Analytics',
    summary:
        'Descriptive performance metrics and trends. No medical or '
        'diagnostic conclusions.',
    phase: 'Phase 6 - Analytics',
    capabilities: [
      'Mean / median / SD reaction time, accuracy, error rate',
      'Movement duration and stability',
      'Participant, session and experiment comparison',
      'Time-based charts',
    ],
  ),
  AppRoutes.reports: ModuleInfo(
    path: AppRoutes.reports,
    title: 'Reports',
    summary: 'Detailed session reports and CSV export.',
    phase: 'Phase 6 - Analytics',
    capabilities: [
      'Per-session report',
      'CSV export of metrics and raw readings',
      'Simulated data clearly marked in every export',
    ],
  ),
};
