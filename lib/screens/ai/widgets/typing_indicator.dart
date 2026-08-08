import 'package:flutter/material.dart';

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ============================================================
  // TYPING DOT
  // ============================================================

  Widget _dot(int index) {
    return AnimatedBuilder(
      animation: _controller,

      builder: (context, child) {
        final double value = (_controller.value - index * 0.2).clamp(0.0, 1.0);

        final double scale = 0.8 + (value * 0.4);

        return Transform.scale(
          scale: scale,

          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),

            width: 10,
            height: 10,

            decoration: const BoxDecoration(
              color: Color(0xff6C3BFF),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Align(
      alignment: Alignment.centerLeft,

      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),

        decoration: BoxDecoration(
          // =====================================================
          // BACKGROUND
          // =====================================================
          color: theme.cardColor,

          borderRadius: BorderRadius.circular(22),

          // =====================================================
          // SHADOW
          // =====================================================
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDarkMode ? 0.25 : 0.06),

              blurRadius: 10,

              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Row(
          mainAxisSize: MainAxisSize.min,

          children: [_dot(0), _dot(1), _dot(2)],
        ),
      ),
    );
  }
}
