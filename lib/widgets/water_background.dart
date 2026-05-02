import 'dart:math';
import 'package:flutter/material.dart';

enum WaterMode { fill, drain }

class WaterBackground extends StatefulWidget {
  final double progress;
  final Color color;         // NOTE: To get theme color
  final WaterMode mode;

  const WaterBackground({super.key, required this.progress, required this.color, required this.mode});

  @override
  State<WaterBackground> createState() => _WaterBackgroundState();
}

class _WaterBackgroundState extends State<WaterBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        return CustomPaint(
          size: Size.infinite,
          painter: _WaterPainter(
            wavePhase: controller.value * 2 * pi,
            progress: widget.progress,
            color: widget.color,
            mode: widget.mode,
          ),
        );
      },
    );
  }
}

class _WaterPainter extends CustomPainter {
  final double wavePhase;
  final double progress;
  final Color color;
  final WaterMode mode;

  _WaterPainter({
    required this.wavePhase,
    required this.progress,
    required this.color,
    required this.mode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final path = Path();

    //  NOTE: Drain: Reverse water fill animation
    final adjustedProgress = mode == WaterMode.fill ? progress : 1 - progress;

    double waterHeight = size.height * (1 - adjustedProgress);
    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      double y = 10 *
              sin((x / size.width * 2 * pi) + wavePhase) +
          waterHeight;

      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaterPainter oldDelegate) {
    return oldDelegate.wavePhase != wavePhase ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.mode != mode;
  }
}