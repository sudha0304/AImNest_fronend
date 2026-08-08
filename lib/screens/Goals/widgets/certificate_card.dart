import 'package:flutter/material.dart';

class CertificateCard extends StatelessWidget {
  const CertificateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    final List<Map<String, dynamic>> certificates = [
      {
        'title': 'AWS Cloud Practitioner',
        'issuer': 'Amazon Web Services',
        'date': 'Completed',
        'color': Colors.orange,
        'icon': Icons.cloud_done_rounded,
      },
      {
        'title': 'Docker Essentials',
        'issuer': 'Docker Inc.',
        'date': 'Completed',
        'color': Colors.blue,
        'icon': Icons.inventory_2_rounded,
      },
      {
        'title': 'Linux Fundamentals',
        'issuer': 'Linux Foundation',
        'date': 'Completed',
        'color': Colors.green,
        'icon': Icons.terminal_rounded,
      },
    ];

    return SizedBox(
      height: 185,

      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),

        scrollDirection: Axis.horizontal,

        itemCount: certificates.length,

        separatorBuilder: (_, __) => const SizedBox(width: 16),

        itemBuilder: (context, index) {
          final Map<String, dynamic> certificate = certificates[index];

          final Color certificateColor = certificate['color'] as Color;

          return Container(
            width: 260,

            padding: const EdgeInsets.all(18),

            decoration: BoxDecoration(
              // =================================================
              // CARD BACKGROUND
              // =================================================
              color: theme.cardColor,

              borderRadius: BorderRadius.circular(22),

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

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // =================================================
                // TOP ROW
                // =================================================
                Row(
                  children: [
                    // ---------------------------------------------
                    // CERTIFICATE ICON
                    // ---------------------------------------------
                    Container(
                      width: 55,
                      height: 55,

                      decoration: BoxDecoration(
                        color: certificateColor.withValues(
                          alpha: isDarkMode ? 0.18 : 0.12,
                        ),

                        borderRadius: BorderRadius.circular(16),
                      ),

                      child: Icon(
                        certificate['icon'] as IconData,

                        color: certificateColor,

                        size: 30,
                      ),
                    ),

                    const Spacer(),

                    // ---------------------------------------------
                    // PREMIUM ICON
                    // ---------------------------------------------
                    const Icon(
                      Icons.workspace_premium_rounded,

                      color: Colors.amber,

                      size: 30,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // =================================================
                // TITLE
                // =================================================
                Text(
                  certificate['title'] as String,

                  maxLines: 2,

                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    fontSize: 17,

                    fontWeight: FontWeight.bold,

                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),

                const SizedBox(height: 8),

                // =================================================
                // ISSUER
                // =================================================
                Text(
                  certificate['issuer'] as String,

                  style: TextStyle(
                    color: isDarkMode
                        ? Colors.grey.shade400
                        : Colors.grey.shade600,

                    fontSize: 13,
                  ),
                ),

                const Spacer(),

                // =================================================
                // STATUS
                // =================================================
                Row(
                  children: [
                    Icon(Icons.check_circle, color: certificateColor, size: 18),

                    const SizedBox(width: 6),

                    Text(
                      certificate['date'] as String,

                      style: TextStyle(
                        color: certificateColor,

                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
