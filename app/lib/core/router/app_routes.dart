import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Route paths for the main application modules.
abstract final class AppRoutes {
  static const dashboard = '/dashboard';
  static const participants = '/participants';
  static const experiments = '/experiments';
  static const tasks = '/tasks';
  static const liveMonitor = '/monitor';
  static const calibration = '/calibration';
  static const history = '/history';
  static const analytics = '/analytics';
  static const reports = '/reports';
  static const settings = '/settings';

  /// Entry point of the original starter-template showcase (kept for
  /// reference; reachable from Settings > Developer).
  static const starterShowcase = '/home';
  static const starterDashboard = '/showcase/dashboard';
}

/// Sidebar section a destination belongs to.
enum NavGroup { overview, research, hardware, data, system }

/// A primary navigation destination shown in the sidebar / drawer.
@immutable
class AppDestination {
  const AppDestination({
    required this.path,
    required this.group,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String path;
  final NavGroup group;
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations l10n) label;

  bool matches(String location) =>
      location == path || location.startsWith('$path/');
}

String navGroupLabel(NavGroup group, AppLocalizations l10n) {
  switch (group) {
    case NavGroup.overview:
      return l10n.navGroupOverview;
    case NavGroup.research:
      return l10n.navGroupResearch;
    case NavGroup.hardware:
      return l10n.navGroupHardware;
    case NavGroup.data:
      return l10n.navGroupData;
    case NavGroup.system:
      return l10n.navGroupSystem;
  }
}

/// Ordered list of the ten main modules.
final List<AppDestination> appDestinations = [
  AppDestination(
    path: AppRoutes.dashboard,
    group: NavGroup.overview,
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard,
    label: (l) => l.dashboard,
  ),
  AppDestination(
    path: AppRoutes.participants,
    group: NavGroup.research,
    icon: Icons.badge_outlined,
    selectedIcon: Icons.badge,
    label: (l) => l.navParticipants,
  ),
  AppDestination(
    path: AppRoutes.experiments,
    group: NavGroup.research,
    icon: Icons.science_outlined,
    selectedIcon: Icons.science,
    label: (l) => l.navExperiments,
  ),
  AppDestination(
    path: AppRoutes.tasks,
    group: NavGroup.research,
    icon: Icons.touch_app_outlined,
    selectedIcon: Icons.touch_app,
    label: (l) => l.navTasks,
  ),
  AppDestination(
    path: AppRoutes.liveMonitor,
    group: NavGroup.hardware,
    icon: Icons.monitor_heart_outlined,
    selectedIcon: Icons.monitor_heart,
    label: (l) => l.navLiveMonitor,
  ),
  AppDestination(
    path: AppRoutes.calibration,
    group: NavGroup.hardware,
    icon: Icons.tune_outlined,
    selectedIcon: Icons.tune,
    label: (l) => l.navCalibration,
  ),
  AppDestination(
    path: AppRoutes.history,
    group: NavGroup.data,
    icon: Icons.history_outlined,
    selectedIcon: Icons.history,
    label: (l) => l.navHistory,
  ),
  AppDestination(
    path: AppRoutes.analytics,
    group: NavGroup.data,
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights,
    label: (l) => l.navAnalytics,
  ),
  AppDestination(
    path: AppRoutes.reports,
    group: NavGroup.data,
    icon: Icons.description_outlined,
    selectedIcon: Icons.description,
    label: (l) => l.navReports,
  ),
  AppDestination(
    path: AppRoutes.settings,
    group: NavGroup.system,
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: (l) => l.settings,
  ),
];

/// Index of the destination matching [location], or null (e.g. starter
/// showcase pages, which are not part of the main navigation).
int? destinationIndexFor(String location) {
  for (var i = 0; i < appDestinations.length; i++) {
    if (appDestinations[i].matches(location)) return i;
  }
  return null;
}
