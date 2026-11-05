import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/clock_provider.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app/app_widgets.dart';
import '../../domain/dashboard_snapshot.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_charts.dart';
import '../widgets/dashboard_metrics.dart';
import '../widgets/device_status_panel.dart';
import '../widgets/recent_activity.dart';
import '../widgets/simulated_data_banner.dart';

/// Main dashboard: summary metrics, trend charts, recent activity, device
/// status and quick actions.
///
/// All numbers come from [dashboardSnapshotProvider]; this widget only lays
/// them out. In simulation mode every section is labelled as simulated.
class GloveDashboardPage extends ConsumerWidget {
  const GloveDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(dashboardSnapshotProvider);
    final range = ref.watch(dashboardRangeProvider);
    final compact = MediaQuery.sizeOf(context).width < 600;

    final List<Widget> body;
    if (snapshot.hasValue) {
      body = _content(context, ref, snapshot.requireValue);
    } else if (snapshot.hasError) {
      body = [
        SectionCard(
          child: EmptyState(
            icon: Icons.error_outline,
            title: 'Dashboard data could not be loaded',
            message: '${snapshot.error}',
            action: OutlinedButton.icon(
              onPressed: () => ref.invalidate(dashboardSourceProvider),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
            ),
          ),
        ),
      ];
    } else {
      body = const [_LoadingView()];
    }

    return PageScaffold(
      title: 'Dashboard',
      subtitle: 'Motor and cognitive-task measurement overview',
      badge: const DataSourceBadge(dense: true),
      actions: [
        SegmentedButton<DashboardRange>(
          showSelectedIcon: false,
          segments: [
            for (final r in DashboardRange.values)
              ButtonSegment(
                  value: r,
                  label: Text(compact ? r.shortLabel : r.label),
                  tooltip: r.label),
          ],
          selected: {range},
          onSelectionChanged: (s) =>
              ref.read(dashboardRangeProvider.notifier).select(s.first),
        ),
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
      children: body,
    );
  }

  List<Widget> _content(
      BuildContext context, WidgetRef ref, DashboardSnapshot s) {
    final now = ref.watch(clockProvider)();
    final c = context.colors;

    return [
      if (s.origin.isSimulated) const SimulatedDataBanner(),
      DashboardMetrics(snapshot: s),
      if (s.isEmpty)
        const SectionCard(
          title: 'Performance trends',
          child: EmptyState(
            icon: Icons.show_chart,
            title: 'No recorded sessions yet',
            message: 'Charts appear once real experiment sessions have been '
                'recorded and saved. Switch to Simulation mode in Settings to '
                'preview the dashboard with simulated data.',
          ),
        )
      else
        DashboardCharts(snapshot: s),
      _TwoColumn(
        breakpoint: 980,
        left: RecentSessionsCard(sessions: s.recentSessions, now: now),
        right: const DeviceStatusPanel(),
      ),
      ResponsiveGrid(
        minItemWidth: 320,
        maxColumns: 3,
        children: [
          RecentParticipantsCard(
            participants: s.recentParticipants,
            sessionCounts: s.sessionCountByParticipant,
            now: now,
          ),
          const DeviceConnectionsCard(),
          const _QuickActionsCard(),
        ],
      ),
      Text(
        'Smart Cognitive Glove measures hand movement and task performance. '
        'It does not measure brain activity and does not provide medical '
        'diagnoses.',
        style:
            Theme.of(context).textTheme.bodySmall?.copyWith(color: c.textMuted),
      ),
    ];
  }
}

/// Side-by-side (3:2) above [breakpoint], stacked below.
class _TwoColumn extends StatelessWidget {
  const _TwoColumn({
    required this.left,
    required this.right,
    this.breakpoint = 980,
  });

  final Widget left;
  final Widget right;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < breakpoint) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [left, const SizedBox(height: AppSpacing.lg), right],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: left),
            const SizedBox(width: AppSpacing.lg),
            Expanded(flex: 2, child: right),
          ],
        ),
      );
    });
  }
}

class _QuickActionsCard extends StatelessWidget {
  const _QuickActionsCard();

  @override
  Widget build(BuildContext context) {
    Widget action(IconData icon, String label, String path) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              minimumSize: const Size.fromHeight(42),
            ),
            onPressed: () => context.go(path),
            icon: Icon(icon, size: 18),
            label: Text(label),
          ),
        );

    return SectionCard(
      title: 'Quick actions',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          action(Icons.play_arrow_rounded, 'Start New Experiment',
              AppRoutes.experiments),
          action(Icons.person_add_alt, 'Add Participant',
              AppRoutes.participants),
          action(Icons.usb, 'Connect Device', AppRoutes.liveMonitor),
          action(Icons.insights, 'View Analytics', AppRoutes.analytics),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    Widget block(double h) => Card(child: SizedBox(height: h));
    return Column(
      children: [
        ResponsiveGrid(
          minItemWidth: 170,
          children: [for (var i = 0; i < 6; i++) block(118)],
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 260,
          child: Card(
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: context.colors.accent),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
