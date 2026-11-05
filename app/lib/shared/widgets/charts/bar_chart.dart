import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'chart_scale.dart';

/// One bar of a [SimpleBarChart].
@immutable
class BarItem {
  const BarItem({
    required this.value,
    required this.color,
    required this.tooltip,
  });

  final double value;
  final Color color;

  /// Lines shown when the bar is hovered / tapped.
  final List<String> tooltip;
}

/// Vertical bar chart with hover / tap read-out. Custom-painted.
class SimpleBarChart extends StatefulWidget {
  const SimpleBarChart({
    super.key,
    required this.bars,
    this.height = 220,
    this.valueFormat,
    this.floor,
    this.ceiling,
    this.semanticLabel,
  });

  final List<BarItem> bars;
  final double height;
  final String Function(double value)? valueFormat;
  final double? floor;
  final double? ceiling;
  final String? semanticLabel;

  @override
  State<SimpleBarChart> createState() => _SimpleBarChartState();
}

class _SimpleBarChartState extends State<SimpleBarChart> {
  double? _hoverX;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final labelStyle = Theme.of(context)
        .textTheme
        .labelSmall!
        .copyWith(color: c.textMuted, fontSize: 11, letterSpacing: 0);

    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: widget.bars.isEmpty
            ? Center(
                child: Text('No data in this period',
                    style: TextStyle(color: c.textMuted, fontSize: 13)),
              )
            : MouseRegion(
                onHover: (e) => setState(() => _hoverX = e.localPosition.dx),
                onExit: (_) => setState(() => _hoverX = null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) =>
                      setState(() => _hoverX = d.localPosition.dx),
                  child: CustomPaint(
                    painter: _BarPainter(
                      bars: widget.bars,
                      colors: c,
                      labelStyle: labelStyle,
                      hoverX: _hoverX,
                      format:
                          widget.valueFormat ?? (v) => v.toStringAsFixed(0),
                      floor: widget.floor,
                      ceiling: widget.ceiling,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.bars,
    required this.colors,
    required this.labelStyle,
    required this.hoverX,
    required this.format,
    this.floor,
    this.ceiling,
  });

  final List<BarItem> bars;
  final AppColors colors;
  final TextStyle labelStyle;
  final double? hoverX;
  final String Function(double) format;
  final double? floor;
  final double? ceiling;

  static const _left = 44.0;
  static const _right = 8.0;
  static const _top = 10.0;
  static const _bottom = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final values = bars.map((b) => b.value);
    final scale = NiceScale.of(
        math.min(0, values.reduce(math.min)), values.reduce(math.max),
        floor: floor, ceiling: ceiling);
    final plot = Rect.fromLTRB(
        _left, _top, size.width - _right, size.height - _bottom);
    double yOf(double v) =>
        plot.bottom - (v - scale.min) / (scale.max - scale.min) * plot.height;

    final grid = Paint()
      ..color = colors.border
      ..strokeWidth = 1;
    for (final tick in scale.ticks) {
      final y = yOf(tick);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      final p = _layout(format(tick), labelStyle);
      p.paint(canvas, Offset(plot.left - 8 - p.width, y - p.height / 2));
    }

    final slot = plot.width / bars.length;
    final barWidth = math.min(28.0, slot * 0.62);
    int? hovered;
    if (hoverX != null && hoverX! >= plot.left && hoverX! <= plot.right) {
      hovered = ((hoverX! - plot.left) / slot).floor().clamp(0, bars.length - 1);
    }

    for (var i = 0; i < bars.length; i++) {
      final b = bars[i];
      final cx = plot.left + slot * (i + 0.5);
      final rect = Rect.fromLTRB(
          cx - barWidth / 2, yOf(b.value), cx + barWidth / 2, yOf(scale.min));
      final alpha = hovered == null || hovered == i ? 0.9 : 0.35;
      canvas.drawRRect(
        RRect.fromRectAndCorners(rect,
            topLeft: const Radius.circular(4),
            topRight: const Radius.circular(4)),
        Paint()..color = b.color.withValues(alpha: alpha),
      );
    }

    if (hovered != null) {
      final b = bars[hovered];
      final cx = plot.left + slot * (hovered + 0.5);
      final painters = [
        for (var i = 0; i < b.tooltip.length; i++)
          _layout(
            b.tooltip[i],
            labelStyle.copyWith(
              color: i == 0 ? colors.textSecondary : colors.textPrimary,
              fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w400,
              fontSize: i == 0 ? 11 : 12,
            ),
          ),
      ];
      final w = painters.map((p) => p.width).reduce(math.max) + 20;
      final h = painters.fold<double>(0, (a, p) => a + p.height + 3) + 14;
      var left = cx + barWidth / 2 + 6;
      if (left + w > plot.right) left = cx - barWidth / 2 - 6 - w;
      left = math.max(plot.left, left);
      final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, plot.top, w, h), const Radius.circular(8));
      canvas.drawRRect(box, Paint()..color = colors.cardElevated);
      canvas.drawRRect(
          box,
          Paint()
            ..color = colors.border
            ..style = PaintingStyle.stroke);
      var y = plot.top + 7;
      for (final p in painters) {
        p.paint(canvas, Offset(left + 10, y));
        y += p.height + 3;
      }
    }
  }

  TextPainter _layout(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.bars != bars || old.hoverX != hoverX || old.colors != colors;
}
