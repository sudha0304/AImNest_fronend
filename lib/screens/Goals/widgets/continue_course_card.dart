import 'package:flutter/material.dart';

class ContinueCourseCard extends StatelessWidget {
  const ContinueCourseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Container(
        width: double.infinity,

        padding: const EdgeInsets.all(20),

        decoration: BoxDecoration(
          // =====================================================
          // COURSE GRADIENT
          // =====================================================
          gradient: const LinearGradient(
            colors: [Color(0xff2563EB), Color(0xff1D4ED8)],

            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),

          borderRadius: BorderRadius.circular(24),

          // =====================================================
          // SHADOW
          // =====================================================
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: isDarkMode ? 0.35 : 0.20),

              blurRadius: 18,

              offset: const Offset(0, 8),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ===================================================
            // COURSE BADGE
            // ===================================================
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: isDarkMode ? 0.20 : 0.15),

                borderRadius: BorderRadius.circular(30),
              ),

              child: const Text(
                'Continue Learning',

                style: TextStyle(
                  color: Colors.white,

                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // ===================================================
            // COURSE TITLE
            // ===================================================
            const Text(
              'AWS DevOps',

              style: TextStyle(
                color: Colors.white,

                fontSize: 28,

                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // ===================================================
            // DESCRIPTION
            // ===================================================
            const Text(
              'Master AWS Cloud & DevOps from beginner to advanced.',

              style: TextStyle(
                color: Colors.white70,

                height: 1.5,

                fontSize: 15,
              ),
            ),

            const SizedBox(height: 24),

            // ===================================================
            // PROGRESS
            // ===================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: const [
                Text('Progress', style: TextStyle(color: Colors.white70)),

                Text(
                  '74%',

                  style: TextStyle(
                    color: Colors.white,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ===================================================
            // PROGRESS BAR
            // ===================================================
            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: const LinearProgressIndicator(
                value: 0.74,

                minHeight: 8,

                backgroundColor: Colors.white24,

                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),

            const SizedBox(height: 22),

            // ===================================================
            // LESSONS
            // ===================================================
            const Row(
              children: [
                Icon(Icons.play_circle_outline, color: Colors.white, size: 20),

                SizedBox(width: 8),

                Text(
                  '18 / 24 Lessons Completed',

                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // ===================================================
            // RESUME BUTTON
            // ===================================================
            SizedBox(
              width: double.infinity,

              height: 52,

              child: ElevatedButton.icon(
                onPressed: () {},

                icon: const Icon(Icons.play_arrow_rounded),

                label: const Text(
                  'Resume Course',

                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),

                style: ElevatedButton.styleFrom(
                  // Keep the button visible in both themes
                  backgroundColor: isDarkMode
                      ? const Color(0xffF1F0FF)
                      : Colors.white,

                  foregroundColor: const Color(0xff2563EB),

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
