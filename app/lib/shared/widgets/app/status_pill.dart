import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

/// Semantic tone for status indicators.
enum StatusTone { success, warning, error, info, neutral, simulated }

extension StatusToneColor on StatusTone {
  Color color(AppColors c) {
    switch (this) {
      case StatusTone.success:
        return c.success;
      case StatusTone.warning:
        return c.warning;
      case StatusTone.error:
        return c.error;
      case StatusTone.info:
        return c.accent;
      case StatusTone.simulated:
        return c.accentSecondary;
      case StatusTone.neutral:
        return c.textSecondary;
    }
  }
}

/// Small rounded label with a status dot, e.g. "Not connected".
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
    this.dense = false,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final color = tone.color(context.colors);
    return Semantics(
      label: label,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? AppSpacing.sm : AppSpacing.md,
          vertical: dense ? AppSpacing.xxs : AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: dense ? 12 : 14, color: color)
            else
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            SizedBox(width: dense ? AppSpacing.xs : AppSpacing.sm - 2),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: dense ? 11 : 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
