import 'package:flutter/material.dart';

import '../copy_trading_theme.dart';

/// Draws a simple line chart of [values] with the card's profit colour.
class TraderSparkline extends StatelessWidget {
  const TraderSparkline({super.key, required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: CopyTradingSizes.sparklineWidth,
      height: CopyTradingSizes.sparklineHeight,
      child: CustomPaint(painter: _SparklinePainter(values)),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      return;
    }
    final double minValue = values.reduce(
      (double a, double b) => a < b ? a : b,
    );
    final double maxValue = values.reduce(
      (double a, double b) => a > b ? a : b,
    );
    final double range = (maxValue - minValue) == 0 ? 1 : maxValue - minValue;
    final double stepX = size.width / (values.length - 1);

    final Path path = Path();
    for (int index = 0; index < values.length; index++) {
      final double dx = index * stepX;
      final double normalized = (values[index] - minValue) / range;
      final double dy = size.height - normalized * size.height;
      if (index == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }

    final Paint paint = Paint()
      ..color = CopyTradingColors.profitGreen
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
