import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

/// Summary statistic card ("Total Sessions", "Average Reaction Time").
///
/// Pass `value: null` when there is no data yet - the tile then shows an
/// em dash and [emptyHint] instead of a made-up number.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.icon,
    this.value,
    this.unit,
    this.caption,
    this.emptyHint = 'No data yet',
    this.accent,
    this.monospaceValue = true,
    this.captionColor,
    this.badge,
  });

  final String label;
  final IconData icon;
  final String? value;
  final String? unit;
  final String? caption;
  final String emptyHint;
  final Color? accent;

  /// Numeric values use the tabular mono font; set false for words.
  final bool monospaceValue;

  /// Colour for the caption, e.g. green/red for an improving/worsening trend.
  final Color? captionColor;

  /// Optional small widget in the header row (e.g. a 'Simulated' pill).
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final theme = Theme.of(context);
    final tint = accent ?? c.accent;
    final hasValue = value != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm - 2),
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(icon, size: 16, color: tint),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: c.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ?badge,
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    hasValue ? value! : '—',
                    style: monospaceValue
                        ? AppTheme.mono(
                            context,
                            size: 26,
                            weight: FontWeight.w500,
                            color: hasValue ? c.textPrimary : c.textMuted,
                          )
                        : theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 24,
                            color: hasValue ? c.textPrimary : c.textMuted,
                          ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (hasValue && unit != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(unit!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: c.textSecondary)),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              hasValue ? (caption ?? '') : emptyHint,
              style: theme.textTheme.bodySmall?.copyWith(
                  color: hasValue ? (captionColor ?? c.textMuted) : c.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
