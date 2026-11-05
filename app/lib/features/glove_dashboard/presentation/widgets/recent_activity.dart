import 'package:flutter/material.dart';

import '../../../../core/domain/session_record.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app/app_widgets.dart';
import 'dashboard_charts.dart';

class RecentSessionsCard extends StatelessWidget {
  const RecentSessionsCard({
    super.key,
    required this.sessions,
    required this.now,
  });

  final List<SessionRecord> sessions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Recent sessions',
      subtitle: 'Latest completed task sessions',
      child: sessions.isEmpty
          ? const EmptyState(
              icon: Icons.event_note,
              title: 'No sessions yet',
              message: 'Completed experiment sessions will appear here.',
            )
          : Column(
              children: [
                for (var i = 0; i < sessions.length; i++)
                  _SessionRow(
                    session: sessions[i],
                    now: now,
                    last: i == sessions.length - 1,
                  ),
              ],
            ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.now,
    required this.last,
  });

  final SessionRecord session;
  final DateTime now;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = session;
    final color = taskColor(s.task, c);
    final rt = s.meanReactionMs;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: c.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 32,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.participantCode} · ${s.task.label}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  '${s.experimentName} · ${Fmt.relative(s.startedAt, now)}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${Fmt.pct(s.accuracyPct, decimals: 0)}%',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 2),
              Text(rt == null ? '—' : '${Fmt.ms(rt)} ms',
                  style: TextStyle(color: c.textSecondary, fontSize: 12)),
            ],
          ),
          if (s.origin.isSimulated) ...[
            const SizedBox(width: AppSpacing.sm),
            Tooltip(
              message: 'Simulated session',
              child: Icon(Icons.science_outlined,
                  size: 14, color: c.accentSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class RecentParticipantsCard extends StatelessWidget {
  const RecentParticipantsCard({
    super.key,
    required this.participants,
    required this.sessionCounts,
    required this.now,
  });

  final List<ParticipantSummary> participants;
  final Map<String, int> sessionCounts;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SectionCard(
      title: 'Recent participants',
      subtitle: 'Anonymous participant codes only',
      child: participants.isEmpty
          ? const EmptyState(
              icon: Icons.badge_outlined,
              title: 'No participants yet',
            )
          : Column(
              children: [
                for (final p in participants)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 15,
                          backgroundColor: c.accent.withValues(alpha: 0.12),
                          child: Text(
                            p.code.substring(p.code.length - 2),
                            style: TextStyle(
                                color: c.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.code,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                              Text(
                                [
                                  if (p.ageGroup != null) 'Age ${p.ageGroup}',
                                  'Added ${Fmt.relative(p.createdAt, now)}',
                                ].join(' · '),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: c.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${sessionCounts[p.code] ?? 0} sessions',
                          style:
                              TextStyle(color: c.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Hardware connection history. No transport exists yet, so this is always
/// empty - simulator activity is deliberately NOT listed as a connection.
class DeviceConnectionsCard extends StatelessWidget {
  const DeviceConnectionsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const SectionCard(
      title: 'Device connections',
      subtitle: 'ESP32 glove connection history',
      child: EmptyState(
        icon: Icons.usb,
        title: 'No hardware connections recorded',
        message: 'USB serial / BLE connection is implemented in Phase 7. '
            'Simulator sessions are not listed here.',
      ),
    );
  }
}
