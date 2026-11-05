import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app/app_widgets.dart';
import '../../module_catalog.dart';

/// Honest placeholder for a module whose implementation is scheduled in a
/// later development phase. It lists what the module will do instead of
/// showing non-functional controls.
class PlannedModulePage extends StatelessWidget {
  const PlannedModulePage({super.key, required this.module});

  final ModuleInfo module;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final theme = Theme.of(context);

    return PageScaffold(
      title: module.title,
      subtitle: module.summary,
      badge: StatusPill(
        label: 'Planned · ${module.phase}',
        tone: StatusTone.info,
        icon: Icons.schedule,
        dense: true,
      ),
      children: [
        SectionCard(
          title: 'Planned capabilities',
          subtitle: 'This module is not implemented yet. '
              'It will be delivered in ${module.phase}.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final capability in module.capabilities)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.radio_button_unchecked,
                            size: 14, color: c.textMuted),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(capability,
                            style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
