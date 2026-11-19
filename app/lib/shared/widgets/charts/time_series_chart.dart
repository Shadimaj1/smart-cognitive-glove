import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import 'chart_scale.dart';

/// One value at one point in time.
@immutable
class TimePoint {
  const TimePoint(this.time, this.value);
  final DateTime time;
  final double value;
}

/// A named line in a [TimeSeriesChart].
@immutable
class TimeSeries {
  const TimeSeries({
    required this.name,
    required this.color,
    required this.points,
  });

  final String name;
  final Color color;
  final List<TimePoint> points;
}

/// Lightweight line chart for daily trends with hover / tap read-out.
///
/// Custom-painted (no chart dependency). Points are positioned by time, so
/// days without sessions leave proportional gaps rather than being squeezed.
class TimeSeriesChart extends StatefulWidget {
  const TimeSeriesChart({
    super.key,
    required this.series,
    this.height = 220,
    this.valueFormat,
    this.unit = '',
    this.floor,
    this.ceiling,
    this.semanticLabel,
    this.timeFormat,
    this.showDots = true,
  });

  final List<TimeSeries> series;

  /// Formats x-axis labels and the hover title. Defaults to "5 Nov".
  final String Function(DateTime time)? timeFormat;

  /// Draw point markers when there are few points (off for live streams).
  final bool showDots;
  final double height;
  final String Function(double value)? valueFormat;
  final String unit;

  /// Clamp the axis (e.g. 0 / 100 for percentages).
  final double? floor;
  final double? ceiling;
  final String? semanticLabel;

  @override
  State<TimeSeriesChart> createState() => _TimeSeriesChartState();
}

class _TimeSeriesChartState extends State<TimeSeriesChart> {
  double? _hoverX;

