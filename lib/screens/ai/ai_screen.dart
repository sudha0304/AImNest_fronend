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
  // ============================================================
  // LOGGED-IN USER NAME
  // ============================================================

  final String userName;

  const AIScreen({super.key, required this.userName});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  // ============================================================
  // CURRENT CHAT
  // ============================================================

  final List<Map<String, dynamic>> _messages = [];

  // ============================================================
  // RECENT CONVERSATIONS
  // ============================================================

  final List<Map<String, dynamic>> _recentConversations = [];

  // ============================================================
  // AI TYPING
  // ============================================================

  bool _isTyping = false;

  // ============================================================
  // CURRENT CHAT TITLE
  // ============================================================

  String _currentChatTitle = 'New Chat';

  // ============================================================
  // CHAT SESSION ID
  // ============================================================

  int _chatSessionId = 0;

  // ============================================================
  // CURRENT USER NAME
  // ============================================================

  String get _displayName {
    final String name = widget.userName.trim();

    if (name.isEmpty) {
      return 'User';
    }

    return name;
  }

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  void _sendMessage(String text) {
    if (text.trim().isEmpty) {
      return;
    }

    final String cleanText = text.trim();

    // ==========================================================
    // CREATE CHAT TITLE FROM FIRST MESSAGE
    // ==========================================================

    if (_messages.isEmpty) {
      _currentChatTitle = _createChatTitle(cleanText);
    }

    // ==========================================================
    // CURRENT SESSION
    // ==========================================================

    final int currentSession = _chatSessionId;

    setState(() {
      _messages.add({
        'message': cleanText,
        'isUser': true,
        'time': _currentTime(),
      });

      _isTyping = true;
    });

    // ==========================================================
    // FAKE AI RESPONSE
    // ==========================================================

    Timer(const Duration(seconds: 1), () {
      if (!mounted) return;

      // ------------------------------------------------------
      // Ignore response if user started another chat
      // ------------------------------------------------------

      if (currentSession != _chatSessionId) {
        return;
      }

      setState(() {
        _messages.add({
          'message': _getReply(cleanText),
          'isUser': false,
          'time': _currentTime(),
        });

        _isTyping = false;
      });
    });
  }

  // ============================================================
  // CREATE CHAT TITLE
  // ============================================================

  String _createChatTitle(String message) {
    if (message.length <= 30) {
      return message;
    }

    return '${message.substring(0, 30)}...';
  }

  // ============================================================
  // SAVE CURRENT CONVERSATION
  // ============================================================

  void _saveCurrentConversation() {
    if (_messages.isEmpty) {
      return;
    }

    // ----------------------------------------------------------
    // Copy messages so future changes don't modify history
    // ----------------------------------------------------------

    final List<Map<String, dynamic>> savedMessages = _messages
        .map((message) => Map<String, dynamic>.from(message))
        .toList();

    final Map<String, dynamic> conversation = {
      'title': _currentChatTitle,
      'time': _currentTime(),
      'messages': savedMessages,
    };

    // ==========================================================
    // REMOVE SAME CHAT IF ALREADY EXISTS
    // ==========================================================

    _recentConversations.removeWhere(
      (item) => item['title'] == _currentChatTitle,
    );

    // ==========================================================
    // ADD NEWEST FIRST
    // ==========================================================

    _recentConversations.insert(0, conversation);

    // ==========================================================
    // KEEP ONLY LAST 20
    // ==========================================================

    if (_recentConversations.length > 20) {
      _recentConversations.removeRange(20, _recentConversations.length);
    }
  }

  // ============================================================
  // NEW CHAT
  // ============================================================

  void _startNewChat() {
    FocusScope.of(context).unfocus();

    // ==========================================================
    // SAVE CURRENT CHAT BEFORE CLEARING
    // ==========================================================

    _saveCurrentConversation();

    // ==========================================================
    // INVALIDATE OLD AI RESPONSE
    // ==========================================================

    _chatSessionId++;

    // ==========================================================
    // CLEAR CURRENT CHAT
    // ==========================================================

    setState(() {
      _messages.clear();

      _isTyping = false;

      _currentChatTitle = 'New Chat';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('New chat started'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  // ============================================================
  // RECENT CONVERSATIONS
  // ============================================================

  void _showRecentConversations() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final ThemeData theme = Theme.of(context);

        final bool isDarkMode = theme.brightness == Brightness.dark;

        final Color backgroundColor = isDarkMode
            ? const Color(0xff111322)
            : Colors.white;

        final Color textColor = isDarkMode
            ? Colors.white
            : const Color(0xff171827);

        final Color secondaryColor = isDarkMode
            ? Colors.grey.shade400
            : Colors.grey.shade600;

        return Container(
          height: MediaQuery.of(context).size.height * 0.72,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                // ==================================================
                // HANDLE
                // ==================================================
                const SizedBox(height: 10),

                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.grey.shade700
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                // ==================================================
                // HEADER
                // ==================================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recent Conversations',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              'Continue where you left off',
                              style: TextStyle(
                                color: secondaryColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                        },
                        icon: Icon(Icons.close_rounded, color: secondaryColor),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ==================================================
                // CONVERSATIONS
                // ==================================================
                Expanded(
                  child: _recentConversations.isEmpty
                      ? _buildEmptyHistory(
                          textColor: textColor,
                          secondaryColor: secondaryColor,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          physics: const BouncingScrollPhysics(),
                          itemCount: _recentConversations.length,
                          itemBuilder: (context, index) {
                            final Map<String, dynamic> conversation =
                                _recentConversations[index];

                            return _buildConversationItem(
                              context,
                              conversation,
                              textColor,
                              secondaryColor,
                              isDarkMode,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // EMPTY HISTORY
  // ============================================================

  Widget _buildEmptyHistory({
    required Color textColor,
    required Color secondaryColor,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: const Color(0xff7C4DFF).withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.history_rounded,
                color: Color(0xff7C4DFF),
                size: 34,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'No Recent Conversations',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Your previous chats will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CONVERSATION ITEM
  // ============================================================

  Widget _buildConversationItem(
    BuildContext context,
    Map<String, dynamic> conversation,
    Color textColor,
    Color secondaryColor,
    bool isDarkMode,
  ) {
    final String title = conversation['title'] as String;

    final String time = conversation['time'] as String;

    final List<Map<String, dynamic>> messages = List<Map<String, dynamic>>.from(
      conversation['messages'] as List,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _openConversation(conversation);

            Navigator.pop(context);
          },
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
                // ==================================================
                // ICON
                // ==================================================
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xff7C4DFF).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Color(0xff7C4DFF),
                    size: 21,
                  ),
                ),

                const SizedBox(width: 12),

                // ==================================================
                // TEXT
                // ==================================================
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
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '${messages.length} messages · $time',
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
      ),
    );
  }

  // ============================================================
  // OPEN OLD CONVERSATION
  // ============================================================

  void _openConversation(Map<String, dynamic> conversation) {
    FocusScope.of(context).unfocus();

    // ==========================================================
    // INVALIDATE OLD TIMER
    // ==========================================================

    _chatSessionId++;

    // ==========================================================
    // COPY OLD MESSAGES
    // ==========================================================

    final List<Map<String, dynamic>> oldMessages =
        (conversation['messages'] as List)
            .map((message) => Map<String, dynamic>.from(message as Map))
            .toList();

    setState(() {
      _messages
        ..clear()
        ..addAll(oldMessages);

      _isTyping = false;

      _currentChatTitle = conversation['title'] as String;
    });
  }

  // ============================================================
  // AI RESPONSE
  // ============================================================

  String _getReply(String message) {
    final String text = message.toLowerCase();

    final String displayName = _displayName;

    if (text.contains('hi') || text.contains('hello') || text.contains('hey')) {
      return 'Hello $displayName 👋\n\n'
          'Welcome to AImNest.\n'
          'How can I help you today?';
    }

    if (text.contains('aws')) {
      return 'AWS is one of the most popular cloud platforms.\n\n'
          'We can start from IAM, EC2, S3 and gradually move '
          'to DevOps services.';
    }

    if (text.contains('flutter')) {
      return 'Flutter is Google\'s cross-platform framework.\n\n'
          'We can build Android, iOS, Web and Desktop '
          'applications using a single codebase.';
    }

    if (text.contains('devops')) {
      return 'DevOps combines Development and Operations.\n\n'
          'We can create a complete roadmap covering Linux, '
          'Docker, Kubernetes, AWS and CI/CD.';
    }

    return 'I received your message:\n\n'
        '"$message"\n\n'
        'Later we\'ll connect me to Gemini or OpenAI so I can '
        'answer intelligently.';
  }

  // ============================================================
  // CURRENT TIME
  // ============================================================

  String _currentTime() {
    final DateTime now = DateTime.now();

    final int hour = now.hour > 12
        ? now.hour - 12
        : now.hour == 0
        ? 12
        : now.hour;

    final String minute = now.minute.toString().padLeft(2, '0');

    final String amPm = now.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $amPm';
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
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
                    // ============================================
                    // MENU
                    // ============================================
                    MenuButton(
                      onNewChat: _startNewChat,
                      onRecentHistory: _showRecentConversations,
                    ),

                    // ============================================
                    // NOTIFICATION
                    // ============================================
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
                    ? EmptyChat(userName: _displayName)
                    : Column(
                        children: [
                          // ==================================
                          // CHAT LIST
                          // ==================================
                          Expanded(child: ChatList(messages: _messages)),

                          // ==================================
                          // TYPING INDICATOR
                          // ==================================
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
