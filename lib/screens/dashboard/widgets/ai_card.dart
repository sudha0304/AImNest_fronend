import 'package:flutter/material.dart';

class AIAssistantCard extends StatefulWidget {
  const AIAssistantCard({super.key});

  @override
  State<AIAssistantCard> createState() => _AIAssistantCardState();
}

class _AIAssistantCardState extends State<AIAssistantCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // =========================================================
    // ANIMATION CONTROLLER
    // =========================================================

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // =========================================================
    // SCALE ANIMATION
    // =========================================================

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // =========================================================
    // GLOW ANIMATION
    // =========================================================

    _glowAnimation = Tween<double>(
      begin: 8.0,
      end: 22.0,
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: AnimatedBuilder(
        animation: _controller,

        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,

            child: Container(
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),

                // =================================================
                // AI CARD GRADIENT
                // =================================================
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,

                  colors: [
                    Color(0xff2563EB),
                    Color(0xff4F46E5),
                    Color(0xff7C3AED),
                  ],
                ),

                // =================================================
                // GLOW
                // =================================================
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? const Color(0xff6C3BFF).withValues(alpha: 0.45)
                        : Colors.blue.withValues(alpha: 0.35),

                    blurRadius: _glowAnimation.value,

                    spreadRadius: 2,

                    offset: const Offset(0, 10),
                  ),
                ],
              ),

              child: Column(
                children: [
                  // =================================================
                  // TOP ROW
                  // =================================================
                  Row(
                    children: [
                      // =============================================
                      // AI ICON
                      // =============================================
                      Container(
                        height: 68,
                        width: 68,

                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: isDarkMode ? 0.22 : 0.18,
                          ),

                          shape: BoxShape.circle,
                        ),

                        child: const Icon(
                          Icons.smart_toy_rounded,

                          color: Colors.white,

                          size: 36,
                        ),
                      ),

                      const SizedBox(width: 18),

                      // =============================================
                      // AI TITLE
                      // =============================================
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            const Text(
                              'AImNest AI',

                              style: TextStyle(
                                color: Colors.white,

                                fontSize: 23,

                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              'Your personal learning mentor',

                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),

                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),

                  // =================================================
                  // DESCRIPTION
                  // =================================================
                  Text(
                    'Ask questions, generate study plans, '
                    'prepare for interviews and stay on track every day.',

                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),

                      height: 1.6,

                      fontSize: 15,
                    ),

                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 26),

                  // =================================================
                  // AI STATISTICS
                  // =================================================
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.school_rounded,
                          title: 'Courses',
                          value: '12',
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.track_changes_rounded,
                          title: 'Progress',
                          value: '74%',
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.local_fire_department_rounded,
                          title: 'Streak',
                          value: '18',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // =================================================
                  // ASK AI BUTTON
                  // =================================================
                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('AI Assistant Coming Soon'),
                          ),
                        );
                      },

                      icon: const Icon(Icons.auto_awesome, color: Colors.blue),

                      label: const Text(
                        'Ask AImNest AI',

                        style: TextStyle(
                          fontSize: 17,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode
                            ? const Color(0xffF1F0FF)
                            : Colors.white,

                        foregroundColor: isDarkMode
                            ? const Color(0xff5B3FD4)
                            : Colors.blue,

                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // =================================================
                  // SUGGESTED PROMPTS TITLE
                  // =================================================
                  Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      'Try asking:',

                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.90),

                        fontWeight: FontWeight.bold,

                        fontSize: 15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // =================================================
                  // SUGGESTION CHIPS
                  // =================================================
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,

                    children: [
                      _chip('Create DevOps Roadmap'),
                      _chip('Interview Questions'),
                      _chip('Generate Study Plan'),
                      _chip('Resume Review'),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // =============================================================
  // STAT CARD
  // =============================================================

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),

      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),

        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),

          const SizedBox(height: 8),

          Text(
            value,

            style: const TextStyle(
              color: Colors.white,

              fontSize: 20,

              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,

            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),

              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // SUGGESTION CHIP
  // =============================================================

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),

      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),

        borderRadius: BorderRadius.circular(30),
      ),

      child: Text(
        text,

        style: const TextStyle(
          color: Colors.white,

          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
