import 'package:flutter/material.dart';

class NotificationButton extends StatelessWidget {
  final VoidCallback? onTap;
  final int notificationCount;

  const NotificationButton({super.key, this.onTap, this.notificationCount = 3});

  // ============================================================
  // SHOW NOTIFICATION POPUP
  // ============================================================

  void _showNotificationPopup(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final Offset position = button.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );

    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    showMenu(
      context: context,

      position: RelativeRect.fromLTRB(
        position.dx - 255,
        position.dy + 68,
        overlay.size.width - position.dx - 62,
        0,
      ),

      color: theme.cardColor,

      elevation: 12,

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),

      items: [
        PopupMenuItem(
          enabled: false,

          padding: EdgeInsets.zero,

          child: SizedBox(
            width: 250,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // ==================================================
                // HEADER
                // ==================================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),

                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,

                        decoration: BoxDecoration(
                          color: const Color(
                            0xff7C4DFF,
                          ).withValues(alpha: 0.12),

                          borderRadius: BorderRadius.circular(11),
                        ),

                        child: const Icon(
                          Icons.notifications_rounded,

                          color: Color(0xff7C4DFF),

                          size: 20,
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Notifications',

                          style: TextStyle(
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xff171827),

                            fontSize: 15,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      if (notificationCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.red,

                            borderRadius: BorderRadius.circular(10),
                          ),

                          child: Text(
                            notificationCount > 99
                                ? '99+'
                                : notificationCount.toString(),

                            style: const TextStyle(
                              color: Colors.white,

                              fontSize: 9,

                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                Divider(
                  height: 1,

                  color: isDarkMode
                      ? const Color(0xff292C40)
                      : const Color(0xffEEEEF5),
                ),

                // ==================================================
                // GOAL NOTIFICATION
                // ==================================================
                _NotificationItem(
                  icon: Icons.flag_rounded,

                  iconColor: const Color(0xff7C4DFF),

                  title: 'Goal Update',

                  message: 'Your current goal needs your attention.',

                  time: 'Today',
                ),

                // ==================================================
                // LEARNING NOTIFICATION
                // ==================================================
                _NotificationItem(
                  icon: Icons.school_rounded,

                  iconColor: const Color(0xff2563EB),

                  title: 'Learning Reminder',

                  message: 'Continue your learning journey today.',

                  time: 'Today',
                ),

                // ==================================================
                // TICKET NOTIFICATION
                // ==================================================
                _NotificationItem(
                  icon: Icons.confirmation_number_outlined,

                  iconColor: const Color(0xff10B981),

                  title: 'Ticket Update',

                  message: 'Your next learning ticket is ready.',

                  time: 'Yesterday',
                ),

                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ],
    ).then((_) {
      // ----------------------------------------------------------
      // Keep external callback available if needed later.
      // ----------------------------------------------------------

      if (onTap != null) {
        // Do not call automatically here.
        // Popup itself is already handled.
      }
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        _showNotificationPopup(context);
      },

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

// =================================================================
// NOTIFICATION ITEM
// =================================================================

class _NotificationItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String time;

  const _NotificationItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    final Color textColor = isDarkMode ? Colors.white : const Color(0xff171827);

    final Color secondaryColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // ======================================================
          // ICON
          // ======================================================
          Container(
            width: 36,
            height: 36,

            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),

              borderRadius: BorderRadius.circular(10),
            ),

            child: Icon(icon, color: iconColor, size: 18),
          ),

          const SizedBox(width: 10),

          // ======================================================
          // CONTENT
          // ======================================================
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  maxLines: 1,

                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    color: textColor,

                    fontSize: 12,

                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  message,

                  maxLines: 2,

                  overflow: TextOverflow.ellipsis,

                  style: TextStyle(
                    color: secondaryColor,

                    fontSize: 10,

                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  time,

                  style: TextStyle(color: secondaryColor, fontSize: 8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
