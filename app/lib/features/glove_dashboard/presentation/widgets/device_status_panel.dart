import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/hardware/glove_connection.dart';
import '../../../../core/hardware/sensor_transport.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app/app_widgets.dart';

/// Hardware status overview, driven by the live glove connection.
///
/// Reports only what the connection actually knows: "Connected" appears only
/// for a real USB connection; simulator sessions are labelled as such.
class DeviceStatusPanel extends ConsumerWidget {
  const DeviceStatusPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(gloveConnectionProvider);
    final hardware = conn.isConnected && conn.kind == TransportKind.usbSerial;
    final simulator = conn.isConnected && conn.kind == TransportKind.simulator;
    final device = hardware ? conn.device : null;
    final latest = hardware ? conn.latest : null;

    final (espLabel, espTone) = switch (conn.status) {
      ConnectionStatus.connected when hardware => (
          'Connected',
          StatusTone.success
        ),
      ConnectionStatus.connecting => ('Connecting', StatusTone.warning),
      ConnectionStatus.reconnecting => ('Reconnecting', StatusTone.warning),
      ConnectionStatus.error when conn.kind == TransportKind.usbSerial => (
          'Error',
          StatusTone.error
        ),
      _ => ('Not connected', StatusTone.neutral),
    };

    final (mpuLabel, mpuTone) = !hardware
        ? ('Not detected', StatusTone.neutral)
        : (device?.mpu6050 == true || latest?.accel != null)
            ? ('Detected', StatusTone.success)
            : (device == null
                ? ('Checking', StatusTone.warning)
                : ('Not detected', StatusTone.warning));

    final flexCount = latest?.flex.length ?? device?.flexChannels ?? 0;
    final (flexLabel, flexTone) = hardware && flexCount > 0
        ? ('$flexCount channels', StatusTone.success)
        : ('Not detected', StatusTone.neutral);

    final rate = conn.sampleRateHz;
    final (streamLabel, streamTone) = !conn.isConnected
        ? ('Idle', StatusTone.neutral)
        : conn.isStale(DateTime.now())
            ? ('No data', StatusTone.warning)
            : simulator
                ? ('Simulator ${rate?.toStringAsFixed(0) ?? ''} Hz'.trim(),
                    StatusTone.simulated)
                : ('${rate?.toStringAsFixed(0) ?? '—'} Hz', StatusTone.success);

    return SectionCard(
      title: 'Device status',
      subtitle: hardware
          ? 'ESP32 glove · ${conn.portLabel ?? 'USB'}'
          : 'ESP32 glove hardware',
      child: Column(
        children: [
          _StatusRow(
            icon: Icons.memory,
            name: 'ESP32',
            detail: device == null
                ? 'USB serial / BLE'
                : '${device.device} · ${device.firmware}',
            status: espLabel,
            tone: espTone,
          ),
          _StatusRow(
            icon: Icons.threed_rotation,
            name: 'MPU6050',
            detail: 'Accelerometer + gyroscope',
            status: mpuLabel,
            tone: mpuTone,
          ),
          _StatusRow(
            icon: Icons.back_hand_outlined,
            name: 'Flex sensors',
            detail: 'Finger bend channels',
            status: flexLabel,
            tone: flexTone,
          ),
          _StatusRow(
            icon: Icons.stream,
            name: 'Data stream',
            detail: 'Sampling',
            status: streamLabel,
            tone: streamTone,
            last: true,
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.name,
    required this.detail,
    required this.status,
    required this.tone,
    this.last = false,
  });

  final IconData icon;
  final String name;
  final String detail;
  final String status;
  final StatusTone tone;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(detail,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          StatusPill(label: status, tone: tone, dense: true),
        ],
      ),
    );
  }
}
