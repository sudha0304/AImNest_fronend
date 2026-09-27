import 'package:flutter/material.dart';

class GreetingSection extends StatefulWidget {
  final String userName;

  const GreetingSection({super.key, required this.userName});

  @override
  State<GreetingSection> createState() => _GreetingSectionState();
}

class _GreetingSectionState extends State<GreetingSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // ==========================================================
    // ANIMATION CONTROLLER
    // ==========================================================

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // ==========================================================
    // FADE ANIMATION
    // ==========================================================

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    // ==========================================================
    // SLIDE ANIMATION
    // ==========================================================

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ============================================================
  // GET DISPLAY NAME
  // ============================================================

  String get _displayName {
    final String name = widget.userName.trim();

    if (name.isEmpty) {
      return 'User';
    }

    return name;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          children: [
            // ==================================================
            // GREETING
            // ==================================================
            Text(
              'Hi $_displayName 👋',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: isDarkMode
                    ? const Color(0xffB9A7FF)
                    : const Color(0xff163D7A),
              ),
            ),

            const SizedBox(height: 10),

            // ==================================================
            // SUBTITLE
            // ==================================================
            Text(
              'How can I help you today?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: isDarkMode
                    ? Colors.grey.shade300
                    : const Color(0xff6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
