import 'package:flutter/material.dart';

import 'chat_bubble.dart';

class ChatList extends StatelessWidget {
  final List<Map<String, dynamic>> messages;

  const ChatList({super.key, required this.messages});

  @override
  Widget build(BuildContext context) {
    // ==========================================================
    // EMPTY CHAT
    // ==========================================================

    if (messages.isEmpty) {
      return const SizedBox.shrink();
    }

    // ==========================================================
    // CHAT LIST
    // ==========================================================

    return ListView.builder(
      reverse: true,

      padding: const EdgeInsets.only(top: 20, bottom: 20),

      physics: const BouncingScrollPhysics(),

      itemCount: messages.length,

      itemBuilder: (context, index) {
        final Map<String, dynamic> message =
            messages[messages.length - 1 - index];

        return ChatBubble(
          message: message['message'] as String,

          isUser: message['isUser'] as bool,

          time: message['time'] as String?,
        );
      },
    );
  }
}
