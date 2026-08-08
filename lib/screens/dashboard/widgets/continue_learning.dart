import 'package:flutter/material.dart';

class ContinueLearning extends StatelessWidget {
  const ContinueLearning({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),

        // =====================================================
        // MAIN CARD
        // =====================================================
        decoration: BoxDecoration(
          color: theme.cardColor,

          borderRadius: BorderRadius.circular(24),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDarkMode ? 0.25 : 0.05),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),

        child: Column(
          children: [
            // =================================================
            // COURSE HEADER
            // =================================================
            Row(
              children: [
                // -------------------------------------------------
                // COURSE ICON
                // -------------------------------------------------
                Container(
                  height: 70,
                  width: 70,

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),

                    color: const Color(
                      0xff2563EB,
                    ).withValues(alpha: isDarkMode ? 0.20 : 0.12),
                  ),

                  child: Icon(
                    Icons.cloud_rounded,

                    size: 36,

                    color: isDarkMode
                        ? const Color(0xff5B9CFF)
                        : const Color(0xff2563EB),
                  ),
                ),

                const SizedBox(width: 16),

                // -------------------------------------------------
                // COURSE DETAILS
                // -------------------------------------------------
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        'AWS DevOps',

                        style: TextStyle(
                          fontSize: 20,

                          fontWeight: FontWeight.bold,

                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Continue where you left off',

                        style: TextStyle(
                          color: isDarkMode
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,

                            size: 18,

                            color: isDarkMode
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),

                          const SizedBox(width: 6),

                          Text(
                            '35 min left',

                            style: TextStyle(
                              color: isDarkMode
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // =================================================
            // PROGRESS
            // =================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  'Progress',

                  style: TextStyle(
                    fontWeight: FontWeight.w600,

                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),

                const Text(
                  '74%',

                  style: TextStyle(
                    fontWeight: FontWeight.bold,

                    color: Color(0xff2563EB),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // =================================================
            // PROGRESS BAR
            // =================================================
            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: LinearProgressIndicator(
                value: 0.74,

                minHeight: 10,

                backgroundColor: isDarkMode
                    ? const Color(0xff303142)
                    : const Color(0xffE5E7EB),

                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xff2563EB),
                ),
              ),
            ),

            const SizedBox(height: 26),

            // =================================================
            // STATS
            // =================================================
            Row(
              children: [
                Expanded(
                  child: _InfoCard(
                    icon: Icons.play_circle_fill_rounded,
                    title: 'Videos',
                    value: '18/24',
                    color: Colors.blue,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _InfoCard(
                    icon: Icons.quiz_rounded,
                    title: 'Quiz',
                    value: '7/10',
                    color: Colors.orange,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _InfoCard(
                    icon: Icons.workspace_premium_rounded,
                    title: 'Level',
                    value: 'Pro',
                    color: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // =================================================
            // CONTINUE BUTTON
            // =================================================
            SizedBox(
              width: double.infinity,
              height: 54,

              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening Course...')),
                  );
                },

                icon: const Icon(Icons.play_arrow_rounded),

                label: const Text(
                  'Continue Learning',

                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff2563EB),

                  foregroundColor: Colors.white,

                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// INFO CARD
// =============================================================

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),

      decoration: BoxDecoration(
        color: color.withValues(alpha: isDarkMode ? 0.15 : 0.08),

        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          // -----------------------------------------------------
          // ICON
          // -----------------------------------------------------
          Icon(icon, color: color, size: 28),

          const SizedBox(height: 8),

          // -----------------------------------------------------
          // VALUE
          // -----------------------------------------------------
          Text(
            value,

            style: TextStyle(
              fontWeight: FontWeight.bold,

              fontSize: 18,

              color: theme.textTheme.bodyLarge?.color,
            ),
          ),

          const SizedBox(height: 4),

          // -----------------------------------------------------
          // TITLE
          // -----------------------------------------------------
          Text(
            title,

            style: TextStyle(
              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,

              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
