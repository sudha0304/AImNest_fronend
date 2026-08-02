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
  //------------------------------------------------
  // Chat Messages
  //------------------------------------------------

  final List<Map<String, dynamic>> _messages = [];

  //------------------------------------------------
  // AI Typing
  //------------------------------------------------

  bool _isTyping = false;

  //------------------------------------------------
  // Send Message
  //------------------------------------------------

  void _sendMessage(String text) {
    setState(() {
      _messages.add({"message": text, "isUser": true, "time": _currentTime()});

      _isTyping = true;
    });

    Timer(const Duration(seconds: 1), () {
      if (!mounted) return;

      setState(() {
        _messages.add({
          "message": _getReply(text),
          "isUser": false,
          "time": _currentTime(),
        });

        _isTyping = false;
      });
    });
  }

  //------------------------------------------------
  // Fake AI Response
  //------------------------------------------------

  String _getReply(String message) {
    final text = message.toLowerCase();

    if (text.contains("hi") || text.contains("hello") || text.contains("hey")) {
      return "Hello Sudhakar 👋\n\nWelcome to AImNest.\nHow can I help you today?";
    }

    if (text.contains("aws")) {
      return "AWS is one of the most popular cloud platforms.\n\nWe can start from IAM, EC2, S3 and gradually move to DevOps services.";
    }

    if (text.contains("flutter")) {
      return "Flutter is Google's cross-platform framework.\n\nWe can build Android, iOS, Web and Desktop applications using a single codebase.";
    }

    if (text.contains("devops")) {
      return "DevOps combines Development and Operations.\n\nWe can create a complete roadmap covering Linux, Docker, Kubernetes, AWS and CI/CD.";
    }

    return "I received your message:\n\n\"$message\"\n\nLater we'll connect me to Gemini or OpenAI so I can answer intelligently.";
  }

  //------------------------------------------------
  // Current Time
  //------------------------------------------------

  String _currentTime() {
    final now = DateTime.now();

    final hour = now.hour > 12 ? now.hour - 12 : now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    final amPm = now.hour >= 12 ? "PM" : "AM";

    return "$hour:$minute $amPm";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),

      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              //------------------------------------------------
              // Top Bar
              //------------------------------------------------
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    MenuButton(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Menu Coming Soon")),
                        );
                      },
                    ),

                    NotificationButton(
                      notificationCount: 3,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Notifications Coming Soon"),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              //------------------------------------------------
              // Chat Area
              //------------------------------------------------
              Expanded(
                child: _messages.isEmpty
                    ? const EmptyChat()
                    : Column(
                        children: [
                          Expanded(child: ChatList(messages: _messages)),

                          if (_isTyping)
                            const Padding(
                              padding: EdgeInsets.only(left: 16, bottom: 12),
                              child: TypingIndicator(),
                            ),
                        ],
                      ),
              ),

              //------------------------------------------------
              // Chat Input
              //------------------------------------------------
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
