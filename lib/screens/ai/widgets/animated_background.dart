import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  final Random random = Random();

  late List<_LightParticle> particles;

  @override
  void initState() {
    super.initState();

    particles = List.generate(18, (index) => _LightParticle(random));

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _BackgroundPainter(particles, _controller.value),
          child: widget.child,
        );
      },
    );
  }
}

class _LightParticle {
  double x;
  double startY;
  double length;
  double speed;
  double opacity;

  _LightParticle(Random random)
    : x = random.nextDouble(),
      startY = random.nextDouble(),
      length = 80 + random.nextDouble() * 120,
      speed = 0.3 + random.nextDouble() * 0.8,
      opacity = 0.2 + random.nextDouble() * 0.6;
}

class _BackgroundPainter extends CustomPainter {
  final List<_LightParticle> particles;
  final double progress;

  _BackgroundPainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xffF8FAFC);

    canvas.drawRect(Offset.zero & size, bgPaint);

    for (final p in particles) {
      final y = ((p.startY + progress * p.speed) % 1.2) * size.height - 100;

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withOpacity(0),
            Colors.white.withOpacity(p.opacity),
            Colors.white.withOpacity(0),
          ],
        ).createShader(Rect.fromLTWH(p.x * size.width, y, 2, p.length));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(p.x * size.width, y, 2, p.length),
          const Radius.circular(10),
        ),
        paint,
      );

      canvas.drawCircle(
        Offset(p.x * size.width, y + p.length),
        3,
        Paint()..color = Colors.white.withOpacity(p.opacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
