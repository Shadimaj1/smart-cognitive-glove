import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app/app_widgets.dart';
import '../widgets/device_status_panel.dart';

/// Main dashboard.
///
/// Phase 1 renders the layout with honest empty states: there is no
/// persistence or sensor pipeline yet, so every metric shows "no data"
/// instead of invented numbers. Phase 2 connects the summary cards and
/// charts to repositories (simulated data clearly labelled).
class GloveDashboardPage extends StatelessWidget {
  const GloveDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;

    return PageScaffold(
      title: 'Dashboard',
      subtitle: 'Motor and cognitive-task measurement overview',
      badge: const DataSourceBadge(dense: true),
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.go(AppRoutes.participants),
          icon: const Icon(Icons.person_add_alt, size: 18),
          label: const Text('Add Participant'),
        ),
        FilledButton.icon(
          onPressed: () => context.go(AppRoutes.experiments),
          icon: const Icon(Icons.play_arrow_rounded, size: 18),
          label: const Text('Start New Experiment'),
        ),
      ],
      children: [
        ResponsiveGrid(
          minItemWidth: 170,
          children: [
            const MetricTile(
                label: 'Participants', icon: Icons.badge_outlined),
            const MetricTile(label: 'Sessions', icon: Icons.event_note),
            MetricTile(
              label: 'Avg reaction time',
              icon: Icons.timer_outlined,
              unit: 'ms',
              accent: c.accentSecondary,
            ),
            MetricTile(
              label: 'Avg accuracy',
              icon: Icons.track_changes,
              unit: '%',
              accent: c.success,
            ),
            const MetricTile(
                label: 'Experiments', icon: Icons.science_outlined),
            MetricTile(
              label: 'Device',
              icon: Icons.usb_off,
              value: 'Offline',
              caption: 'No ESP32 connected',
              monospaceValue: false,
              accent: c.textSecondary,
            ),
          ],
        ),
        LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 980;
          const trends = SectionCard(
            title: 'Performance trends',
            subtitle:
                'Reaction time, accuracy, session and motor-performance trends',
            child: EmptyState(
              icon: Icons.show_chart,
              title: 'No sessions recorded yet',
              message: 'Charts appear here once experiment sessions have been '
                  'recorded. Results from simulated sessions are labelled as '
                  'simulated.',
            ),
          );
          const device = DeviceStatusPanel();
          if (!wide) {
            return const Column(
              children: [trends, SizedBox(height: AppSpacing.lg), device],
            );
          }
          return const IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: trends),
                SizedBox(width: AppSpacing.lg),
                Expanded(flex: 2, child: device),
              ],
            ),
          );
        }),
        const ResponsiveGrid(
          minItemWidth: 300,
          maxColumns: 3,
          children: [
            SectionCard(
              title: 'Recent sessions',
              child: EmptyState(
                  icon: Icons.event_note, title: 'No sessions yet'),
            ),
            SectionCard(
              title: 'Recent participants',
              child: EmptyState(
                  icon: Icons.badge_outlined, title: 'No participants yet'),
            ),
            SectionCard(
              title: 'Device connections',
              child: EmptyState(
                  icon: Icons.usb, title: 'No device connections recorded'),
            ),
          ],
        ),
        const SectionCard(
          title: 'Quick actions',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _QuickAction(
                icon: Icons.play_arrow_rounded,
                label: 'Start New Experiment',
                path: AppRoutes.experiments,
              ),
              _QuickAction(
                icon: Icons.person_add_alt,
                label: 'Add Participant',
                path: AppRoutes.participants,
              ),
              _QuickAction(
                icon: Icons.usb,
                label: 'Connect Device',
                path: AppRoutes.liveMonitor,
              ),
              _QuickAction(
                icon: Icons.insights,
                label: 'View Analytics',
                path: AppRoutes.analytics,
              ),
            ],
          ),
        ),
        Text(
          'Smart Cognitive Glove measures hand movement and task performance. '
          'It does not measure brain activity and does not provide medical '
          'diagnoses.',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: c.textMuted),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.path,
  });

  final IconData icon;
  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => context.go(path),
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}
