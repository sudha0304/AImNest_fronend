import 'package:flutter/material.dart';

class MenuButton extends StatelessWidget {
  final VoidCallback? onNewChat;
  final VoidCallback? onRecentHistory;

  const MenuButton({super.key, this.onNewChat, this.onRecentHistory});

  // ============================================================
  // OPEN SIDE MENU
  // ============================================================

  void _showMenu(BuildContext context) {
    showGeneralDialog(
      context: context,

      barrierDismissible: true,

      barrierLabel: 'AI Menu',

      barrierColor: Colors.black.withValues(alpha: 0.55),

      transitionDuration: const Duration(milliseconds: 280),

      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerLeft,

          child: _SideMenu(
            onNewChat: onNewChat,

            onRecentHistory: onRecentHistory,
          ),
        );
      },

      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final Animation<Offset> slideAnimation =
            Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );

        return SlideTransition(position: slideAnimation, child: child);
      },
    );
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
        _showMenu(context);
      },

      child: Container(
        width: 62,
        height: 62,

        decoration: BoxDecoration(
          color: theme.cardColor,

          shape: BoxShape.circle,

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDarkMode ? 0.30 : 0.08),

              blurRadius: 25,

              spreadRadius: 1,

              offset: const Offset(0, 8),
            ),
          ],
        ),

        child: Icon(
          Icons.menu_rounded,

          color: isDarkMode ? const Color(0xffB9A7FF) : const Color(0xff2B1F8A),

          size: 34,
        ),
      ),
    );
  }
}

// =================================================================
// SIDE MENU
// =================================================================

class _SideMenu extends StatelessWidget {
  final VoidCallback? onNewChat;
  final VoidCallback? onRecentHistory;

  const _SideMenu({this.onNewChat, this.onRecentHistory});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    final Color backgroundColor = isDarkMode
        ? const Color(0xff111322)
        : Colors.white;

    final Color textColor = isDarkMode ? Colors.white : const Color(0xff171827);

    final Color secondaryColor = isDarkMode
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return Material(
      color: Colors.transparent,

      child: SafeArea(
        right: false,

        child: Container(
          width: MediaQuery.of(context).size.width * 0.82,

          height: MediaQuery.of(context).size.height,

          decoration: BoxDecoration(
            color: backgroundColor,

            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(24),

              bottomRight: Radius.circular(24),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.30),

                blurRadius: 30,

                offset: const Offset(8, 0),
              ),
            ],
          ),

          child: Column(
            children: [
              // ==================================================
              // HEADER
              // ==================================================
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),

                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,

                      decoration: BoxDecoration(
                        color: const Color(0xff7C4DFF).withValues(alpha: 0.12),

                        borderRadius: BorderRadius.circular(14),
                      ),

                      child: const Icon(
                        Icons.smart_toy_rounded,

                        color: Color(0xff7C4DFF),

                        size: 24,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'AImNest AI',

                            style: TextStyle(
                              color: textColor,

                              fontSize: 17,

                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 3),

                          Text(
                            'Your AI assistant',

                            style: TextStyle(
                              color: secondaryColor,

                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },

                      icon: Icon(
                        Icons.close_rounded,

                        color: secondaryColor,

                        size: 23,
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

              const SizedBox(height: 16),

              // ==================================================
              // NEW CHAT
              // ==================================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),

                child: _MenuItem(
                  icon: Icons.add_comment_rounded,

                  title: 'New Chat',

                  subtitle: 'Start a fresh conversation',

                  textColor: textColor,

                  secondaryColor: secondaryColor,

                  isDarkMode: isDarkMode,

                  onTap: () {
                    Navigator.pop(context);

                    onNewChat?.call();
                  },
                ),
              ),

              const SizedBox(height: 8),

              // ==================================================
              // RECENT CONVERSATIONS
              // ==================================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),

                child: _MenuItem(
                  icon: Icons.history_rounded,

                  title: 'Recent Conversations',

                  subtitle: 'View your previous chats',

                  textColor: textColor,

                  secondaryColor: secondaryColor,

                  isDarkMode: isDarkMode,

                  onTap: () {
                    Navigator.pop(context);

                    onRecentHistory?.call();
                  },
                ),
              ),

              const Spacer(),

              // ==================================================
              // BOTTOM BRAND
              // ==================================================
              Padding(
                padding: const EdgeInsets.all(20),

                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,

                      color: Color(0xff7C4DFF),

                      size: 17,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      'AImNest AI',

                      style: TextStyle(
                        color: secondaryColor,

                        fontSize: 11,

                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =================================================================
// MENU ITEM
// =================================================================

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color textColor;
  final Color secondaryColor;
  final bool isDarkMode;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.textColor,
    required this.secondaryColor,
    required this.isDarkMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,

      borderRadius: BorderRadius.circular(16),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(16),

        child: Container(
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            color: isDarkMode
                ? const Color(0xff191C2D)
                : const Color(0xffF7F6FC),

            borderRadius: BorderRadius.circular(16),
          ),

          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,

                decoration: BoxDecoration(
                  color: const Color(0xff7C4DFF).withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(12),
                ),

                child: Icon(icon, color: const Color(0xff7C4DFF), size: 21),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: TextStyle(
                        color: textColor,

                        fontSize: 13,

                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,

                      style: TextStyle(color: secondaryColor, fontSize: 10),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,

                color: secondaryColor,

                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
