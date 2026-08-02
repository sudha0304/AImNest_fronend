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
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,

      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),

        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * .78,
        ),

        decoration: BoxDecoration(
          color: isUser ? const Color(0xff6C3BFF) : Colors.white,

          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(22),
            topRight: const Radius.circular(22),
            bottomLeft: Radius.circular(isUser ? 22 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 22),
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //-----------------------------------------
            // Message
            //-----------------------------------------
            Text(
              message,
              style: TextStyle(
                color: isUser ? Colors.white : const Color(0xff163D7A),
                fontSize: 16,
                height: 1.5,
              ),
            ),

            if (time != null) ...[
              const SizedBox(height: 8),

              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  time!,
                  style: TextStyle(
                    color: isUser ? Colors.white70 : Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
