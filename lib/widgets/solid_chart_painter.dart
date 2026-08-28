import 'dart:math';
import 'package:flutter/material.dart';

class SolidChartData {
  final String label;
  final double value;
  final Color color;

  SolidChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

class SolidDonutChart extends StatefulWidget {
  final List<SolidChartData> data;
  final double height;
  final String centerTitle;
  final String centerAmount;
  final TextStyle? centerTitleStyle;
  final TextStyle? centerAmountStyle;

  const SolidDonutChart({
    super.key,
    required this.data,
    this.height = 200,
    this.centerTitle = 'Total',
    required this.centerAmount,
    this.centerTitleStyle,
    this.centerAmountStyle,
  });

  @override
  State<SolidDonutChart> createState() => _SolidDonutChartState();
}

class _SolidDonutChartState extends State<SolidDonutChart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart);
    _controller.forward();
  }

  @override
  void didUpdateWidget(SolidDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.reset();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(
          child: Text(
            'No expense data for this month',
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),
      );
    }

    final total = widget.data.fold(0.0, (sum, item) => sum + item.value);

    return SizedBox(
      height: widget.height,
      width: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                size: Size(widget.height, widget.height),
                painter: _SolidDonutPainter(
                  data: widget.data,
                  total: total,
                  progress: _animation.value,
                ),
              );
            },
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.centerTitle.toUpperCase(),
                style: widget.centerTitleStyle ??
                    const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: Colors.grey,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.centerAmount,
                style: widget.centerAmountStyle ??
                    const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SolidDonutPainter extends CustomPainter {
  final List<SolidChartData> data;
  final double total;
  final double progress;

  _SolidDonutPainter({
    required this.data,
    required this.total,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 12;
    final strokeWidth = 24.0;

    double startAngle = -pi / 2;

    for (final item in data) {
      final sweepAngle = (item.value / total) * (2 * pi) * progress;

      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt; // Clean solid geometric cuts for 2026 style

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - 0.04, // slight 0.04 gap between solid color segments
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _SolidDonutPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.total != total;
  }
}
