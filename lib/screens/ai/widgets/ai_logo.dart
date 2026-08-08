import 'package:flutter/material.dart';

class AILogo extends StatefulWidget {
  const AILogo({super.key});

  @override
  State<AILogo> createState() => _AILogoState();
}

class _AILogoState extends State<AILogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _scaleAnimation;

  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // ==========================================================
    // ANIMATION CONTROLLER
    // ==========================================================

    _controller = AnimationController(
      vsync: this,

      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // ==========================================================
    // LOGO SCALE
    // ==========================================================

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // ==========================================================
    // GLOW SIZE
    // ==========================================================

    _glowAnimation = Tween<double>(
      begin: 200,
      end: 240,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _controller,

      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,

          child: SizedBox(
            width: 260,
            height: 260,

            child: Stack(
              alignment: Alignment.center,

              children: [
                // =================================================
                // SOFT CIRCULAR GLOW
                // =================================================
                Container(
                  width: _glowAnimation.value,

                  height: _glowAnimation.value,

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    gradient: RadialGradient(
                      colors: [
                        // Dark mode gets a slightly stronger glow
                        const Color(
                          0xff7C4DFF,
                        ).withValues(alpha: isDarkMode ? 0.38 : 0.28),

                        const Color(
                          0xff7C4DFF,
                        ).withValues(alpha: isDarkMode ? 0.18 : 0.14),

                        Colors.transparent,
                      ],

                      stops: const [0.18, 0.55, 1.0],
                    ),
                  ),
                ),

                // =================================================
                // AI LOGO
                // =================================================
                Image.asset(
                  'assets/images/ai_logo.png',

                  width: 280,

                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
