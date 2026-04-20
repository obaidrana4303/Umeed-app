import 'package:flutter/material.dart';
import 'dart:math' as math;

class PremiumLoader extends StatefulWidget {
  final double size;
  final Color color;

  const PremiumLoader({
    Key? key,
    this.size = 50.0,
    this.color = const Color(0xFF059669), // Emerald 600 default
  }) : super(key: key);

  @override
  State<PremiumLoader> createState() => _PremiumLoaderState();
}

class _PremiumLoaderState extends State<PremiumLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) {
          return Transform.rotate(
            angle: _controller.value * 2 * math.pi,
            child: child,
          );
        },
        child: CustomPaint(
          painter: _LoaderPainter(color: widget.color),
        ),
      ),
    );
  }
}

class _LoaderPainter extends CustomPainter {
  final Color color;

  _LoaderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final double center = size.width / 2;

    // Gradient Shader
    final Shader shader = SweepGradient(
      startAngle: 0.0,
      endAngle: math.pi * 2,
      colors: [
        color.withValues(alpha: 0.0),
        color.withValues(alpha: 0.5),
        color,
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(rect);

    paint.shader = shader;

    canvas.save();
    canvas.translate(center, center);
    canvas.rotate(-math.pi / 2); // Start from top
    canvas.translate(-center, -center);

    canvas.drawArc(rect, 0, math.pi * 2, false, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
