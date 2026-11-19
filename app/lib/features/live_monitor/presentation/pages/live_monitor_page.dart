import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/hardware/file_saver.dart';
import '../../../../core/hardware/glove_connection.dart';
import '../../../../core/hardware/sensor_csv.dart';
import '../../../../core/hardware/sensor_reading.dart';
import '../../../../core/providers/clock_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app/app_widgets.dart';
import '../../../../shared/widgets/charts/time_series_chart.dart';
import '../widgets/connection_panel.dart';

/// Real-time view of the glove's sensors (USB hardware or simulator).
///
/// The connection controller receives every sample; this page only samples
/// its buffers ~8 times per second, so a 50-200 Hz stream never floods the UI.
class LiveMonitorPage extends ConsumerStatefulWidget {
  const LiveMonitorPage({super.key});

  /// How much history the live charts show.
  static const window = Duration(seconds: 10);

  @override
  ConsumerState<LiveMonitorPage> createState() => _LiveMonitorPageState();
}

class _LiveMonitorPageState extends ConsumerState<LiveMonitorPage> {
  Timer? _refresh;
  bool _paused = false;
  List<SensorReading> _frame = const [];

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(const Duration(milliseconds: 125), (_) {
      if (!mounted || _paused) return;
      final buffer = ref.read(gloveConnectionProvider.notifier).liveBuffer;
      if (buffer.isEmpty && _frame.isEmpty) return;
      final cutoff = (buffer.isEmpty
              ? DateTime.now()
              : buffer.last.receivedAt)
          .subtract(LiveMonitorPage.window);
      setState(() {
        _frame = buffer.where((r) => r.receivedAt.isAfter(cutoff)).toList();
      });
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final conn = ref.watch(gloveConnectionProvider);
    final controller = ref.read(gloveConnectionProvider.notifier);
    final now = ref.watch(clockProvider)();
    final latest = _paused
        ? (_frame.isEmpty ? null : _frame.last)
        : conn.latest;

    final badge = !conn.isConnected && conn.received == 0
        ? null
        : StatusPill(
            label: conn.isHardware ? 'Hardware data' : 'Simulated data',
            tone: conn.isHardware ? StatusTone.success : StatusTone.simulated,
            icon: conn.isHardware ? Icons.sensors : Icons.science_outlined,
            dense: true,
          );

    return PageScaffold(
      title: 'Live Sensor Monitor',
      subtitle: 'MPU6050 accelerometer / gyroscope and flex-sensor streams',
      badge: badge,
      actions: [
        OutlinedButton.icon(
          onPressed: conn.received == 0 && _frame.isEmpty
              ? null
              : () => setState(() => _paused = !_paused),
          icon: Icon(_paused ? Icons.play_arrow : Icons.pause, size: 18),
          label: Text(_paused ? 'Resume view' : 'Pause view'),
        ),
        OutlinedButton.icon(
          onPressed: () {
            controller.resetData();
            setState(() => _frame = const []);
          },
          icon: const Icon(Icons.restart_alt, size: 18),
          label: const Text('Reset'),
        ),
        FilledButton.icon(
          onPressed: controller.recorded.isEmpty ? null : _export,
          icon: const Icon(Icons.download, size: 18),
          label: Text('Export CSV (${controller.recorded.length})'),
        ),
      ],
      children: [
        const ConnectionPanel(),
        _StatsRow(conn: conn, now: now),
        if (conn.isConnected && conn.device != null)
          _DeviceStreamControls(conn: conn),
        if (latest == null)
          const SectionCard(
            child: EmptyState(
              icon: Icons.sensors,
              title: 'No data yet',
              message: 'Connect the ESP32 over USB, or start the simulator to '
                  'see live values and charts.',
            ),
          )
        else ...[
          _LiveValues(reading: latest),
          _LiveCharts(frame: _frame, paused: _paused),
        ],
      ],
    );
  }

  Future<void> _export() async {
    final readings = ref.read(gloveConnectionProvider.notifier).recorded;
    final csv = SensorCsv.encode(readings);
    final origin = readings.isEmpty ? 'data' : readings.first.origin.name;
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final name = 'glove_${origin}_$stamp.csv';
    final saved = await saveTextFile(name, csv);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (saved) {
      messenger.showSnackBar(SnackBar(
          content: Text('Saved $name (${readings.length} readings)')));
    } else {
      await Clipboard.setData(ClipboardData(text: csv));
      messenger.showSnackBar(SnackBar(
          content: Text('Copied ${readings.length} readings as CSV to the '
              'clipboard (file download is not available on this platform)')));
    }
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.conn, required this.now});

