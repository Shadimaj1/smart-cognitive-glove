import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/hardware/glove_connection.dart';
import '../../../../core/hardware/sensor_transport.dart';
import '../../../../core/hardware/serial_transport.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app/app_widgets.dart';

/// Source selection, connect / disconnect and device information.
class ConnectionPanel extends ConsumerStatefulWidget {
  const ConnectionPanel({super.key});

  @override
  ConsumerState<ConnectionPanel> createState() => _ConnectionPanelState();
}

class _ConnectionPanelState extends ConsumerState<ConnectionPanel> {
  TransportKind? _kind;
  int _baud = 115200;

  static const _baudRates = [115200, 230400, 460800, 921600];

  @override
  Widget build(BuildContext context) {
    final conn = ref.watch(gloveConnectionProvider);
    final serialOk = ref.watch(serialSupportedProvider);
    final controller = ref.read(gloveConnectionProvider.notifier);
    final c = context.colors;

    final kind = _kind ??
        conn.kind ??
        (serialOk ? TransportKind.usbSerial : TransportKind.simulator);
    final active = conn.isConnected || conn.isBusy;
    final device = conn.device;

    return SectionCard(
      title: 'Connection',
      subtitle: 'Choose the data source and connect',
      trailing: StatusPill(
        label: conn.isConnected && conn.kind == TransportKind.simulator
            ? 'Simulator running'
            : conn.status.label,
        tone: switch (conn.status) {
          ConnectionStatus.connected => conn.isHardware
              ? StatusTone.success
              : StatusTone.simulated,
          ConnectionStatus.connecting ||
          ConnectionStatus.reconnecting =>
            StatusTone.warning,
          ConnectionStatus.error => StatusTone.error,
          ConnectionStatus.disconnected => StatusTone.neutral,
        },
        dense: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<TransportKind>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: TransportKind.usbSerial,
                    icon: Icon(Icons.usb, size: 16),
                    label: Text('USB (ESP32)'),
                  ),
                  ButtonSegment(
                    value: TransportKind.simulator,
                    icon: Icon(Icons.science_outlined, size: 16),
                    label: Text('Simulator'),
                  ),
                ],
                selected: {kind},
                onSelectionChanged: active
                    ? null
                    : (s) => setState(() => _kind = s.first),
              ),
              if (kind == TransportKind.usbSerial)
                DropdownButton<int>(
                  value: _baud,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  items: [
                    for (final b in _baudRates)
                      DropdownMenuItem(value: b, child: Text('$b baud')),
                  ],
                  onChanged: active
                      ? null
                      : (v) => setState(() => _baud = v ?? 115200),
                ),
              if (!active)
                FilledButton.icon(
                  onPressed: kind == TransportKind.usbSerial && !serialOk
                      ? null
                      : () => controller.connect(kind, baudRate: _baud),
                  icon: Icon(
                      kind == TransportKind.usbSerial
                          ? Icons.usb
                          : Icons.play_arrow_rounded,
                      size: 18),
                  label: Text(kind == TransportKind.usbSerial
                      ? 'Connect device'
                      : 'Start simulator'),
                )
              else
                OutlinedButton.icon(
                  onPressed: () => controller.disconnect(),
                  icon: const Icon(Icons.link_off, size: 18),
                  label: Text(conn.kind == TransportKind.simulator
                      ? 'Stop simulator'
                      : 'Disconnect'),
                ),
            ],
          ),
          if (kind == TransportKind.usbSerial && !serialOk) ...[
            const SizedBox(height: AppSpacing.md),
            _Hint(
              icon: Icons.info_outline,
              color: c.warning,
              text: serialUnsupportedReason,
            ),
          ] else if (kind == TransportKind.usbSerial && !active) ...[
            const SizedBox(height: AppSpacing.md),
            _Hint(
              icon: Icons.info_outline,
              color: c.textSecondary,
              text: 'Plug in the ESP32, close the Arduino IDE Serial Monitor, '
                  'then press Connect device and pick the port (COM5 on this '
                  'PC: "CP210x" / "USB-SERIAL CH340").',
            ),
          ],
          if (conn.message != null) ...[
            const SizedBox(height: AppSpacing.md),
            _Hint(
              icon: conn.status == ConnectionStatus.error
                  ? Icons.error_outline
                  : Icons.info_outline,
              color: conn.status == ConnectionStatus.error
                  ? c.error
                  : c.warning,
              text: conn.message!,
            ),
          ],
          if (conn.deviceError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _Hint(
              icon: Icons.memory,
              color: c.warning,
              text: 'Device reports: ${conn.deviceError}',
            ),
          ],
          if (conn.portLabel != null || device != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.md,
              children: [
                if (conn.portLabel != null)
                  _Fact('Port', conn.portLabel!),
                if (device != null) ...[
                  _Fact('Device', device.device),
                  _Fact('Firmware', device.firmware),
                  _Fact('MPU6050',
                      device.mpu6050 ? 'Detected' : 'Not detected'),
                  _Fact('Flex channels', '${device.flexChannels}'),
                  _Fact('Configured rate', '${device.sampleRateHz} Hz'),
                ] else if (conn.isConnected)
                  const _Fact('Device', 'Waiting for hello message…'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text,
              style: TextStyle(color: context.colors.textSecondary, fontSize: 13)),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label.toUpperCase(),
            style: TextStyle(
                color: c.textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
