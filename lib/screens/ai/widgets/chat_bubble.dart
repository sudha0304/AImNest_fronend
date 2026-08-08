import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final String? time;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final bool isDarkMode = theme.brightness == Brightness.dark;

    // ==========================================================
    // BUBBLE COLORS
    // ==========================================================

    final Color bubbleColor = isUser
        ? const Color(0xff6C3BFF)
        : theme.cardColor;

    final Color messageColor = isUser
        ? Colors.white
        : (isDarkMode ? const Color(0xffF1F0FF) : const Color(0xff163D7A));

    final Color timeColor = isUser
        ? Colors.white70
        : (isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,

      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),

        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * .78,
        ),

        decoration: BoxDecoration(
          // ====================================================
          // BUBBLE BACKGROUND
          // ====================================================
          color: bubbleColor,

          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(22),
            topRight: const Radius.circular(22),

            bottomLeft: Radius.circular(isUser ? 22 : 4),

            bottomRight: Radius.circular(isUser ? 4 : 22),
          ),

          // ====================================================
          // SHADOW
          // ====================================================
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDarkMode ? 0.25 : 0.06),

              blurRadius: 12,

              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ==================================================
            // MESSAGE
            // ==================================================
            Text(
              message,

              style: TextStyle(color: messageColor, fontSize: 16, height: 1.5),
            ),

            // ==================================================
            // TIME
            // ==================================================
            if (time != null) ...[
              const SizedBox(height: 8),

              Align(
                alignment: Alignment.bottomRight,

                child: Text(
                  time!,

                  style: TextStyle(color: timeColor, fontSize: 11),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