  final GloveConnectionState conn;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final stale = conn.isStale(now);
    final quality = conn.qualityPct;
    return ResponsiveGrid(
      minItemWidth: 160,
      children: [
        MetricTile(
          label: 'Sampling rate',
          icon: Icons.speed,
          value: conn.sampleRateHz?.toStringAsFixed(1),
          unit: 'Hz',
          caption: conn.device == null
              ? 'Measured'
              : 'Configured ${conn.device!.sampleRateHz} Hz',
          emptyHint: 'Not streaming',
        ),
        MetricTile(
          label: 'Readings received',
          icon: Icons.download_done,
          value: conn.received == 0 ? null : '${conn.received}',
          caption: stale ? 'No data for > 1 s' : 'Valid samples',
          captionColor: stale ? c.warning : null,
          emptyHint: 'None yet',
        ),
        MetricTile(
          label: 'Data quality',
          icon: Icons.verified_outlined,
          value: quality?.toStringAsFixed(1),
          unit: '%',
          accent: quality == null
              ? null
              : (quality >= 99
                  ? c.success
                  : (quality >= 95 ? c.warning : c.error)),
          caption: '${conn.invalid} invalid · ${conn.dropped} dropped',
          emptyHint: 'No samples',
        ),
        MetricTile(
          label: 'Other lines',
          icon: Icons.notes,
          value: conn.received == 0 && conn.textLines == 0
              ? null
              : '${conn.textLines}',
          caption: conn.lastInvalidReason ?? 'Text / log lines ignored',
          emptyHint: 'None',
          accent: c.textSecondary,
        ),
      ],
    );
  }
}

class _DeviceStreamControls extends ConsumerWidget {
  const _DeviceStreamControls({required this.conn});

  final GloveConnectionState conn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(gloveConnectionProvider.notifier);
    final device = conn.device!;
    return SectionCard(
      title: 'Device streaming',
      subtitle: 'Commands sent to the ESP32 firmware',
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilledButton.tonalIcon(
            onPressed: () => controller.setStreaming(!device.streaming),
            icon: Icon(device.streaming ? Icons.stop : Icons.play_arrow,
                size: 18),
            label: Text(device.streaming ? 'Stop streaming' : 'Start streaming'),
          ),
          const Text('Sample rate'),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 25, label: Text('25 Hz')),
              ButtonSegment(value: 50, label: Text('50 Hz')),
              ButtonSegment(value: 100, label: Text('100 Hz')),
            ],
            selected: {
              if (const [25, 50, 100].contains(device.sampleRateHz))
                device.sampleRateHz,
            },
            emptySelectionAllowed: true,
            onSelectionChanged: (s) {
              if (s.isNotEmpty) controller.setSampleRate(s.first);
            },
          ),
        ],
      ),
    );
  }
}

class _LiveValues extends StatelessWidget {
  const _LiveValues({required this.reading});

  final SensorReading reading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget axisRow(String label, Vector3? v, String unit, int decimals) {
      return _ValueGroup(
        title: label,
        unit: unit,
        values: v == null
            ? const [('X', '—'), ('Y', '—'), ('Z', '—')]
            : [
                ('X', v.x.toStringAsFixed(decimals)),
                ('Y', v.y.toStringAsFixed(decimals)),
                ('Z', v.z.toStringAsFixed(decimals)),
              ],
        note: v == null ? 'MPU6050 not reporting' : null,
      );
    }

    return SectionCard(
      title: 'Live values',
      subtitle: 'Latest sample · device time '
          '${(reading.deviceTimestampMs / 1000).toStringAsFixed(2)} s'
          '${reading.sequence == null ? '' : ' · seq ${reading.sequence}'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xxl,
            runSpacing: AppSpacing.lg,
            children: [
              axisRow('Accelerometer', reading.accel, 'm/s²', 2),
              axisRow('Gyroscope', reading.gyro, '°/s', 1),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('FLEX SENSORS (RAW ADC 0-4095)',
              style: TextStyle(
                  color: c.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6)),
          const SizedBox(height: AppSpacing.sm),
          if (reading.flex.isEmpty)
            Text('No flex channels reported',
                style: TextStyle(color: c.textSecondary, fontSize: 13))
          else
            for (final e in reading.flex.entries)
              _FlexBar(name: e.key, raw: e.value),
        ],
      ),
    );
  }
}

