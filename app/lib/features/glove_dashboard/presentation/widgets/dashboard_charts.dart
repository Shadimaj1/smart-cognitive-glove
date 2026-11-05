import 'package:flutter/material.dart';

import '../../../../core/domain/research_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app/app_widgets.dart';
import '../../../../shared/widgets/charts/bar_chart.dart';
import '../../../../shared/widgets/charts/time_series_chart.dart';
import '../../domain/dashboard_snapshot.dart';

/// Consistent colour per task type across charts and lists.
Color taskColor(TaskKind task, AppColors c) {
  switch (task) {
    case TaskKind.reactionTime:
      return c.accent;
    case TaskKind.fingerMovement:
      return c.accentSecondary;
    case TaskKind.coordination:
      return c.success;
    case TaskKind.holdPosition:
      return c.warning;
  }
}

List<TimePoint> _points(List<TrendPoint> trend) =>
    [for (final p in trend) TimePoint(p.day, p.value)];

/// The four dashboard charts, laid out 2x2 on wide screens.
class DashboardCharts extends StatelessWidget {
  const DashboardCharts({super.key, required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = snapshot;
    final simulated = s.origin.isSimulated
        ? const StatusPill(
            label: 'Simulated', tone: StatusTone.simulated, dense: true)
        : null;

    return ResponsiveGrid(
      minItemWidth: 420,
      maxColumns: 2,
      children: [
        SectionCard(
          title: 'Reaction time trend',
          subtitle: 'Daily mean of all trials · median '
              '${Fmt.ms(s.medianReactionMs.current)} ms · '
              'SD ${Fmt.ms(s.reactionSdMs.current)} ms',
          trailing: simulated,
          child: TimeSeriesChart(
            series: [
              TimeSeries(
                  name: 'Mean RT',
                  color: c.accentSecondary,
                  points: _points(s.reactionTrend)),
            ],
            unit: ' ms',
            semanticLabel: 'Daily mean reaction time chart',
          ),
        ),
        SectionCard(
          title: 'Accuracy over time',
          subtitle: 'Correct responses / trials per day',
          trailing: simulated,
          child: TimeSeriesChart(
            series: [
              TimeSeries(
                  name: 'Accuracy',
                  color: c.success,
                  points: _points(s.accuracyTrend)),
            ],
            unit: '%',
            ceiling: 100,
            valueFormat: (v) => v.toStringAsFixed(v % 1 == 0 ? 0 : 1),
            semanticLabel: 'Daily accuracy chart',
          ),
        ),
        SectionCard(
          title: 'Session performance',
          subtitle: 'Accuracy of the last ${s.sessionPerformance.length} '
              'sessions, coloured by task',
          trailing: simulated,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ChartLegend(entries: [
                for (final t in TaskKind.values) (t.label, taskColor(t, c)),
              ]),
              const SizedBox(height: 8),
              SimpleBarChart(
                height: 196,
                ceiling: 100,
                valueFormat: (v) => v.toStringAsFixed(0),
                semanticLabel: 'Accuracy per recent session',
                bars: [
                  for (final r in s.sessionPerformance)
                    BarItem(
                      value: r.accuracyPct,
                      color: taskColor(r.task, c),
                      tooltip: [
                        '${r.id} · ${r.participantCode} · '
                            '${Fmt.dayTime(r.startedAt)}',
                        r.task.label,
                        'Accuracy ${Fmt.pct(r.accuracyPct)}%',
                        if (r.meanReactionMs != null)
                          'Mean RT ${Fmt.ms(r.meanReactionMs)} ms',
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'Motor performance trends',
          subtitle: 'Finger-movement accuracy · hold stability '
              '${Fmt.pct(s.stabilityPct.current)}% avg',
          trailing: simulated,
          child: TimeSeriesChart(
            series: [
              TimeSeries(
                  name: 'Movement accuracy',
                  color: c.accent,
                  points: _points(s.movementAccuracyTrend)),
              TimeSeries(
                  name: 'Stability',
                  color: c.warning,
                  points: _points(s.stabilityTrend)),
            ],
            unit: '%',
            ceiling: 100,
            valueFormat: (v) => v.toStringAsFixed(v % 1 == 0 ? 0 : 1),
            semanticLabel: 'Motor performance chart',
          ),
        ),
      ],
    );
  }
}
