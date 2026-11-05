import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app/app_widgets.dart';

/// Hardware status overview.
///
/// No transport is implemented yet (Phase 7), so every component reports
/// its true state: not connected. This widget will later read a
/// `HardwareConnectionService` stream instead of these fixed rows.
class DeviceStatusPanel extends StatelessWidget {
  const DeviceStatusPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionCard(
      title: 'Device status',
      subtitle: 'ESP32 glove hardware',
      child: Column(
        children: [
          _StatusRow(
            icon: Icons.memory,
            name: 'ESP32',
            detail: 'USB serial / BLE',
            status: 'Not connected',
            tone: StatusTone.neutral,
          ),
          _StatusRow(
            icon: Icons.threed_rotation,
            name: 'MPU6050',
            detail: 'Accelerometer + gyroscope',
            status: 'Not detected',
            tone: StatusTone.neutral,
          ),
          _StatusRow(
            icon: Icons.back_hand_outlined,
            name: 'Flex sensors',
            detail: 'Finger bend channels',
            status: 'Not detected',
            tone: StatusTone.neutral,
          ),
          _StatusRow(
            icon: Icons.stream,
            name: 'Data stream',
            detail: 'Sampling',
            status: 'Idle',
            tone: StatusTone.neutral,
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
