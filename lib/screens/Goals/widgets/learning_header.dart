import 'package:flutter/material.dart';

class LearningHeader extends StatelessWidget {
  const LearningHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),

      decoration: const BoxDecoration(
        color: Color(0xff2563EB),

        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // =====================================================
          // TOP ROW
          // =====================================================
          Row(
            children: [
              // -------------------------------------------------
              // BOOK ICON
              // -------------------------------------------------
              Container(
                height: 55,
                width: 55,

                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xffE8E5FF) : Colors.white,

                  borderRadius: BorderRadius.circular(18),
                ),

                child: const Icon(
                  Icons.menu_book_rounded,

                  color: Color(0xff2563EB),

                  size: 30,
                ),
              ),

              const Spacer(),

              // -------------------------------------------------
              // NOTIFICATION
              // -------------------------------------------------
              IconButton(
                onPressed: () {},

                icon: const Icon(
                  Icons.notifications_none_rounded,

                  color: Colors.white,

                  size: 28,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // =====================================================
          // TITLE
          // =====================================================
          const Text(
            'Learning',

            style: TextStyle(
              color: Colors.white,

              fontSize: 32,

              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // =====================================================
          // SUBTITLE
          // =====================================================
          Text(
            'Continue your learning journey 🚀',

            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.70),

              fontSize: 16,
            ),
          ),

          const SizedBox(height: 22),

          // =====================================================
          // PROGRESS CARD
          // =====================================================
          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: isDarkMode ? 0.18 : 0.15),

              borderRadius: BorderRadius.circular(18),
            ),

            child: Row(
              children: [
                // ------------------------------------------------
                // STREAK ICON
                // ------------------------------------------------
                const Icon(
                  Icons.local_fire_department,

                  color: Colors.orange,

                  size: 38,
                ),

                const SizedBox(width: 14),

                // ------------------------------------------------
                // STREAK TEXT
                // ------------------------------------------------
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        '18 Day Streak',

                        style: TextStyle(
                          color: Colors.white,

                          fontWeight: FontWeight.bold,

                          fontSize: 18,
                        ),
                      ),

                      SizedBox(height: 4),

                      Text(
                        'Keep learning every day',

                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                // ------------------------------------------------
                // LEVEL
                // ------------------------------------------------
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(30),
                  ),

                  child: const Text(
                    'Level 5',

                    style: TextStyle(
                      color: Color(0xff2563EB),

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
