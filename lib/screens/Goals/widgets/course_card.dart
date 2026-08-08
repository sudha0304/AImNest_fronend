import 'package:flutter/material.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    final List<Map<String, dynamic>> courses = [
      {
        'title': 'AWS DevOps',
        'subtitle': 'Cloud & CI/CD',
        'progress': 0.74,
        'lessons': '18 / 24 Lessons',
        'icon': Icons.cloud_rounded,
        'color': Colors.orange,
      },
      {
        'title': 'Kubernetes',
        'subtitle': 'Container Orchestration',
        'progress': 0.42,
        'lessons': '8 / 20 Lessons',
        'icon': Icons.hub_rounded,
        'color': Colors.blue,
      },
      {
        'title': 'Flutter',
        'subtitle': 'Cross Platform Apps',
        'progress': 0.21,
        'lessons': '5 / 24 Lessons',
        'icon': Icons.phone_android_rounded,
        'color': Colors.cyan,
      },
      {
        'title': 'Python',
        'subtitle': 'Programming Fundamentals',
        'progress': 0.89,
        'lessons': '27 / 30 Lessons',
        'icon': Icons.code_rounded,
        'color': Colors.green,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Column(
        children: List.generate(courses.length, (index) {
          final Map<String, dynamic> course = courses[index];

          final Color courseColor = course['color'] as Color;

          final double progress = course['progress'] as double;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),

            child: Container(
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                // =================================================
                // CARD BACKGROUND
                // =================================================
                color: theme.cardColor,

                borderRadius: BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDarkMode ? 0.25 : 0.05,
                    ),

                    blurRadius: 12,

                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Row(
                children: [
                  // ===============================================
                  // COURSE ICON
                  // ===============================================
                  Container(
                    width: 62,
                    height: 62,

                    decoration: BoxDecoration(
                      color: courseColor.withValues(
                        alpha: isDarkMode ? 0.18 : 0.12,
                      ),

                      borderRadius: BorderRadius.circular(18),
                    ),

                    child: Icon(
                      course['icon'] as IconData,

                      size: 34,

                      color: courseColor,
                    ),
                  ),

                  const SizedBox(width: 16),

                  // ===============================================
                  // COURSE DETAILS
                  // ===============================================
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // -----------------------------------------
                        // TITLE
                        // -----------------------------------------
                        Text(
                          course['title'] as String,

                          style: TextStyle(
                            fontSize: 18,

                            fontWeight: FontWeight.bold,

                            color: theme.textTheme.bodyLarge?.color,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // -----------------------------------------
                        // SUBTITLE
                        // -----------------------------------------
                        Text(
                          course['subtitle'] as String,

                          style: TextStyle(
                            color: isDarkMode
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,

                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // -----------------------------------------
                        // PROGRESS BAR
                        // -----------------------------------------
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),

                          child: LinearProgressIndicator(
                            value: progress,

                            minHeight: 7,

                            backgroundColor: isDarkMode
                                ? const Color(0xff303142)
                                : Colors.grey.shade300,

                            valueColor: AlwaysStoppedAnimation<Color>(
                              courseColor,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // -----------------------------------------
                        // LESSONS + PERCENTAGE
                        // -----------------------------------------
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Text(
                              course['lessons'] as String,

                              style: TextStyle(
                                color: isDarkMode
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,

                                fontSize: 12,
                              ),
                            ),

                            Text(
                              '${(progress * 100).toInt()}%',

                              style: TextStyle(
                                color: courseColor,

                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ===============================================
                  // ARROW
                  // ===============================================
                  const SizedBox(width: 12),

                  CircleAvatar(
                    radius: 18,

                    backgroundColor: const Color(0xff2563EB),

                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,

                      color: Colors.white,

                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
