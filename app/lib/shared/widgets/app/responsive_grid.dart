import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';

/// Lays children out in equal-width columns; the column count is derived
/// from the available width so cards reflow from 1 column (phone) up to
/// [maxColumns] (desktop). Rows size to their tallest child.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 220,
    this.maxColumns = 6,
    this.spacing = AppSpacing.lg,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double spacing;

  /// Column count for a given width. Exposed for tests.
  static int columnsFor(double width, double minItemWidth, int maxColumns,
      {double spacing = AppSpacing.lg}) {
    final fit = ((width + spacing) / (minItemWidth + spacing)).floor();
    return fit.clamp(1, maxColumns);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(
            constraints.maxWidth, minItemWidth, maxColumns,
            spacing: spacing);
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          final rowChildren = <Widget>[];
          for (var j = 0; j < columns; j++) {
            if (j > 0) rowChildren.add(SizedBox(width: spacing));
            final index = i + j;
            rowChildren.add(Expanded(
              child: index < children.length
                  ? children[index]
                  : const SizedBox.shrink(),
            ));
          }
          if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
          rows.add(IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowChildren,
            ),
          ));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
