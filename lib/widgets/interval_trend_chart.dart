import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/item_stats.dart';
import '../theme/app_colors.dart';

class IntervalTrendChart extends StatelessWidget {
  const IntervalTrendChart({
    super.key,
    required this.points,
    required this.color,
    this.height = 172,
  });

  final List<IntervalPoint> points;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _IntervalTrendPainter(
          points: points,
          color: color,
          l10n: context.l10n,
        ),
      ),
    );
  }
}

class _IntervalTrendPainter extends CustomPainter {
  _IntervalTrendPainter({
    required this.points,
    required this.color,
    required this.l10n,
  });

  final List<IntervalPoint> points;
  final Color color;
  final AppLocalizations l10n;

  static const _labelStyle = TextStyle(
    fontSize: 9.5,
    color: AppColors.muted,
    height: 1.2,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const left = 34.0;
    const top = 14.0;
    const right = 8.0;
    const bottom = 24.0;
    final chart = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    if (chart.width <= 0 || chart.height <= 0) return;

    final days = points.map((point) => point.days).toList();
    var minValue = days.reduce(math.min).toDouble();
    var maxValue = days.reduce(math.max).toDouble();
    if (minValue == maxValue) {
      minValue = math.max(0, minValue - 5);
      maxValue = maxValue + 5;
    } else {
      final padding = (maxValue - minValue) * 0.18;
      minValue = math.max(0, minValue - padding);
      maxValue = maxValue + padding;
    }

    double yFor(double value) {
      final t = (value - minValue) / (maxValue - minValue);
      return chart.bottom - t * chart.height;
    }

    final gridPaint = Paint()
      ..color = AppColors.line.withValues(alpha: 0.8)
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final value = minValue + (maxValue - minValue) * i / 2;
      final y = yFor(value);
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
      _paintText(
        canvas,
        l10n.daysCompact(value.round()),
        Offset(0, y - 6),
        _labelStyle,
      );
    }

    List<Offset> positions = [];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? chart.center.dx
          : chart.left + chart.width * i / (points.length - 1);
      positions.add(Offset(x, yFor(days[i].toDouble())));
    }

    final average =
        days.fold<int>(0, (sum, value) => sum + value) / days.length;
    final averageY = yFor(average);
    _paintDashedLine(
      canvas,
      Offset(chart.left, averageY),
      Offset(chart.right, averageY),
      Paint()
        ..color = color.withValues(alpha: 0.4)
        ..strokeWidth = 1.2,
    );

    if (positions.length > 1) {
      final linePath = Path()..moveTo(positions.first.dx, positions.first.dy);
      for (var i = 1; i < positions.length; i++) {
        final previous = positions[i - 1];
        final current = positions[i];
        final midX = (previous.dx + current.dx) / 2;
        linePath.cubicTo(
          midX,
          previous.dy,
          midX,
          current.dy,
          current.dx,
          current.dy,
        );
      }

      final fillPath = Path.from(linePath)
        ..lineTo(positions.last.dx, chart.bottom)
        ..lineTo(positions.first.dx, chart.bottom)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.16),
              color.withValues(alpha: 0),
            ],
          ).createShader(chart),
      );
      canvas.drawPath(
        linePath,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final point in positions) {
      canvas.drawCircle(
        point,
        4.4,
        Paint()..color = AppColors.card,
      );
      canvas.drawCircle(
        point,
        4.4,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    final labelIndexes = <int>{0, points.length ~/ 2, points.length - 1};
    for (final index in labelIndexes) {
      final painter = TextPainter(
        text: TextSpan(
          text: l10n.shortDate(points[index].endDate),
          style: _labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (positions[index].dx - painter.width / 2)
          .clamp(chart.left, chart.right - painter.width);
      painter.paint(canvas, Offset(x, chart.bottom + 7));
    }
  }

  void _paintDashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dash = 4.0;
    const gap = 4.0;
    final total = (to - from).distance;
    final direction = (to - from) / total;
    var covered = 0.0;
    while (covered < total) {
      final end = math.min(covered + dash, total);
      canvas.drawLine(
        from + direction * covered,
        from + direction * end,
        paint,
      );
      covered = end + gap;
    }
  }

  void _paintText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _IntervalTrendPainter oldDelegate) {
    if (oldDelegate.color != color) return true;
    if (oldDelegate.l10n.localeName != l10n.localeName) return true;
    if (oldDelegate.points.length != points.length) return true;
    for (var i = 0; i < points.length; i++) {
      if (oldDelegate.points[i].days != points[i].days ||
          oldDelegate.points[i].endDate != points[i].endDate) {
        return true;
      }
    }
    return false;
  }
}
