import 'package:flutter/material.dart';

import '../../services/api/api_client.dart';

import '../../services/auth/token_storage.dart';

import 'widgets/animated_background.dart';

import 'widgets/menu_button.dart';

import 'widgets/notification_button.dart';

import 'widgets/chat_input.dart';

import 'widgets/chat_list.dart';

import 'widgets/typing_indicator.dart';

import 'widgets/empty_chat.dart';

class AIScreen extends StatefulWidget {
  final String userName;

  const AIScreen({super.key, required this.userName});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  final ApiClient _apiClient = ApiClient();

  final TokenStorage _tokenStorage = TokenStorage();

  final List<Map<String, dynamic>> _messages = [];

  final List<Map<String, dynamic>> _recentConversations = [];

  bool _isTyping = false;

  bool _isLoadingHistory = false;

  int _unreadNotificationCount = 0;

  bool _isLoadingUnreadCount = false;

  String _currentChatTitle = 'New Chat';

  String? _conversationId;

  int _chatSessionId = 0;

  // Guided AI goal creation state. This reuses the existing chat UI.

  bool _goalInterviewActive = false;

  bool _isSavingGoal = false;

  String _goalDraftTitle = '';

  int _goalInterviewStep = 0;

  final List<String> _goalInterviewAnswers = [];

  final List<String> _goalInterviewQuestions = const [
    'What is your current skill level in this area: beginner, intermediate, or advanced?',

    'What experience do you already have? Mention tools, topics, or projects you have tried.',

    'How much time can you study each day or week?',

    'What is your target timeline, and what do you want to achieve at the end?',
  ];

  String get _displayName {
    final name = widget.userName.trim();

    return name.isEmpty ? 'User' : name;
  }

  @override
  void initState() {
    super.initState();

    _loadRecentConversations();

    _loadUnreadNotificationCount();
  }

  Future<String?> _getAccessToken() => _tokenStorage.getAccessToken();

