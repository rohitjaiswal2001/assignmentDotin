import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/trend_series.dart';

/// "Dopamine Levels During Physical Activity". The line draws itself in from
/// left to right using a path metric walk.
class TrendChart extends StatefulWidget {
  const TrendChart({required this.series, this.height = 200, super.key});

  final TrendSeries series;
  final double height;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final series = widget.series;

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 14, 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            series.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyStrong.copyWith(fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: widget.height,
            child: Row(
              children: [
                RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    series.axisLabel,
                    style: AppTextStyles.caption.copyWith(fontSize: 10),
                  ),
                ),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _draw,
                    builder: (context, _) => CustomPaint(
                      painter: _TrendPainter(
                        series: series,
                        progress: Curves.easeInOut.transform(_draw.value),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.series, required this.progress});

  final TrendSeries series;
  final double progress;

  static const Color _line = Color(0xFF7BE33F);
  static const Color _lineWarm = Color(0xFFE9642F);

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 26.0;
    const bottomPad = 18.0;
    final plot = Rect.fromLTWH(
      leftPad,
      4,
      size.width - leftPad - 6,
      size.height - bottomPad - 4,
    );

    _grid(canvas, plot, size);

    final pts = series.points;
    if (pts.length < 2) return;

    final minX = pts.first.x;
    final maxX = pts.last.x;

    Offset toPixel(TrendPoint p) {
      final fx = (p.x - minX) / math.max(1, maxX - minX);
      final fy = (p.y - series.minY) / math.max(1, series.maxY - series.minY);
      return Offset(
        plot.left + fx * plot.width,
        plot.bottom - fy.clamp(0, 1) * plot.height,
      );
    }

    final path = Path()..moveTo(toPixel(pts.first).dx, toPixel(pts.first).dy);
    for (var i = 1; i < pts.length; i++) {
      final prev = toPixel(pts[i - 1]);
      final cur = toPixel(pts[i]);
      // Simple catmull-ish smoothing, good enough and cheap.
      final mid = Offset((prev.dx + cur.dx) / 2, (prev.dy + cur.dy) / 2);
      path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
    }

    final animated = _trim(path, progress);

    canvas
      ..drawPath(
        animated,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _line.withValues(alpha: 0.30)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..drawPath(
        animated,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..shader = const LinearGradient(
            colors: [_line, _line, _lineWarm],
            stops: [0, 0.55, 1],
          ).createShader(plot),
      );

    // Dots on the visible part of the line only.
    for (var i = 0; i < pts.length; i++) {
      if (i / (pts.length - 1) > progress) break;
      if (i % 3 != 0) continue;
      final o = toPixel(pts[i]);
      canvas.drawCircle(
        o,
        2.2,
        Paint()..color = i.isEven ? _line : _lineWarm,
      );
    }
  }

  Path _trim(Path source, double t) {
    if (t >= 1) return source;
    final out = Path();
    for (final metric in source.computeMetrics()) {
      out.addPath(metric.extractPath(0, metric.length * t), Offset.zero);
    }
    return out;
  }

  void _grid(Canvas canvas, Rect plot, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 0.8;

    for (var i = 0; i <= 5; i++) {
      final y = plot.bottom - plot.height * i / 5;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);

      final value = (series.minY + (series.maxY - series.minY) * i / 5).round();
      _label(canvas, '$value', Offset(plot.left - 6, y), right: true);
    }

    for (var i = 0; i <= 6; i++) {
      final x = plot.left + plot.width * i / 6;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
      _label(canvas, '${i * 20}', Offset(x, plot.bottom + 10));
    }
  }

  void _label(Canvas canvas, String text, Offset at, {bool right = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTextStyles.caption.copyWith(fontSize: 8.5),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = right ? at.dx - tp.width : at.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.progress != progress || old.series != series;
}
