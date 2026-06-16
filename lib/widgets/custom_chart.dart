import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class CustomChart extends StatelessWidget {
  final List<double> data;
  final String chartType; // 'line' or 'bar'
  final Color themeColor;
  final List<String>? labels;
  final double? height;

  const CustomChart({
    super.key,
    required this.data,
    required this.chartType,
    required this.themeColor,
    this.labels,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(child: Text("No records available.")),
      );
    }

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: CustomPaint(
        size: Size.infinite,
        painter: _ChartPainter(
          data: data,
          chartType: chartType,
          themeColor: themeColor,
          labels: labels,
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> data;
  final String chartType;
  final Color themeColor;
  final List<String>? labels;

  _ChartPainter({
    required this.data,
    required this.chartType,
    required this.themeColor,
    this.labels,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final double paddingBottom = labels != null ? 24.0 : 8.0;
    final double paddingLeft = 32.0;
    final double chartWidth = size.width - paddingLeft - 8.0;
    final double chartHeight = size.height - paddingBottom - 8.0;

    // Draw horizontal grid lines
    const int gridCount = 3;
    for (int i = 0; i <= gridCount; i++) {
      final y = 8.0 + (chartHeight / gridCount) * i;
      canvas.drawLine(
        Offset(paddingLeft, y),
        Offset(size.width - 8.0, y),
        gridPaint,
      );
    }

    // Find min and max for scaling
    double maxVal = data.reduce((a, b) => a > b ? a : b);
    double minVal = data.reduce((a, b) => a < b ? a : b);
    if (maxVal == minVal) {
      maxVal += 1.0;
      minVal -= 1.0;
    }
    // Add extra padding to the top of chart
    final range = maxVal - minVal;
    final scaleMax = maxVal + range * 0.15;
    final scaleMin = minVal - range * 0.15 < 0 ? 0.0 : minVal - range * 0.15;
    final scaleRange = scaleMax - scaleMin;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Draw Y Axis Labels
    for (int i = 0; i <= gridCount; i++) {
      final yVal = scaleMax - (scaleRange / gridCount) * i;
      final y = 8.0 + (chartHeight / gridCount) * i;
      
      textPainter.text = TextSpan(
        text: yVal.toStringAsFixed(0),
        style: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(8, y - textPainter.height / 2));
    }

    final double stepWidth = data.length > 1 ? chartWidth / (data.length - 1) : chartWidth;
    final points = <Offset>[];

    for (int i = 0; i < data.length; i++) {
      final x = paddingLeft + (stepWidth * i);
      final pct = (data[i] - scaleMin) / scaleRange;
      final y = 8.0 + chartHeight * (1.0 - pct);
      points.add(Offset(x, y));
    }

    if (chartType == 'line') {
      // Paint gradient fill under the line
      final path = Path();
      path.moveTo(points.first.dx, 8.0 + chartHeight);
      
      // Compute smooth curve
      path.lineTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final controlX1 = p0.dx + (p1.dx - p0.dx) / 2;
        final controlY1 = p0.dy;
        final controlX2 = p0.dx + (p1.dx - p0.dx) / 2;
        final controlY2 = p1.dy;
        
        path.cubicTo(controlX1, controlY1, controlX2, controlY2, p1.dx, p1.dy);
      }
      path.lineTo(points.last.dx, 8.0 + chartHeight);
      path.close();

      final fillPaint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(paddingLeft, 8.0),
          Offset(paddingLeft, 8.0 + chartHeight),
          [themeColor.withValues(alpha: 0.3), themeColor.withValues(alpha: 0.0)],
        )
        ..style = PaintingStyle.fill;

      canvas.drawPath(path, fillPaint);

      // Paint line
      final linePaint = Paint()
        ..color = themeColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final curvePath = Path();
      curvePath.moveTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final controlX1 = p0.dx + (p1.dx - p0.dx) / 2;
        final controlY1 = p0.dy;
        final controlX2 = p0.dx + (p1.dx - p0.dx) / 2;
        final controlY2 = p1.dy;
        
        curvePath.cubicTo(controlX1, controlY1, controlX2, controlY2, p1.dx, p1.dy);
      }

      canvas.drawPath(curvePath, linePaint);

      // Draw dot indicators
      final dotPaint = Paint()
        ..color = themeColor
        ..style = PaintingStyle.fill;

      final borderPaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < points.length; i++) {
        // Draw last point, max point, or all depending on size
        if (i == points.length - 1 || i % 2 == 0) {
          canvas.drawCircle(points[i], 5, dotPaint);
          canvas.drawCircle(points[i], 5, borderPaint);
        }
      }
    } else {
      // Bar Chart Paint
      final barWidth = (chartWidth / data.length) * 0.6;
      final barPaint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, 8.0),
          Offset(0, 8.0 + chartHeight),
          [themeColor, themeColor.withValues(alpha: 0.5)],
        )
        ..style = PaintingStyle.fill;

      for (int i = 0; i < data.length; i++) {
        final double barCenterX = paddingLeft + (chartWidth / data.length) * i + (chartWidth / data.length) / 2;
        final pct = (data[i] - scaleMin) / scaleRange;
        final barTopY = 8.0 + chartHeight * (1.0 - pct);
        
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTRB(
            barCenterX - barWidth / 2,
            barTopY,
            barCenterX + barWidth / 2,
            8.0 + chartHeight,
          ),
          const Radius.circular(6),
        );
        
        canvas.drawRRect(rect, barPaint);
      }
    }

    // Paint X Axis Labels
    if (labels != null && labels!.isNotEmpty) {
      final double labelStep = labels!.length > 1 ? chartWidth / (labels!.length - 1) : chartWidth;
      for (int i = 0; i < labels!.length; i++) {
        final labelX = paddingLeft + (labelStep * i);
        
        textPainter.text = TextSpan(
          text: labels![i],
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(labelX - textPainter.width / 2, size.height - paddingBottom + 6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.chartType != chartType ||
        oldDelegate.themeColor != themeColor ||
        oldDelegate.labels != labels;
  }
}