class _ValueGroup extends StatelessWidget {
  const _ValueGroup({
    required this.title,
    required this.unit,
    required this.values,
    this.note,
  });

  final String title;
  final String unit;
  final List<(String, String)> values;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${title.toUpperCase()} ($unit)',
            style: TextStyle(
                color: c.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6)),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (axis, value) in values)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xl),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(axis,
                        style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 72,
                      child: Text(value,
                          textAlign: TextAlign.right,
                          style: AppTheme.mono(context, size: 18)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(note!,
                style: TextStyle(color: c.warning, fontSize: 12)),
          ),
      ],
    );
  }
}

class _FlexBar extends StatelessWidget {
  const _FlexBar({required this.name, required this.raw});

  final String name;
  final int raw;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(_label(name),
                style: TextStyle(color: c.textSecondary, fontSize: 13)),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: (raw / 4095).clamp(0, 1),
                minHeight: 8,
                backgroundColor: c.backgroundSecondary,
                color: c.accent,
              ),
            ),
          ),
          SizedBox(
            width: 64,
            child: Text('$raw',
                textAlign: TextAlign.right,
                style: AppTheme.mono(context, size: 15)),
          ),
        ],
      ),
    );
  }

  static String _label(String key) {
    final n = key.replaceAll(RegExp(r'\D'), '');
    return n.isEmpty ? key : 'Finger $n';
  }
}

class _LiveCharts extends StatelessWidget {
  const _LiveCharts({required this.frame, required this.paused});

  final List<SensorReading> frame;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final timeFmt = DateFormat('HH:mm:ss');
    String fmt(DateTime t) => timeFmt.format(t);

    List<TimePoint> axis(Vector3? Function(SensorReading) pick,
            double Function(Vector3) comp) =>
        [
          for (final r in frame)
            if (pick(r) case final v?) TimePoint(r.receivedAt, comp(v)),
        ];

    final flexKeys = <String>{for (final r in frame) ...r.flex.keys}.toList();
    final flexColors = [c.accent, c.accentSecondary, c.success, c.warning, c.error];
    final xyz = [c.error, c.success, c.accent];
    final pausedPill = paused
        ? const StatusPill(label: 'Paused', tone: StatusTone.warning, dense: true)
        : null;

    return ResponsiveGrid(
      minItemWidth: 420,
      maxColumns: 2,
      children: [
        SectionCard(
          title: 'Accelerometer',
          subtitle: 'm/s² · last ${LiveMonitorPage.window.inSeconds} s',
          trailing: pausedPill,
          child: TimeSeriesChart(
            height: 200,
            showDots: false,
            timeFormat: fmt,
            unit: ' m/s²',
            valueFormat: (v) => v.toStringAsFixed(1),
            series: [
              TimeSeries(name: 'X', color: xyz[0], points: axis((r) => r.accel, (v) => v.x)),
              TimeSeries(name: 'Y', color: xyz[1], points: axis((r) => r.accel, (v) => v.y)),
              TimeSeries(name: 'Z', color: xyz[2], points: axis((r) => r.accel, (v) => v.z)),
            ],
          ),
        ),
        SectionCard(
          title: 'Gyroscope',
          subtitle: '°/s · last ${LiveMonitorPage.window.inSeconds} s',
          trailing: pausedPill,
          child: TimeSeriesChart(
            height: 200,
            showDots: false,
            timeFormat: fmt,
            unit: ' °/s',
            valueFormat: (v) => v.toStringAsFixed(0),
            series: [
              TimeSeries(name: 'X', color: xyz[0], points: axis((r) => r.gyro, (v) => v.x)),
              TimeSeries(name: 'Y', color: xyz[1], points: axis((r) => r.gyro, (v) => v.y)),
              TimeSeries(name: 'Z', color: xyz[2], points: axis((r) => r.gyro, (v) => v.z)),
            ],
          ),
        ),
        SectionCard(
          title: 'Flex sensors',
          subtitle: 'Raw ADC · last ${LiveMonitorPage.window.inSeconds} s',
          trailing: pausedPill,
          child: TimeSeriesChart(
            height: 200,
            showDots: false,
            timeFormat: fmt,
            floor: 0,
            ceiling: 4095,
            series: [
              for (var i = 0; i < flexKeys.length; i++)
                TimeSeries(
                  name: _FlexBar._label(flexKeys[i]),
                  color: flexColors[i % flexColors.length],
                  points: [
                    for (final r in frame)
                      if (r.flex[flexKeys[i]] case final v?)
                        TimePoint(r.receivedAt, v.toDouble()),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
