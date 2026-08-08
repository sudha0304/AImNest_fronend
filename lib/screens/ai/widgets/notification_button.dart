import 'package:flutter/material.dart';

class NotificationButton extends StatelessWidget {
  final VoidCallback? onTap;
  final int notificationCount;

  const NotificationButton({super.key, this.onTap, this.notificationCount = 3});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,

      child: Stack(
        clipBehavior: Clip.none,

        children: [
          // =====================================================
          // NOTIFICATION BUTTON
          // =====================================================
          Container(
            width: 62,
            height: 62,

            decoration: BoxDecoration(
              // Theme-aware background
              color: theme.cardColor,

              shape: BoxShape.circle,

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDarkMode ? 0.30 : 0.08,
                  ),

                  blurRadius: 25,

                  spreadRadius: 1,

                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: Icon(
              Icons.notifications_none_rounded,

              color: isDarkMode
                  ? const Color(0xffB9A7FF)
                  : const Color(0xff2B1F8A),

              size: 34,
            ),
          ),

          // =====================================================
          // NOTIFICATION BADGE
          // =====================================================
          if (notificationCount > 0)
            Positioned(
              right: -2,
              top: -2,

              child: Container(
                width: 24,
                height: 24,

                decoration: BoxDecoration(
                  color: Colors.red,

                  shape: BoxShape.circle,

                  // Badge border adapts to theme
                  border: Border.all(
                    color: isDarkMode ? const Color(0xff0F1020) : Colors.white,

                    width: 2,
                  ),
                ),

                alignment: Alignment.center,

                child: Text(
                  notificationCount > 99 ? '99+' : notificationCount.toString(),

                  style: const TextStyle(
                    color: Colors.white,

                    fontSize: 11,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
