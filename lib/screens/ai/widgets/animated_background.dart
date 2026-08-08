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

    // ==========================================================
    // CREATE PARTICLES
    // ==========================================================

    particles = List.generate(18, (index) => _LightParticle(random));

    // ==========================================================
    // ANIMATION
    // ==========================================================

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
    // ==========================================================
    // CURRENT THEME
    // ==========================================================

    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,

      builder: (context, child) {
        return CustomPaint(
          painter: _BackgroundPainter(particles, _controller.value, isDarkMode),

          child: widget.child,
        );
      },
    );
  }
}

// =============================================================
// LIGHT PARTICLE
// =============================================================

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

// =============================================================
// BACKGROUND PAINTER
// =============================================================

class _BackgroundPainter extends CustomPainter {
  final List<_LightParticle> particles;
  final double progress;
  final bool isDarkMode;

  _BackgroundPainter(this.particles, this.progress, this.isDarkMode);

  @override
  void paint(Canvas canvas, Size size) {
    // ==========================================================
    // BACKGROUND COLOR
    // ==========================================================

    final Paint bgPaint = Paint()
      ..color = isDarkMode ? const Color(0xff0F1020) : const Color(0xffF8FAFC);

    canvas.drawRect(Offset.zero & size, bgPaint);

    // ==========================================================
    // PARTICLES
    // ==========================================================

    for (final p in particles) {
      final double y =
          ((p.startY + progress * p.speed) % 1.2) * size.height - 100;

      final Rect particleRect = Rect.fromLTWH(p.x * size.width, y, 2, p.length);

      // ========================================================
      // PARTICLE COLORS
      // ========================================================

      final Color particleColor = isDarkMode
          ? const Color(0xff8B7CFF)
          : Colors.white;

      final double particleOpacity = isDarkMode ? p.opacity * 0.45 : p.opacity;

      // ========================================================
      // PARTICLE GRADIENT
      // ========================================================

      final Paint paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,

          colors: [
            particleColor.withValues(alpha: 0),

            particleColor.withValues(alpha: particleOpacity),

            particleColor.withValues(alpha: 0),
          ],
        ).createShader(particleRect);

      // ========================================================
      // PARTICLE LINE
      // ========================================================

      canvas.drawRRect(
        RRect.fromRectAndRadius(particleRect, const Radius.circular(10)),
        paint,
      );

      // ========================================================
      // PARTICLE GLOW
      // ========================================================

      canvas.drawCircle(
        Offset(p.x * size.width, y + p.length),

        3,

        Paint()..color = particleColor.withValues(alpha: particleOpacity),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDarkMode != isDarkMode;
  }
}
