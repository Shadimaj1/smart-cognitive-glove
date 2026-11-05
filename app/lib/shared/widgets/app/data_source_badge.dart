import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_mode/data_source_mode.dart';
import 'status_pill.dart';

/// Shows whether the screen is displaying simulated or real hardware data.
///
/// Every screen that shows sensor values or results derived from them must
/// include this badge so simulated data is never mistaken for real research
/// results.
class DataSourceBadge extends ConsumerWidget {
  const DataSourceBadge({super.key, this.dense = false});

  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(dataSourceModeProvider);
    return Tooltip(
      message: mode.description,
      child: StatusPill(
        label: mode.isSimulated ? 'Simulated data' : 'Hardware data',
        tone: mode.isSimulated ? StatusTone.simulated : StatusTone.success,
        icon: mode.isSimulated ? Icons.science_outlined : Icons.sensors,
        dense: dense,
      ),
    );
  }
}
