import 'package:flutter/material.dart';

import '../../../screens/ai/widgets/notification_button.dart';

class DashboardAppBar extends StatelessWidget {
  const DashboardAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          // AIMNEST LOGO
          Container(
            width: 46,
            height: 46,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? const Color(0xFF25263D)
                  : const Color(0xFFF0EDFA),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Image.asset(
              'assets/images/almnest_logo.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.grid_view_rounded,
                  color: Color(0xFF6C3BFF),
                );
              },
            ),
          ),

          const SizedBox(width: 12),

          // APP NAME
          Expanded(
            child: Text(
              'AImNest',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // FUNCTIONAL NOTIFICATIONS
          const NotificationButton(),
        ],
      ),
    );
  }
}
