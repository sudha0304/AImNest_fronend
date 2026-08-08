import 'package:flutter/material.dart';

class ProgressCard extends StatelessWidget {
  final double progress;
  final Color color;

  const ProgressCard({super.key, required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    final int percentage = (progress * 100).toInt();

    // ==========================================================
    // THEME COLORS
    // ==========================================================

    final Color titleColor =
        theme.textTheme.bodyLarge?.color ??
        (isDarkMode ? Colors.white : Colors.black87);

    final Color secondaryTextColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade700;

    final Color progressBackground = isDarkMode
        ? Colors.grey.shade700
        : Colors.grey.shade300;

    final Color progressContainerColor = color.withValues(
      alpha: isDarkMode ? 0.12 : 0.06,
    );

    final Color percentageContainerColor = color.withValues(
      alpha: isDarkMode ? 0.20 : 0.15,
    );

    return Container(
      padding: const EdgeInsets.all(18),

      // ========================================================
      // PROGRESS CARD BACKGROUND
      // ========================================================
      decoration: BoxDecoration(
        color: progressContainerColor,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          // ======================================================
          // PROGRESS HEADER
          // ======================================================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Text(
                'Overall Progress',

                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: titleColor,
                ),
              ),

              Text(
                '$percentage%',

                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ======================================================
          // PROGRESS BAR
          // ======================================================
          ClipRRect(
            borderRadius: BorderRadius.circular(30),

            child: LinearProgressIndicator(
              value: progress,

              minHeight: 10,

              backgroundColor: progressBackground,

              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),

          const SizedBox(height: 18),

          // ======================================================
          // FOOTER
          // ======================================================
          Row(
            children: [
              // --------------------------------------------------
              // CHECK ICON
              // --------------------------------------------------
              Icon(Icons.check_circle_rounded, color: color, size: 20),

              const SizedBox(width: 8),

              // --------------------------------------------------
              // COMPLETION TEXT
              // --------------------------------------------------
              Expanded(
                child: Text(
                  '$percentage% of workspace completed',

                  style: TextStyle(
                    color: secondaryTextColor,

                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // --------------------------------------------------
              // PERCENTAGE BADGE
              // --------------------------------------------------
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),

                decoration: BoxDecoration(
                  color: percentageContainerColor,

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  '$percentage%',

                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
