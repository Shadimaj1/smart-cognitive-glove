import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/hardware/glove_connection.dart';
import '../../../../core/hardware/sensor_transport.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app/app_widgets.dart';
import '../../domain/dashboard_snapshot.dart';

/// The six summary cards at the top of the dashboard.
class DashboardMetrics extends StatelessWidget {
  const DashboardMetrics({super.key, required this.snapshot});

  final DashboardSnapshot snapshot;

  /// "−4.2% vs prev. 30d", coloured by whether the change is an
  /// improvement. [lowerIsBetter] for reaction time.
  static (String, Color?) changeCaption(
      PeriodMetric m, DashboardRange range, AppColors c,
      {bool lowerIsBetter = false}) {
    final change = m.changePct;
    if (change == null) return ('No previous period to compare', null);
    final improved = lowerIsBetter ? change < 0 : change > 0;
    final color = change.abs() < 0.5
        ? c.textSecondary
        : (improved ? c.success : c.warning);
    return ('${Fmt.change(change)} vs prev. ${range.shortLabel}', color);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = snapshot;
    final (rtCaption, rtColor) =
        changeCaption(s.meanReactionMs, s.range, c, lowerIsBetter: true);
    final (accCaption, accColor) = changeCaption(s.accuracyPct, s.range, c);

    return ResponsiveGrid(
      minItemWidth: 170,
      children: [
        MetricTile(
          label: 'Participants',
          icon: Icons.badge_outlined,
          value: s.totalParticipants == 0 ? null : Fmt.count(s.totalParticipants),
          caption: 'Anonymous codes',
          emptyHint: 'No participants yet',
        ),
        MetricTile(
          label: 'Sessions',
          icon: Icons.event_note,
          value: s.sessionsAllTime == 0 ? null : Fmt.count(s.sessionsAllTime),
          caption: '${s.sessionsInPeriod} in last ${s.range.label}',
          emptyHint: 'No sessions yet',
        ),
        MetricTile(
          label: 'Avg reaction time',
          icon: Icons.timer_outlined,
          value: s.meanReactionMs.current == null
              ? null
              : Fmt.ms(s.meanReactionMs.current),
          unit: 'ms',
          caption: rtCaption,
          captionColor: rtColor,
          accent: c.accentSecondary,
          emptyHint: 'No reaction trials in period',
        ),
        MetricTile(
          label: 'Avg accuracy',
          icon: Icons.track_changes,
          value: s.accuracyPct.current == null
              ? null
              : Fmt.pct(s.accuracyPct.current),
          unit: '%',
          caption: accCaption,
          captionColor: accColor,
          accent: c.success,
          emptyHint: 'No trials in period',
        ),
        MetricTile(
          label: 'Experiments',
          icon: Icons.science_outlined,
          value: s.totalExperiments == 0 ? null : Fmt.count(s.totalExperiments),
          caption: 'Defined protocols',
          emptyHint: 'No experiments yet',
        ),
        _DeviceTile(simulatedData: s.origin.isSimulated),
      ],
    );
  }
}

/// Device card driven by the live glove connection.
class _DeviceTile extends ConsumerWidget {
  const _DeviceTile({required this.simulatedData});

  final bool simulatedData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final conn = ref.watch(gloveConnectionProvider);
    final hardware = conn.isConnected && conn.kind == TransportKind.usbSerial;
    final simulator = conn.isConnected && conn.kind == TransportKind.simulator;

    if (hardware) {
      return MetricTile(
        label: 'Device',
        icon: Icons.usb,
        value: 'Connected',
        caption: conn.device?.firmware ?? conn.portLabel ?? 'ESP32',
        monospaceValue: false,
        accent: c.success,
      );
    }
    return MetricTile(
      label: 'Device',
      icon: simulatedData || simulator ? Icons.science_outlined : Icons.usb_off,
      value: simulatedData || simulator ? 'Simulator' : 'Offline',
      caption: 'No ESP32 connected',
      monospaceValue: false,
      accent: simulatedData || simulator ? c.accentSecondary : c.textSecondary,
    );
  }
}
