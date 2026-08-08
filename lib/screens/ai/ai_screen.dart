import 'dart:async';

import 'package:flutter/material.dart';

import 'widgets/animated_background.dart';
import 'widgets/menu_button.dart';
import 'widgets/notification_button.dart';
import 'widgets/chat_input.dart';
import 'widgets/chat_list.dart';
import 'widgets/typing_indicator.dart';
import 'widgets/empty_chat.dart';

class AIScreen extends StatefulWidget {
  const AIScreen({super.key});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  // ============================================================
  // CHAT MESSAGES
  // ============================================================

  final List<Map<String, dynamic>> _messages = [];

  // ============================================================
  // AI TYPING
  // ============================================================

  bool _isTyping = false;

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  void _sendMessage(String text) {
    setState(() {
      _messages.add({'message': text, 'isUser': true, 'time': _currentTime()});

      _isTyping = true;
    });

    Timer(const Duration(seconds: 1), () {
      if (!mounted) return;

      setState(() {
        _messages.add({
          'message': _getReply(text),
          'isUser': false,
          'time': _currentTime(),
        });

        _isTyping = false;
      });
    });
  }

  // ============================================================
  // FAKE AI RESPONSE
  // ============================================================

  String _getReply(String message) {
    final text = message.toLowerCase();

    if (text.contains('hi') || text.contains('hello') || text.contains('hey')) {
      return 'Hello Sudhakar 👋\n\n'
          'Welcome to AImNest.\n'
          'How can I help you today?';
    }

    if (text.contains('aws')) {
      return 'AWS is one of the most popular cloud platforms.\n\n'
          'We can start from IAM, EC2, S3 and gradually move to DevOps services.';
    }

    if (text.contains('flutter')) {
      return 'Flutter is Google\'s cross-platform framework.\n\n'
          'We can build Android, iOS, Web and Desktop applications using a single codebase.';
    }

    if (text.contains('devops')) {
      return 'DevOps combines Development and Operations.\n\n'
          'We can create a complete roadmap covering Linux, Docker, Kubernetes, AWS and CI/CD.';
    }

    return 'I received your message:\n\n'
        '"$message"\n\n'
        'Later we\'ll connect me to Gemini or OpenAI so I can answer intelligently.';
  }

  // ============================================================
  // CURRENT TIME
  // ============================================================

  String _currentTime() {
    final now = DateTime.now();

    final hour = now.hour > 12
        ? now.hour - 12
        : now.hour == 0
        ? 12
        : now.hour;

    final minute = now.minute.toString().padLeft(2, '0');

    final amPm = now.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $amPm';
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      // ==========================================================
      // THEME-AWARE BACKGROUND
      // ==========================================================
      backgroundColor: theme.scaffoldBackgroundColor,

      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ==================================================
              // TOP BAR
              // ==================================================
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    // --------------------------------------------
                    // MENU
                    // --------------------------------------------
                    MenuButton(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Menu Coming Soon')),
                        );
                      },
                    ),

                    // --------------------------------------------
                    // NOTIFICATION
                    // --------------------------------------------
                    NotificationButton(
                      notificationCount: 3,

                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Notifications Coming Soon'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // ==================================================
              // CHAT AREA
              // ==================================================
              Expanded(
                child: _messages.isEmpty
                    ? const EmptyChat()
                    : Column(
                        children: [
                          // ----------------------------------------
                          // CHAT LIST
                          // ----------------------------------------
                          Expanded(child: ChatList(messages: _messages)),

                          // ----------------------------------------
                          // TYPING INDICATOR
                          // ----------------------------------------
                          if (_isTyping)
                            const Padding(
                              padding: EdgeInsets.only(left: 16, bottom: 12),

                              child: TypingIndicator(),
                            ),
                        ],
                      ),
              ),

              // ==================================================
              // CHAT INPUT
              // ==================================================
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),

                child: ChatInput(onSend: _sendMessage),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
