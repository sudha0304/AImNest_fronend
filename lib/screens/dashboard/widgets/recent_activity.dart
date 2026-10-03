import 'package:flutter/material.dart';

class RecentActivity extends StatelessWidget {
  const RecentActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = [
      ActivityModel(
        icon: Icons.check_circle_rounded,
        iconColor: Colors.green,
        title: 'Completed Linux Fundamentals',
        subtitle: 'Module 8 completed successfully',
        time: '10 min ago',
      ),

      ActivityModel(
        icon: Icons.cloud_done_rounded,
        iconColor: Colors.blue,
        title: 'AWS DevOps Progress Updated',
        subtitle: 'Current progress is now 74%',
        time: '1 hour ago',
      ),

      ActivityModel(
        icon: Icons.confirmation_number_outlined,
        iconColor: Colors.deepPurple,
        title: 'Ticket Assigned',
        subtitle: 'AI assigned your next learning ticket',
        time: 'Yesterday',
      ),

      ActivityModel(
        icon: Icons.smart_toy_rounded,
        iconColor: Colors.orange,
        title: 'AI Study Plan Generated',
        subtitle: '30 Day Kubernetes Roadmap',
        time: '2 days ago',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Column(
        children: List.generate(
          activities.length,

          (index) => _ActivityTile(
            activity: activities[index],
            isLast: index == activities.length - 1,
          ),
        ),
      ),
    );
  }
}

// =============================================================
// ACTIVITY TILE
// =============================================================

class _ActivityTile extends StatelessWidget {
  final ActivityModel activity;
  final bool isLast;

  const _ActivityTile({required this.activity, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // =====================================================
          // TIMELINE
          // =====================================================
          Column(
            children: [
              Container(
                height: 48,
                width: 48,

                decoration: BoxDecoration(
                  color: activity.iconColor.withValues(
                    alpha: isDarkMode ? 0.18 : 0.12,
                  ),

                  shape: BoxShape.circle,
                ),

                child: Icon(activity.icon, color: activity.iconColor, size: 26),
              ),

              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,

                    margin: const EdgeInsets.symmetric(vertical: 8),

                    color: isDarkMode
                        ? const Color(0xff3A3B4A)
                        : Colors.grey.shade300,
                  ),
                ),
            ],
          ),

          const SizedBox(width: 16),

          // =====================================================
          // ACTIVITY CARD
          // =====================================================
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 18),

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: theme.cardColor,

                borderRadius: BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDarkMode ? 0.25 : 0.04,
                    ),

                    blurRadius: 15,

                    offset: const Offset(0, 6),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // =================================================
                  // TITLE
                  // =================================================
                  Text(
                    activity.title,

                    style: TextStyle(
                      fontWeight: FontWeight.bold,

                      fontSize: 16,

                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // =================================================
                  // SUBTITLE
                  // =================================================
                  Text(
                    activity.subtitle,

                    style: TextStyle(
                      color: isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade700,

                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // =================================================
                  // TIME
                  // =================================================
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,

                        size: 18,

                        color: isDarkMode
                            ? Colors.grey.shade500
                            : Colors.grey.shade500,
                      ),

                      const SizedBox(width: 6),

                      Text(
                        activity.time,

                        style: TextStyle(
                          color: isDarkMode
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,

                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// ACTIVITY MODEL
// =============================================================

class ActivityModel {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String time;

  ActivityModel({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}