  Future<void> _loadUnreadNotificationCount() async {
    if (_isLoadingUnreadCount) return;

    _isLoadingUnreadCount = true;

    try {
      final token = await _getAccessToken();

      if (token == null || token.trim().isEmpty) return;

      final result = await _apiClient.getUnreadNotificationCount(
        accessToken: token,
      );

      _checkResponse(result, 'Unable to load notification count.');

      final data = result['data'];

      final rawCount = data is Map
          ? (data['unreadCount'] ?? data['unread_count'] ?? data['count'])
          : null;

      final count = int.tryParse(rawCount?.toString() ?? '') ?? 0;

      if (!mounted) return;

      setState(() => _unreadNotificationCount = count);
    } catch (e) {
      debugPrint('Unable to load unread notification count: $e');
    } finally {
      _isLoadingUnreadCount = false;
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _isTyping) return;

    final cleanText = text.trim();

    if (_goalInterviewActive) {
      await _handleGoalInterviewAnswer(cleanText);

      return;
    }

    if (_looksLikeGoalRequest(cleanText)) {
      _startGoalInterview(cleanText);

      return;
    }

    final currentSession = _chatSessionId;

    if (_messages.isEmpty) {
      _currentChatTitle = _createChatTitle(cleanText);
    }

    setState(() {
      _messages.add({
        'message': cleanText,

        'isUser': true,

        'time': _currentTime(),
      });

      _isTyping = true;
    });

    try {
      final accessToken = await _getAccessToken();

      if (accessToken == null || accessToken.trim().isEmpty) {
        throw Exception('Login session expired. Please login again.');
      }

      if (currentSession != _chatSessionId || !mounted) return;

      if (_conversationId == null) {
        final result = await _apiClient.createConversation(
          title: _currentChatTitle,

          accessToken: accessToken,
        );

        _checkResponse(result, 'Unable to create AI conversation.');

        final data = result['data'] as Map<String, dynamic>? ?? {};

        _conversationId = data['id']?.toString();

        if (_conversationId == null || _conversationId!.isEmpty) {
          throw Exception('Backend did not return a conversation ID.');
        }
      }

      final result = await _apiClient.sendAIMessage(
        conversationId: _conversationId!,

        message: cleanText,

        accessToken: accessToken,
      );

      _checkResponse(result, 'AI request failed.');

      if (!mounted || currentSession != _chatSessionId) return;

      final data = result['data'] as Map<String, dynamic>? ?? {};

      final assistant = data['message'] as Map<String, dynamic>?;

      final reply =
          assistant?['content']?.toString() ??
          assistant?['body']?.toString() ??
          '';

      if (reply.trim().isEmpty) {
        throw Exception('AI returned an empty response.');
      }

      setState(() {
        _messages.add({
          'message': reply.trim(),

          'isUser': false,

          'time': _currentTime(),
        });

        _isTyping = false;
      });

      await _loadRecentConversations(showError: false);
    } catch (e) {
      if (!mounted || currentSession != _chatSessionId) return;

      setState(() => _isTyping = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_friendlyError(e)),

          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  bool _looksLikeGoalRequest(String text) {
    final value = text.toLowerCase();

    const phrases = [
      'my goal',

      'create a goal',

      'create goal',

      'set a goal',

      'goal is',

      'roadmap for',

      'learning roadmap',

      'i want to become',

      'i want to learn',

      'want to become',

      'want to learn',

      'help me become',

      'career goal',

      'ஆகணும்',

      'ஆக வேண்டும்',

      'கற்க வேண்டும்',

      'கற்றுக்கொள்ள',
    ];

    return phrases.any(value.contains);
  }

  String _extractGoalTitle(String request) {
    var title = request.trim();

    final patterns = <RegExp>[
      RegExp(
        r"^(?:i want to become|i want to learn|want to become|want to learn|help me become)\s+",

        caseSensitive: false,
      ),

      RegExp(
        r"^(?:my goal is|my goal|create a goal for|create goal for|goal is|roadmap for)\s*",

        caseSensitive: false,
      ),
    ];

    for (final pattern in patterns) {
      title = title.replaceFirst(pattern, '');
    }

    title = title.replaceAll(RegExp(r'[.!?]+$'), '').trim();

    if (title.length > 70) title = title.substring(0, 70).trim();

    if (title.isEmpty) title = request.trim();

    return title[0].toUpperCase() + title.substring(1);
  }

  void _startGoalInterview(String request) {
    FocusScope.of(context).unfocus();

    _goalDraftTitle = _extractGoalTitle(request);

    _goalInterviewStep = 0;

    _goalInterviewAnswers.clear();

    _goalInterviewActive = true;

    _currentChatTitle = 'Goal: $_goalDraftTitle';

    setState(() {
      _messages.add({
        'message': request,

        'isUser': true,

        'time': _currentTime(),
      });

      _messages.add({
        'message':
            'Let’s build your "$_goalDraftTitle" goal. I’ll ask four quick questions so the roadmap matches your current skills.\n\nQuestion 1/4\n${_goalInterviewQuestions[0]}',

        'isUser': false,

        'time': _currentTime(),
      });
    });
  }

  Future<void> _handleGoalInterviewAnswer(String answer) async {
    if (_isTyping || _isSavingGoal) return;

    final currentSession = _chatSessionId;

    setState(() {
      _messages.add({
        'message': answer,

        'isUser': true,

        'time': _currentTime(),
      });

      _isTyping = true;
    });

    _goalInterviewAnswers.add(answer);

    if (_goalInterviewStep < _goalInterviewQuestions.length - 1) {
      _goalInterviewStep++;

      if (!mounted || currentSession != _chatSessionId) return;

      setState(() {
        _messages.add({
          'message':
              'Question ${_goalInterviewStep + 1}/${_goalInterviewQuestions.length}\n${_goalInterviewQuestions[_goalInterviewStep]}',

          'isUser': false,

          'time': _currentTime(),
        });

        _isTyping = false;
      });

      return;
    }

    await _createAnalyzedGoal(currentSession);
  }

  DateTime _calculateGoalDeadline(String timeline, DateTime createdAt) {
    final value = timeline.toLowerCase();

    // Accept numeric durations such as 7 days, 2 weeks, 1 month, or 1 year.
    final match = RegExp(
      r'\b(\d+)\s*(days?|weeks?|months?|years?)\b',
      caseSensitive: false,
    ).firstMatch(value);

    if (match == null) {
      // Avoid inventing a long 90-day deadline when the answer does not
      // contain a recognizable duration. Use one month as a safe fallback.
      return _addCalendarMonths(createdAt, 1);
    }

    final amount = int.tryParse(match.group(1) ?? '') ?? 1;
    final unit = (match.group(2) ?? 'month').toLowerCase();
    final count = amount < 1 ? 1 : amount;

    if (unit.startsWith('day')) {
      return DateTime(createdAt.year, createdAt.month, createdAt.day + count);
    }
    if (unit.startsWith('week')) {
      return DateTime(
        createdAt.year,
        createdAt.month,
        createdAt.day + count * 7,
      );
    }
    if (unit.startsWith('year')) {
      return _addCalendarMonths(createdAt, count * 12);
    }
    return _addCalendarMonths(createdAt, count);
  }

  DateTime _addCalendarMonths(DateTime date, int monthsToAdd) {
    final targetMonthIndex = date.month - 1 + monthsToAdd;
    final targetYear = date.year + targetMonthIndex ~/ 12;
    final targetMonth = targetMonthIndex % 12 + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = date.day > lastDayOfTargetMonth
        ? lastDayOfTargetMonth
        : date.day;
    return DateTime(targetYear, targetMonth, targetDay);
  }

  Future<void> _createAnalyzedGoal(int currentSession) async {
    _isSavingGoal = true;

    try {
      final token = await _getAccessToken();

      if (token == null || token.trim().isEmpty) {
        throw Exception('Login session expired. Please login again.');
      }

      if (!mounted || currentSession != _chatSessionId) return;

      final answers = StringBuffer()
        ..writeln('Goal: $_goalDraftTitle')
        ..writeln('Learner assessment from AI chat:')
        ..writeln('Current skill level: ${_goalInterviewAnswers[0]}')
        ..writeln('Existing experience: ${_goalInterviewAnswers[1]}')
        ..writeln('Available study time: ${_goalInterviewAnswers[2]}')
        ..writeln(
          'Target timeline and expected outcome: ${_goalInterviewAnswers[3]}',
        );

      // Use the timeline the learner entered in question 4 instead of a
      // fixed 90-day deadline. For example, "1 month" means one calendar
      // month from the date the goal is created.
      final timeline = _goalInterviewAnswers[3];
      final deadline = _calculateGoalDeadline(timeline, DateTime.now());
      final deadlineString =
          '${deadline.year.toString().padLeft(4, '0')}-'
          '${deadline.month.toString().padLeft(2, '0')}-'
          '${deadline.day.toString().padLeft(2, '0')}';

      final createResult = await _apiClient.createGoal(
        accessToken: token,

        title: _goalDraftTitle,

        description: answers.toString().trim(),

        category: 'Learning',

        priority: 'high',

        deadline: deadlineString,
      );

      _checkResponse(createResult, 'Unable to save the goal.');

      final created = createResult['data'];

      if (created is! Map) {
        throw Exception(
          'Goal was saved but the backend did not return goal details.',
        );
      }

      final goal = Map<String, dynamic>.from(created);

      final goalId = goal['id']?.toString();

      if (goalId == null || goalId.isEmpty) {
        throw Exception('Goal was saved but the goal ID was missing.');
      }

      // Prevent a second goal from being created if a later analysis call fails.

      _goalInterviewActive = false;

      Map<String, dynamic>? ticketResult;

      Map<String, dynamic> analysis = <String, dynamic>{};

      try {
        // This existing endpoint also runs and persists GoalAnalyzer analysis.

        final result = await _apiClient.generateGoalTickets(
          goalId: goalId,

          accessToken: token,
        );

        _checkResponse(result, 'Roadmap task generation failed.');

        final raw = result['data'];

        if (raw is Map) ticketResult = Map<String, dynamic>.from(raw);

        final savedAnalysisResult = await _apiClient.getGoalAnalysis(
          goalId: goalId,

          accessToken: token,
        );

        _checkResponse(
          savedAnalysisResult,

          'Goal saved, but analysis could not be loaded.',
        );

        final savedAnalysis = savedAnalysisResult['data'];

        if (savedAnalysis is Map) {
          analysis = Map<String, dynamic>.from(savedAnalysis);
        }
      } catch (ticketError) {
        debugPrint('GOAL TICKET GENERATION ERROR: $ticketError');

        // If ticket generation failed before analysis was saved, use the existing

        // analyze endpoint as a fallback and still show the analysis to the user.

        final analysisResult = await _apiClient.analyzeGoal(
          goalId: goalId,

          accessToken: token,
        );

        _checkResponse(analysisResult, 'Goal saved, but AI analysis failed.');

        final analysisData = analysisResult['data'];

        if (analysisData is Map) {
          analysis = Map<String, dynamic>.from(analysisData);
        }
      }

      final topicsRaw = analysis['topics'];

      final topics = topicsRaw is List ? topicsRaw : const [];

      final sequenceRaw = analysis['learning_sequence'];

      final sequence = sequenceRaw is List ? sequenceRaw : const [];

      final gapsRaw = analysis['skill_gaps'];

      final gaps = gapsRaw is List ? gapsRaw : const [];

      final roadmap = StringBuffer()
        ..writeln('🎯 Goal saved: $_goalDraftTitle')
        ..writeln()
        ..writeln('🧠 **Your AI assessment**')
        ..writeln(
          analysis['summary']?.toString() ?? 'Your goal analysis is ready.',
        )
        ..writeln(
          'Current level: ${analysis['learner_level'] ?? _goalInterviewAnswers[0]}',
        )
        ..writeln(
          'Recommended difficulty: ${analysis['recommended_difficulty'] ?? 'Personalized'}',
        );

      if (gaps.isNotEmpty) {
        roadmap
          ..writeln()
          ..writeln('**Skill gaps to work on**');

        for (final gap in gaps) {
          roadmap.writeln('• $gap');
        }
      }

      if (topics.isNotEmpty) {
        roadmap
          ..writeln()
          ..writeln('**Recommended topics**');

        for (final item in topics) {
          if (item is Map) {
            roadmap.writeln(
              '• ${item['title'] ?? 'Topic'} (${item['priority'] ?? 'medium'} priority)',
            );

            final reason = item['reason']?.toString();

            if (reason != null && reason.isNotEmpty) {
              roadmap.writeln('  $reason');
            }
          } else {
            roadmap.writeln('• $item');
          }
        }
      }

      if (sequence.isNotEmpty) {
        roadmap
          ..writeln()
          ..writeln('**Learning sequence**');

        for (var i = 0; i < sequence.length; i++) {
          roadmap.writeln('${i + 1}. ${sequence[i]}');
        }
      }

      if (ticketResult != null) {
        final tasks = ticketResult['tasks'] ?? ticketResult['tickets'];

        final count = tasks is List ? tasks.length : null;

        if (count != null) {
          roadmap
            ..writeln()
            ..writeln('✅ $count roadmap tasks generated and saved.');
        } else {
          roadmap
            ..writeln()
            ..writeln('✅ Roadmap task generation completed.');
        }
      } else {
        roadmap
          ..writeln()
          ..writeln(
            'Your goal and analysis are saved. You can generate tasks from the goal page if needed.',
          );
      }

      roadmap
        ..writeln()
        ..writeln('The goal is now available in your Goals page.');

      if (!mounted || currentSession != _chatSessionId) return;

      setState(() {
        _messages.add({
          'message': roadmap.toString().trim(),

          'isUser': false,

          'time': _currentTime(),
        });

        _goalInterviewActive = false;

        _isTyping = false;
      });

      await _loadRecentConversations(showError: false);
    } catch (e) {
      if (!mounted || currentSession != _chatSessionId) return;

      setState(() {
        _messages.add({
          'message':
              'I collected your answers, but could not finish the goal analysis/roadmap. ${_friendlyError(e)}\n\nIf the goal was saved before the error, it may already appear in your Goals page. Check the goal list before trying to create it again.',

          'isUser': false,

          'time': _currentTime(),
        });

        _isTyping = false;
      });
    } finally {
      _isSavingGoal = false;
    }
  }

  void _checkResponse(Map<String, dynamic> response, String fallback) {
    final status = response['statusCode'] as int? ?? 500;

    if (status < 200 || status >= 300) {
      throw Exception(_extractApiError(response) ?? fallback);
    }
  }

  String? _extractApiError(Map<String, dynamic> response) {
    final data = response['data'];

    if (data is Map<String, dynamic>) {
      final detail = data['detail'];

      if (detail is String && detail.trim().isNotEmpty) {
        return detail.trim();
      }

      final message = data['message'];

      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }

      if (detail is List && detail.isNotEmpty) {
        return detail.first.toString();
      }
    }

    return null;
  }

  String _friendlyError(Object error) {
    return error.toString().replaceFirst('Exception: ', '').trim();
  }

  Future<void> _loadRecentConversations({bool showError = true}) async {
    if (_isLoadingHistory) return;

    _isLoadingHistory = true;

    try {
      final token = await _getAccessToken();

      if (token == null || token.trim().isEmpty) return;

      final stopwatch = Stopwatch()..start();

      debugPrint('RECENT HISTORY: API request started');

      final result = await _apiClient.getConversations(accessToken: token);

      stopwatch.stop();

      debugPrint(
        'RECENT HISTORY: API completed in ${stopwatch.elapsedMilliseconds} ms',
      );

      _checkResponse(result, 'Unable to load recent conversations.');

      final data = result['data'];

      final List<dynamic> items = data is List
          ? data
          : data is Map<String, dynamic> && data['data'] is List
          ? data['data'] as List<dynamic>
          : <dynamic>[];

      final converted = <Map<String, dynamic>>[];

      for (final item in items) {
        if (item is! Map) continue;

        final map = Map<String, dynamic>.from(item);

        final id = map['id']?.toString();

        if (id == null || id.isEmpty) continue;

        final title = map['title']?.toString().trim();

        converted.add({
          'id': id,

          'title': title == null || title.isEmpty ? 'New Chat' : title,

          'time': _formatBackendTime(map['updatedAt'] ?? map['updated_at']),
        });
      }

      if (!mounted) return;

      setState(() {
        _recentConversations
          ..clear()
          ..addAll(converted);
      });
    } catch (e) {
      if (showError && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_friendlyError(e))));
      }
    } finally {
      _isLoadingHistory = false;
    }
  }

  Future<void> _openConversation(Map<String, dynamic> conversation) async {
    final id = conversation['id']?.toString();

    if (id == null || id.isEmpty) return;

    FocusScope.of(context).unfocus();

    _chatSessionId++;

    final session = _chatSessionId;

    Navigator.pop(context);

    setState(() {
      _messages.clear();

      _isTyping = true;

      _conversationId = id;

      _currentChatTitle = conversation['title']?.toString() ?? 'New Chat';

      _goalInterviewActive = false;

      _goalInterviewStep = 0;

      _goalInterviewAnswers.clear();
    });

    try {
      final token = await _getAccessToken();

      if (token == null || token.trim().isEmpty) {
        throw Exception('Login session expired. Please login again.');
      }

      final result = await _apiClient.getConversationMessages(
        conversationId: id,

        accessToken: token,
      );

      _checkResponse(result, 'Unable to load conversation messages.');

      final data = result['data'];

      final List<dynamic> items = data is List
          ? data
          : data is Map<String, dynamic> && data['data'] is List
          ? data['data'] as List<dynamic>
          : <dynamic>[];

      final loaded = <Map<String, dynamic>>[];

      for (final item in items) {
        if (item is! Map) continue;

        final map = Map<String, dynamic>.from(item);

        final content =
            map['content']?.toString() ?? map['body']?.toString() ?? '';

        if (content.trim().isEmpty) continue;

        loaded.add({
          'message': content,

          'isUser': map['role']?.toString().toLowerCase() == 'user',

          'time': _formatBackendTime(map['createdAt'] ?? map['created_at']),
        });
      }

      if (!mounted || session != _chatSessionId) return;

      setState(() {
        _messages
          ..clear()
          ..addAll(loaded);

        _isTyping = false;
      });
    } catch (e) {
      if (!mounted || session != _chatSessionId) return;

      setState(() {
        _messages.clear();

        _isTyping = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyError(e))));
    }
  }

  Future<void> _deleteConversation(String id) async {
    try {
      final token = await _getAccessToken();

      if (token == null || token.trim().isEmpty) {
        throw Exception('Login session expired. Please login again.');
      }

      final result = await _apiClient.deleteConversation(
        conversationId: id,

        accessToken: token,
      );

      _checkResponse(result, 'Unable to delete conversation.');

      if (_conversationId == id && mounted) {
        _chatSessionId++;

        setState(() {
          _conversationId = null;

          _messages.clear();

          _isTyping = false;

          _currentChatTitle = 'New Chat';
        });
      }

      await _loadRecentConversations(showError: false);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_friendlyError(e))));
    }
  }

  String _createChatTitle(String message) {
    if (message.length <= 30) return message;

    return '${message.substring(0, 30)}...';
  }

  void _startNewChat() {
    FocusScope.of(context).unfocus();

    _chatSessionId++;

    setState(() {
      _messages.clear();

      _isTyping = false;

      _conversationId = null;

      _currentChatTitle = 'New Chat';

      _goalInterviewActive = false;

      _goalInterviewStep = 0;

      _goalInterviewAnswers.clear();

      _isSavingGoal = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('New chat started'),

        duration: Duration(seconds: 1),
      ),
    );
  }

  void _showRecentConversations() {
    _loadRecentConversations(showError: false);

    showModalBottomSheet(
      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.transparent,

      builder: (sheetContext) {
        final theme = Theme.of(context);

        final dark = theme.brightness == Brightness.dark;

        final background = dark ? const Color(0xff111322) : Colors.white;

        final textColor = dark ? Colors.white : const Color(0xff171827);

        final secondary = dark ? Colors.grey.shade400 : Colors.grey.shade600;

        return Container(
          height: MediaQuery.of(context).size.height * 0.72,

          decoration: BoxDecoration(
            color: background,

            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),

          child: SafeArea(
            top: false,

            child: Column(
              children: [
                const SizedBox(height: 10),

                Container(
                  width: 42,

                  height: 5,

                  decoration: BoxDecoration(
                    color: dark ? Colors.grey.shade700 : Colors.grey.shade300,

                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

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

                              style: TextStyle(color: secondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),

                        icon: Icon(Icons.close_rounded, color: secondary),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: _isLoadingHistory
                      ? const Center(child: CircularProgressIndicator())
                      : _recentConversations.isEmpty
                      ? _buildEmptyHistory(
                          textColor: textColor,

                          secondaryColor: secondary,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),

                          itemCount: _recentConversations.length,

                          itemBuilder: (context, index) {
                            return _buildConversationItem(
                              context,

                              _recentConversations[index],

                              textColor,

                              secondary,

                              dark,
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

  Widget _buildConversationItem(
    BuildContext context,

    Map<String, dynamic> conversation,

    Color textColor,

    Color secondaryColor,

    bool dark,
  ) {
    final title = conversation['title']?.toString() ?? 'New Chat';

    final time = conversation['time']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: Material(
        color: Colors.transparent,

        borderRadius: BorderRadius.circular(16),

        child: InkWell(
          borderRadius: BorderRadius.circular(16),

          onTap: () => _openConversation(conversation),

          child: Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: dark ? const Color(0xff191C2D) : const Color(0xffF7F6FC),

              borderRadius: BorderRadius.circular(16),
            ),

            child: Row(
              children: [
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
                        time.isEmpty ? 'Conversation' : time,

                        style: TextStyle(color: secondaryColor, fontSize: 10),
                      ),
                    ],
                  ),
                ),

                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,

                    color: secondaryColor,

                    size: 20,
                  ),

                  onSelected: (value) {
                    if (value == 'delete') {
                      _deleteConversation(conversation['id'].toString());
                    }
                  },

                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(
                      value: 'delete',

                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatBackendTime(dynamic value) {
    if (value == null) return '';

    final raw = value.toString().trim();

    if (raw.isEmpty) return '';

    final parsed = DateTime.tryParse(raw);

    if (parsed == null) return raw;

    final local = parsed.toLocal();

    final hour = local.hour > 12
        ? local.hour - 12
        : local.hour == 0
        ? 12
        : local.hour;

    final minute = local.minute.toString().padLeft(2, '0');

    final amPm = local.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $amPm';
  }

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,

                  vertical: 15,
                ),

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    MenuButton(
                      onNewChat: _startNewChat,

                      onRecentHistory: _showRecentConversations,
                    ),

                    NotificationButton(
                      notificationCount: _unreadNotificationCount,
                    ),
                  ],
                ),
              ),

              Expanded(
                child: _messages.isEmpty
                    ? EmptyChat(userName: _displayName)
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