  void _setHover(Offset local) => setState(() => _hoverX = local.dx);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasData = widget.series.any((s) => s.points.isNotEmpty);
    final labelStyle = Theme.of(context)
        .textTheme
        .labelSmall!
        .copyWith(color: c.textMuted, fontSize: 11, letterSpacing: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.series.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChartLegend(
              entries: [for (final s in widget.series) (s.name, s.color)],
            ),
          ),
        Semantics(
          label: widget.semanticLabel,
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: !hasData
                ? Center(
                    child: Text('No data in this period',
                        style: TextStyle(color: c.textMuted, fontSize: 13)),
                  )
                : MouseRegion(
                    onHover: (e) => _setHover(e.localPosition),
                    onExit: (_) => setState(() => _hoverX = null),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => _setHover(d.localPosition),
                      onHorizontalDragUpdate: (d) =>
                          _setHover(d.localPosition),
                      child: CustomPaint(
                        painter: _TimeSeriesPainter(
                          series: widget.series,
                          colors: c,
                          labelStyle: labelStyle,
                          hoverX: _hoverX,
                          format: widget.valueFormat ??
                              (v) => v.toStringAsFixed(0),
                          unit: widget.unit,
                          floor: widget.floor,
                          ceiling: widget.ceiling,
                          timeFormat: widget.timeFormat ?? Fmt.day,
                          showDots: widget.showDots,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _TimeSeriesPainter extends CustomPainter {
  _TimeSeriesPainter({
    required this.series,
    required this.colors,
    required this.labelStyle,
    required this.hoverX,
    required this.format,
    required this.unit,
    this.floor,
    this.ceiling,
    required this.timeFormat,
    required this.showDots,
  });

  final List<TimeSeries> series;
  final AppColors colors;
  final String Function(DateTime) timeFormat;
  final bool showDots;
  final TextStyle labelStyle;
  final double? hoverX;
  final String Function(double) format;
  final String unit;
  final double? floor;
  final double? ceiling;

  static const _left = 44.0;
  static const _right = 12.0;
  static const _top = 10.0;
  static const _bottom = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    final all = [for (final s in series) ...s.points];
    if (all.isEmpty) return;

    final values = all.map((p) => p.value);
    final scale = NiceScale.of(values.reduce(math.min), values.reduce(math.max),
        floor: floor, ceiling: ceiling);
    final t0 = all.map((p) => p.time).reduce((a, b) => a.isBefore(b) ? a : b);
    final t1 = all.map((p) => p.time).reduce((a, b) => a.isAfter(b) ? a : b);
    // Millisecond resolution so both daily trends and live streams work.
    final span = math.max(1, t1.difference(t0).inMilliseconds).toDouble();

    final plot = Rect.fromLTRB(
        _left, _top, size.width - _right, size.height - _bottom);
    double xOf(DateTime t) =>
        plot.left + t.difference(t0).inMilliseconds / span * plot.width;
    double yOf(double v) =>
        plot.bottom -
        (v - scale.min) / (scale.max - scale.min) * plot.height;

    // Grid + y labels.
    final grid = Paint()
      ..color = colors.border
      ..strokeWidth = 1;
    for (final tick in scale.ticks) {
      final y = yOf(tick);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, format(tick), Offset(plot.left - 8, y),
          align: _Align.rightMiddle);
    }

    // X labels: up to 5 evenly spaced dates.
    final labelCount = math.min(5, math.max(2, (plot.width / 110).floor()));
    for (var i = 0; i < labelCount; i++) {
      final f = labelCount == 1 ? 0.0 : i / (labelCount - 1);
      final t = t0.add(Duration(milliseconds: (span * f).round()));
      _text(canvas, timeFormat(t), Offset(plot.left + f * plot.width, plot.bottom + 6),
          align: i == 0
              ? _Align.leftTop
              : (i == labelCount - 1 ? _Align.rightTop : _Align.centerTop));
    }

    // Lines.
    for (final s in series) {
      if (s.points.isEmpty) continue;
      final pts = [...s.points]..sort((a, b) => a.time.compareTo(b.time));
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final o = Offset(xOf(pts[i].time), yOf(pts[i].value));
        if (i == 0) {
          path.moveTo(o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      if (showDots && pts.length <= 45) {
        final dot = Paint()..color = s.color;
        for (final p in pts) {
          canvas.drawCircle(Offset(xOf(p.time), yOf(p.value)), 2.5, dot);
        }
      }
    }

    // Hover read-out.
    if (hoverX != null) {
      final hx = hoverX!.clamp(plot.left, plot.right);
      final lines = <(String, Color)>[];
      DateTime? hoverTime;
      for (final s in series) {
        if (s.points.isEmpty) continue;
        final nearest = s.points.reduce((a, b) =>
            (xOf(a.time) - hx).abs() <= (xOf(b.time) - hx).abs() ? a : b);
        hoverTime ??= nearest.time;
        final o = Offset(xOf(nearest.time), yOf(nearest.value));
        canvas.drawCircle(o, 5, Paint()..color = s.color.withValues(alpha: 0.25));
        canvas.drawCircle(o, 3.5, Paint()..color = s.color);
        lines.add(('${s.name}: ${format(nearest.value)}$unit', s.color));
      }
      if (hoverTime != null) {
        final gx = xOf(hoverTime);
        canvas.drawLine(Offset(gx, plot.top), Offset(gx, plot.bottom),
            Paint()
              ..color = colors.textMuted.withValues(alpha: 0.5)
              ..strokeWidth = 1);
        _tooltip(canvas, plot, gx, timeFormat(hoverTime), lines);
      }
    }
  }

  void _tooltip(Canvas canvas, Rect plot, double x, String title,
      List<(String, Color)> lines) {
    final painters = [
      _layout(title, labelStyle.copyWith(
          color: colors.textSecondary, fontWeight: FontWeight.w600)),
      for (final l in lines)
        _layout(l.$1, labelStyle.copyWith(
            color: colors.textPrimary, fontSize: 12)),
    ];
    final w = painters.map((p) => p.width).reduce(math.max) + 20;
    final h = painters.fold<double>(0, (a, p) => a + p.height + 3) + 14;
    var left = x + 10;
    if (left + w > plot.right) left = x - 10 - w;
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
    for (var i = 0; i < painters.length; i++) {
      final p = painters[i];
      var dx = left + 10;
      if (i > 0) {
        canvas.drawCircle(Offset(dx + 3, y + p.height / 2), 3,
            Paint()..color = lines[i - 1].$2);
        dx += 10;
      }
      p.paint(canvas, Offset(dx, y));
      y += p.height + 3;
    }
  }

  TextPainter _layout(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

  void _text(Canvas canvas, String text, Offset anchor, {required _Align align}) {
    final p = _layout(text, labelStyle);
    final dx = switch (align) {
      _Align.rightMiddle || _Align.rightTop => anchor.dx - p.width,
      _Align.centerTop => anchor.dx - p.width / 2,
      _Align.leftTop => anchor.dx,
    };
    final dy = align == _Align.rightMiddle ? anchor.dy - p.height / 2 : anchor.dy;
    p.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(_TimeSeriesPainter old) =>
      old.series != series || old.hoverX != hoverX || old.colors != colors;
}

enum _Align { rightMiddle, leftTop, centerTop, rightTop }

/// Colored dots with series names.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.entries});

  final List<(String, Color)> entries;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final (name, color) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(name,
                  style: TextStyle(
                      color: context.colors.textSecondary, fontSize: 12)),
            ],
          ),
      ],
    );
  }
}
