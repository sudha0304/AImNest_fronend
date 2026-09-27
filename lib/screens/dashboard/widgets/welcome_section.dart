import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WelcomeSection extends StatelessWidget {
  final String userName;

  const WelcomeSection({super.key, required this.userName});

  // ============================================================
  // GREETING
  // ============================================================

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    // ==========================================================
    // TODAY'S DATE
    // ==========================================================

    final String today = DateFormat('EEEE, dd MMMM').format(DateTime.now());

    // If username is empty, use User instead
    final String displayName = userName.trim().isEmpty
        ? 'User'
        : userName.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // ======================================================
          // GREETING
          // ======================================================
          Text(
            _greeting(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          // ======================================================
          // USER NAME
          // ======================================================
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Hi ',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: isDarkMode ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                TextSpan(
                  text: '$displayName 👋',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: isDarkMode ? const Color(0xff4DA3FF) : Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ======================================================
          // DESCRIPTION
          // ======================================================
          Text(
            'Ready to grow today? Continue your learning journey '
            'with AImNest.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade700,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 16),

          // ======================================================
          // DATE CARD
          // ======================================================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

            decoration: BoxDecoration(
              color: theme.cardColor,

              borderRadius: BorderRadius.circular(16),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDarkMode ? 0.25 : 0.04,
                  ),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),

            child: Row(
              children: [
                // ==================================================
                // CALENDAR ICON
                // ==================================================
                Icon(
                  Icons.calendar_month_rounded,
                  color: isDarkMode ? const Color(0xff6C9CFF) : Colors.blue,
                ),

                const SizedBox(width: 12),

                // ==================================================
                // DATE
                // ==================================================
                Expanded(
                  child: Text(
                    today,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // ==================================================
                // DAY STREAK
                // ==================================================
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.green.withValues(
                      alpha: isDarkMode ? 0.20 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    '🔥 Day 1',
                    style: TextStyle(
                      color: isDarkMode
                          ? const Color(0xff66D98A)
                          : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
