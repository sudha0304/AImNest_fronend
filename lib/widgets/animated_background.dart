import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;

  const AnimatedBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xffD8D3FF),
                Color(0xffEAE8FF),
                Color(0xffF6F5FF),
                Colors.white,
              ],
            ),
          ),
        ),

        /// Falling Lights
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              children: List.generate(30, (index) {
                final x = (size.width / 30) * index + 8;

                final y =
                    ((_controller.value * (size.height + 350)) + (index * 55)) %
                            (size.height + 350) -
                        350;

                return Positioned(
                  left: x,
                  top: y,
                  child: Column(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: .9),
                              blurRadius: 12,
                            )
                          ],
                        ),
                      ),
                      Container(
                        width: 1.5,
                        height: 240,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white,
                              Colors.white.withValues(alpha: .6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            );
          },
        ),

        /// Sparkles
        ...List.generate(120, (index) {
          final random = Random(index);

          final left = random.nextDouble() * size.width;
          final top = random.nextDouble() * size.height;
          final radius = random.nextDouble() * 1.8 + 0.5;

          return Positioned(
            left: left,
            top: top,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final opacity =
                    0.2 + 0.8 * sin((_controller.value * 2 * pi) + index).abs();

                return Opacity(
                  opacity: opacity * 0.6,
                  child: Container(
                    width: radius,
                    height: radius,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: .8),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),

        /// Foreground Screen
        SafeArea(
          child: widget.child,
        ),
      ],
    );
  }
}
