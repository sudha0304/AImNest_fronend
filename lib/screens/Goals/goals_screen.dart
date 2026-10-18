import 'package:flutter/material.dart';

import '../../models/goal_analysis_model.dart';
import '../../services/goal_service.dart';

class LearningScreen extends StatefulWidget {
  final String? accessToken;

  const LearningScreen({super.key, this.accessToken});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  static const Color primaryColor = Color(0xFF2563EB);
  static const Color blueColor = Color(0xFF2563EB);
  static const Color greenColor = Color(0xFF22C55E);
  static const Color orangeColor = Color(0xFFF59E0B);

  final TextEditingController _searchController = TextEditingController();
  int _selectedTab = 0;

  final List<String> _tabs = ['All', 'In Progress', 'Not Started', 'Completed'];

  final GoalService _goalService = GoalService();
  final List<Map<String, dynamic>> _goals = [];
  bool _isLoadingGoals = false;
  String? _goalsError;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final token = widget.accessToken?.trim();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isLoadingGoals = false;
        _goalsError = 'Access token unavailable. Please sign in again.';
      });
      return;
    }

    setState(() {
      _isLoadingGoals = true;
      _goalsError = null;
    });

    try {
      final result = await _goalService.getGoals(accessToken: token);
      final mappedGoals = result.map(_mapGoalFromApi).toList();
      if (!mounted) return;
      setState(() {
        _goals
          ..clear()
          ..addAll(mappedGoals);
        _isLoadingGoals = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingGoals = false;
        _goalsError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Map<String, dynamic> _mapGoalFromApi(Map<String, dynamic> data) {
    final rawDeadline = data['deadline']?.toString() ?? '';
    String displayDeadline = rawDeadline;
    final parsedDeadline = DateTime.tryParse(rawDeadline);
    if (parsedDeadline != null) {
      displayDeadline = _formatDate(parsedDeadline);
    }

    return <String, dynamic>{
      'id': data['id']?.toString() ?? '',
      'title': data['title']?.toString() ?? 'Untitled goal',
      'description': data['description']?.toString() ?? '',
      'category': data['category']?.toString() ?? 'General',
      'priority': data['priority']?.toString() ?? 'Medium',
      'deadline': displayDeadline,
      'deadlineApi': rawDeadline,
      'status': data['status']?.toString() ?? 'active',
      'progress': (data['progress'] as num?)?.toInt() ?? 0,
      'completed': data['completed'] == true,
      'tasks': <Map<String, dynamic>>[],
      'milestones': <Map<String, dynamic>>[],
    };
  }

  String _apiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> _deleteGoalFromApi(Map<String, dynamic> goal) async {
    final token = widget.accessToken?.trim();
    final goalId = goal['id']?.toString() ?? '';
    if (token == null || token.isEmpty || goalId.isEmpty) {
      _showMessage('Cannot delete goal: token or goal ID is missing.');
      return;
    }

    try {
      await _goalService.deleteGoal(goalId: goalId, accessToken: token);
      if (!mounted) return;
      setState(() => _goals.removeWhere((item) => item['id'] == goalId));
      _showMessage('Goal deleted successfully.');
    } catch (e) {
      _showMessage(
        'Delete failed: ${e.toString().replaceFirst('Exception: ', '')}',
      );
      rethrow;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final background = isDark ? const Color(0xFF0D1020) : Colors.white;
    final card = isDark ? const Color(0xFF181B30) : Colors.white;
    final text = isDark ? Colors.white : const Color(0xFF101A3A);
    final secondary = isDark ? Colors.grey.shade400 : const Color(0xFF64708A);
    final goals = _visibleGoals();

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Goals',
                          style: TextStyle(
                            color: text,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${_goals.length} goals',
                          style: TextStyle(color: secondary, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.search_rounded, color: text, size: 27),
                  ),
                  IconButton(
                    onPressed: _loadGoals,
                    icon: Icon(Icons.refresh_rounded, color: text, size: 25),
                  ),
                  const SizedBox(width: 2),
                  FloatingActionButton.small(
                    heroTag: 'goals_top_add',
                    onPressed: _showCreateGoalDialog,
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    child: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 28),
                itemBuilder: (_, index) {
                  final selected = _selectedTab == index;
                  final count = _tabCount(index);
                  return InkWell(
                    onTap: () => setState(() => _selectedTab = index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text(
                              _tabs[index],
                              style: TextStyle(
                                color: selected ? primaryColor : text,
                                fontSize: 14,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? primaryColor.withValues(alpha: .10)
                                    : (isDark
                                          ? Colors.white10
                                          : const Color(0xFFF0F3F8)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  color: selected ? primaryColor : secondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 2.5,
                          width: selected ? 58 : 0,
                          color: primaryColor,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Divider(
              height: 1,
              color: isDark ? Colors.white10 : const Color(0xFFE8ECF3),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: text),
                decoration: InputDecoration(
                  hintText: 'Search goals...',
                  hintStyle: TextStyle(color: secondary, fontSize: 13),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: secondary,
                    size: 21,
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: Icon(Icons.close_rounded, color: secondary),
                        ),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xFF15182A)
                      : const Color(0xFFF7F9FC),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.white10 : const Color(0xFFE7EBF2),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: isDark ? Colors.white10 : const Color(0xFFE7EBF2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryColor),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _isLoadingGoals
                  ? const Center(child: CircularProgressIndicator())
                  : _goalsError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _goalsError!,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: secondary),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _loadGoals,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : goals.isEmpty
                  ? Center(
                      child: Text(
                        'No goals found. Tap + to create your first goal.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: secondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                      physics: const BouncingScrollPhysics(),
                      itemCount: goals.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: isDark
                            ? Colors.white10
                            : const Color(0xFFE9EDF4),
                      ),
                      itemBuilder: (_, index) => _buildCompactGoal(
                        goals[index],
                        text,
                        secondary,
                        card,
                        isDark,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _visibleGoals() {
    final query = _searchController.text.trim().toLowerCase();
    return _goals.where((goal) {
      final title = goal['title'].toString().toLowerCase();
      if (query.isNotEmpty &&
          !title.contains(query) &&
          !goal['description'].toString().toLowerCase().contains(query)) {
        return false;
      }
      final progress = _calculateGoalProgress(goal);
      if (_selectedTab == 1) return progress > 0 && progress < 1;
      if (_selectedTab == 2) return progress == 0;
      if (_selectedTab == 3) return progress >= 1;
      return true;
    }).toList();
  }

  int _tabCount(int tab) {
    if (tab == 0) return _goals.length;
    return _goals.where((goal) {
      final p = _calculateGoalProgress(goal);
      if (tab == 1) return p > 0 && p < 1;
      if (tab == 2) return p == 0;
      return p >= 1;
    }).length;
  }

  Widget _buildCompactGoal(
    Map<String, dynamic> goal,
    Color text,
    Color secondary,
    Color card,
    bool isDark,
  ) {
    final progress = _calculateGoalProgress(goal);
    final percentage = (progress * 100).round();
    final color = _goalColor(goal['category'] as String);
    final tasks = List<Map<String, dynamic>>.from(goal['tasks'] as List);
    final status = progress >= 1
        ? 'Completed'
        : progress > 0
        ? 'In Progress'
        : 'Not Started';
    final statusColor = status == 'Completed'
        ? greenColor
        : status == 'Not Started'
        ? orangeColor
        : primaryColor;
    return InkWell(
      onTap: () => _openGoalDetails(goal, isDark),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 74,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _goalIcon(goal['category'] as String),
                color: color,
                size: 26,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          goal['title'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: text,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Icon(
                        Icons.confirmation_num_outlined,
                        size: 14,
                        color: secondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${tasks.length} Tickets',
                        style: TextStyle(color: secondary, fontSize: 11),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            backgroundColor: isDark
                                ? Colors.white10
                                : const Color(0xFFE8EDF5),
                            valueColor: AlwaysStoppedAnimation(color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '$percentage%',
                        style: TextStyle(
                          color: text,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: secondary, size: 22),
          ],
        ),
      ),
    );
  }

  IconData _goalIcon(String category) {
    switch (category) {
      case 'Linux':
        return Icons.terminal_rounded;
      case 'Cloud':
        return Icons.cloud_outlined;
      case 'Kubernetes':
        return Icons.hub_outlined;
      case 'DevOps':
        return Icons.all_inclusive_rounded;
      case 'Security':
        return Icons.security_outlined;
      default:
        return Icons.dns_outlined;
    }
  }

  double _calculateGoalProgress(Map<String, dynamic> goal) {
    if (goal['completed'] == true) {
      return 1.0;
    }

    final tasks = List<Map<String, dynamic>>.from(goal['tasks'] as List);

    if (tasks.isEmpty) {
      final backendProgress = (goal['progress'] as num?)?.toInt() ?? 0;
      return (backendProgress.clamp(0, 100)) / 100.0;
    }

    final int completed = tasks
        .where((task) => task['completed'] == true)
        .length;

    return completed / tasks.length;
  }

  // ============================================================
  // GOAL COLOR
  // ============================================================

  Color _goalColor(String category) {
    switch (category) {
      case 'AWS':
        return orangeColor;

      case 'DevOps':
        return primaryColor;

      case 'Kubernetes':
        return greenColor;

      case 'Cloud':
        return blueColor;

      case 'Career':
        return const Color(0xFFEC4899);

      default:
        return primaryColor;
    }
  }

  // ============================================================
  // CREATE GOAL
  // ============================================================

  void _showCreateGoalDialog() {
    final nameController = TextEditingController();

    final descriptionController = TextEditingController();

    String category = 'DevOps';

    String priority = 'Medium';

    DateTime? targetDate;

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF181B30) : Colors.white,

              surfaceTintColor: Colors.transparent,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),

              title: Text(
                'Create Goal',

                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,

                  fontWeight: FontWeight.bold,
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    TextField(
                      controller: nameController,

                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),

                      decoration: _inputDecoration(
                        'Goal Name',
                        Icons.flag_rounded,
                        isDark,
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: descriptionController,

                      maxLines: 3,

                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                      ),

                      decoration: _inputDecoration(
                        'Description',
                        Icons.description_outlined,
                        isDark,
                      ),
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: category,

                      dropdownColor: isDark
                          ? const Color(0xFF20243D)
                          : Colors.white,

                      decoration: _inputDecoration(
                        'Category',
                        Icons.category_outlined,
                        isDark,
                      ),

                      items:
                          const [
                                'DevOps',
                                'AWS',
                                'Cloud',
                                'Kubernetes',
                                'Career',
                              ]
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),

                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        setDialogState(() {
                          category = value;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      initialValue: priority,

                      dropdownColor: isDark
                          ? const Color(0xFF20243D)
                          : Colors.white,

                      decoration: _inputDecoration(
                        'Priority',
                        Icons.priority_high_rounded,
                        isDark,
                      ),

                      items: const ['High', 'Medium', 'Low']
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item),
                            ),
                          )
                          .toList(),

                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }

                        setDialogState(() {
                          priority = value;
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    InkWell(
                      borderRadius: BorderRadius.circular(14),

                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,

                          initialDate: DateTime.now(),

                          firstDate: DateTime.now(),

                          lastDate: DateTime(2035),

                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: Theme.of(
                                  context,
                                ).colorScheme.copyWith(primary: primaryColor),
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (picked != null) {
                          setDialogState(() {
                            targetDate = picked;
                          });
                        }
                      },

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 15,
                        ),

                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF20243D)
                              : const Color(0xFFF7F8FC),

                          borderRadius: BorderRadius.circular(14),
                        ),

                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              color: primaryColor,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                targetDate == null
                                    ? 'Target Date'
                                    : _formatDate(targetDate!),

                                style: TextStyle(
                                  color: targetDate == null
                                      ? isDark
                                            ? Colors.grey.shade500
                                            : Colors.grey.shade600
                                      : isDark
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                            ),

                            Icon(
                              Icons.keyboard_arrow_down_rounded,

                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },

                  child: const Text('Cancel'),
                ),

                ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final description = descriptionController.text.trim();
                    final token = widget.accessToken?.trim();

                    if (name.isEmpty) {
                      _showMessage('Please enter a goal name.');
                      return;
                    }
                    if (description.isEmpty) {
                      _showMessage('Please enter a description.');
                      return;
                    }
                    if (targetDate == null) {
                      _showMessage('Please select a target date.');
                      return;
                    }
                    if (token == null || token.isEmpty) {
                      _showMessage(
                        'Access token unavailable. Please sign in again.',
                      );
                      return;
                    }

                    try {
                      final created = await _goalService.createGoal(
                        accessToken: token,
                        title: name,
                        description: description,
                        category: category,
                        priority: priority,
                        deadline: _apiDate(targetDate!),
                        status: 'active',
                        progress: 0,
                        completed: false,
                      );

                      if (!mounted || !dialogContext.mounted) return;
                      final mapped = _mapGoalFromApi(created);
                      setState(() => _goals.insert(0, mapped));
                      Navigator.pop(dialogContext);
                      _showMessage('Goal created successfully 🎯');
                    } catch (e) {
                      if (!mounted) return;
                      _showMessage(
                        'Create failed: ${e.toString().replaceFirst('Exception: ', '')}',
                      );
                    }
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,

                    foregroundColor: Colors.white,
                  ),

                  child: const Text('Create Goal'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration(String hint, IconData icon, bool isDark) {
    return InputDecoration(
      hintText: hint,

      prefixIcon: Icon(icon),

      filled: true,

      fillColor: isDark ? const Color(0xFF20243D) : const Color(0xFFF7F8FC),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: BorderSide.none,
      ),
    );
  }

  // ============================================================
  // OPEN DETAILS
  // ============================================================

  void _openGoalDetails(Map<String, dynamic> goal, bool isDark) {
    showModalBottomSheet(
      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.transparent,

      builder: (sheetContext) {
        return _GoalDetailsSheet(
          goal: goal,

          isDark: isDark,

          accessToken: widget.accessToken,

          onChanged: () {
            setState(() {});
          },

          onDelete: () async {
            await _deleteGoalFromApi(goal);
            if (!mounted || !sheetContext.mounted) return;
            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }

  // ============================================================
  // DATE
  // ============================================================

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} '
        '${months[date.month - 1]} '
        '${date.year}';
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),

          backgroundColor: primaryColor,

          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

// ==================================================================
// GOAL DETAILS SHEET
// ==================================================================

class _GoalDetailsSheet extends StatefulWidget {
  final Map<String, dynamic> goal;

  final bool isDark;

  final String? accessToken;

  final VoidCallback onChanged;

  final Future<void> Function() onDelete;

  const _GoalDetailsSheet({
    required this.goal,
    required this.isDark,
    this.accessToken,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  State<_GoalDetailsSheet> createState() => _GoalDetailsSheetState();
}

class _GoalDetailsSheetState extends State<_GoalDetailsSheet> {
  final GoalService _goalService = GoalService();

  GoalAnalysis? _goalAnalysis;

  bool _isAnalyzing = false;

  String? _analysisError;
  // ============================================================
  // COLORS
  // ============================================================

  static const Color primaryColor = Color(0xFF6C3BFF);

  static const Color greenColor = Color(0xFF22C55E);

  static const Color blueColor = Color(0xFF2563EB);

  static const Color orangeColor = Color(0xFFF59E0B);

  static const Color redColor = Color(0xFFEF4444);

  // ============================================================
  // TABS
  // ============================================================

  int _selectedTab = 0;

  final List<String> _tabs = ['Overview', 'Tasks', 'Milestones'];

  // ============================================================
  // TASKS
  // ============================================================

  List<Map<String, dynamic>> get _tasks {
    return List<Map<String, dynamic>>.from(widget.goal['tasks'] as List);
  }

  // ============================================================
  // MILESTONES
  // ============================================================

  List<Map<String, dynamic>> get _milestones {
    return List<Map<String, dynamic>>.from(widget.goal['milestones'] as List);
  }

  // ============================================================
  // PROGRESS
  // ============================================================

  double get _progress {
    if (widget.goal['completed'] == true) {
      return 1.0;
    }

    if (_tasks.isEmpty) {
      final backendProgress = (widget.goal['progress'] as num?)?.toInt() ?? 0;
      return backendProgress.clamp(0, 100) / 100.0;
    }

    final int completed = _tasks
        .where((task) => task['completed'] == true)
        .length;

    return completed / _tasks.length;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = widget.isDark
        ? const Color(0xFF0D1020)
        : const Color(0xFFF6F7FB);

    final Color cardColor = widget.isDark
        ? const Color(0xFF181B30)
        : Colors.white;

    final Color textColor = widget.isDark
        ? Colors.white
        : const Color(0xFF151A2F);

    final Color secondaryTextColor = widget.isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return Container(
      height: MediaQuery.of(context).size.height * .90,

      decoration: BoxDecoration(
        color: backgroundColor,

        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),

      child: Column(
        children: [
          // ==================================================
          // HANDLE
          // ==================================================
          const SizedBox(height: 12),

          Container(
            width: 45,
            height: 5,

            decoration: BoxDecoration(
              color: widget.isDark
                  ? Colors.grey.shade700
                  : Colors.grey.shade300,

              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // ==================================================
          // HEADER
          // ==================================================
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 10, 12),

            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,

                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: .12),

                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: const Icon(Icons.flag_rounded, color: primaryColor),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        widget.goal['title'] as String,

                        maxLines: 2,

                        overflow: TextOverflow.ellipsis,

                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        widget.goal['category'] as String,

                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: textColor),

                  onSelected: (value) {
                    if (value == 'delete') {
                      _confirmDelete();
                    }
                  },

                  itemBuilder: (context) {
                    return const [
                      PopupMenuItem(
                        value: 'delete',

                        child: Text('Delete Goal'),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),

          // ==================================================
          // TABS
          // ==================================================
          SizedBox(
            height: 45,

            child: ListView.builder(
              scrollDirection: Axis.horizontal,

              padding: const EdgeInsets.symmetric(horizontal: 20),

              itemCount: _tabs.length,

              itemBuilder: (context, index) {
                final bool selected = _selectedTab == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTab = index;
                    });
                  },

                  child: Container(
                    margin: const EdgeInsets.only(right: 10),

                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),

                    decoration: BoxDecoration(
                      color: selected ? primaryColor : cardColor,

                      borderRadius: BorderRadius.circular(22),
                    ),

                    child: Text(
                      _tabs[index],

                      style: TextStyle(
                        color: selected ? Colors.white : textColor,

                        fontSize: 12,

                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // ==================================================
          // CONTENT
          // ==================================================
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),

              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),

              child: _buildTabContent(cardColor, textColor, secondaryTextColor),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAB CONTENT
  // ============================================================

  Widget _buildTabContent(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    switch (_selectedTab) {
      case 1:
        return _buildTasks(cardColor, textColor, secondaryTextColor);

      case 2:
        return _buildMilestones(cardColor, textColor, secondaryTextColor);

      default:
        return _buildOverview(cardColor, textColor, secondaryTextColor);
    }
  }

  // ============================================================
  // OVERVIEW
  // ============================================================

  Widget _buildOverview(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    final int percentage = (_progress * 100).round();

    final int completedTasks = _tasks
        .where((task) => task['completed'] == true)
        .length;

    final int completedMilestones = _milestones
        .where((item) => item['completed'] == true)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        // ------------------------------------------------------
        // PROGRESS
        // ------------------------------------------------------
        Container(
          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: cardColor,

            borderRadius: BorderRadius.circular(20),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Goal Progress',

                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Text(
                    '$percentage%',

                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),

                child: LinearProgressIndicator(
                  value: _progress,

                  minHeight: 9,

                  backgroundColor: widget.isDark
                      ? Colors.white.withValues(alpha: .08)
                      : Colors.grey.shade200,

                  valueColor: const AlwaysStoppedAnimation(primaryColor),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ------------------------------------------------------
        // AI GOAL ANALYSIS
        // ------------------------------------------------------
        _buildAIAnalysisSection(cardColor, textColor, secondaryTextColor),

        const SizedBox(height: 14),

        // ------------------------------------------------------
        // ABOUT
        // ------------------------------------------------------
        Container(
          width: double.infinity,

          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            color: cardColor,

            borderRadius: BorderRadius.circular(20),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                'About this Goal',

                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                widget.goal['description'] as String,

                style: TextStyle(
                  color: secondaryTextColor,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // ------------------------------------------------------
        // STATS
        // ------------------------------------------------------
        Row(
          children: [
            Expanded(
              child: _statCard(
                cardColor,
                textColor,
                secondaryTextColor,
                '$completedTasks',
                'Tasks Done',
                greenColor,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _statCard(
                cardColor,
                textColor,
                secondaryTextColor,
                '${_tasks.length}',
                'Total Tasks',
                blueColor,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _statCard(
                cardColor,
                textColor,
                secondaryTextColor,
                '$completedMilestones',
                'Milestones',
                orangeColor,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: _statCard(
                cardColor,
                textColor,
                secondaryTextColor,
                widget.goal['deadline'] as String,
                'Target Date',
                primaryColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // AI GOAL ANALYSIS
  // ============================================================

  Future<void> _analyzeGoalWithAI() async {
    final goalId = widget.goal['id']?.toString();
    final accessToken = widget.accessToken?.trim();

    if (goalId == null || goalId.isEmpty) {
      setState(() {
        _analysisError = 'Goal ID is missing.';
      });
      return;
    }

    if (accessToken == null || accessToken.isEmpty) {
      setState(() {
        _analysisError =
            'Access token is not available. Pass the logged-in user access token to LearningScreen.';
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisError = null;
    });

    try {
      final result = await _goalService.analyzeGoal(
        goalId: goalId,
        accessToken: accessToken,
      );

      if (!mounted) return;

      setState(() {
        _goalAnalysis = result;
        _isAnalyzing = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isAnalyzing = false;
        _analysisError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Widget _buildAIAnalysisSection(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Goal Analysis',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Get a personalized learning analysis',
                      style: TextStyle(color: secondaryTextColor, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isAnalyzing ? null : _analyzeGoalWithAI,
              icon: _isAnalyzing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(
                _isAnalyzing ? 'Analyzing Goal...' : 'Analyze with AI',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: primaryColor.withValues(alpha: .55),
                disabledForegroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          if (_analysisError != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: redColor.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _analysisError!,
                style: const TextStyle(
                  color: redColor,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ],
          if (_goalAnalysis != null) ...[
            const SizedBox(height: 18),
            _buildAIAnalysisResult(textColor, secondaryTextColor),
          ],
        ],
      ),
    );
  }

  Widget _buildAIAnalysisResult(Color textColor, Color secondaryTextColor) {
    final analysis = _goalAnalysis!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analysis',
          style: TextStyle(
            color: textColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          analysis.summary,
          style: TextStyle(
            color: secondaryTextColor,
            fontSize: 12,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        _aiInfoRow(
          'Learner Level',
          analysis.learnerLevel,
          textColor,
          secondaryTextColor,
        ),
        _aiInfoRow(
          'Difficulty',
          analysis.recommendedDifficulty,
          textColor,
          secondaryTextColor,
        ),
        if (analysis.skillGaps.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Skill Gaps',
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...analysis.skillGaps.map(
            (gap) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      gap,
                      style: TextStyle(color: secondaryTextColor, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (analysis.topics.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Recommended Topics',
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...analysis.topics.map(
            (topic) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.isDark
                    ? Colors.white.withValues(alpha: .04)
                    : Colors.grey.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          topic.title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          topic.priority,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    topic.reason,
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (analysis.learningSequence.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Learning Sequence',
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...analysis.learningSequence.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: .12),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${entry.key + 1}',
                      style: const TextStyle(
                        color: primaryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: TextStyle(color: secondaryTextColor, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (analysis.expectations != null &&
            analysis.expectations!.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Expectations',
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            analysis.expectations!,
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _aiInfoRow(
    String label,
    String value,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: TextStyle(color: secondaryTextColor, fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STAT CARD
  // ============================================================

  Widget _statCard(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    String value,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: cardColor,

        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Text(
            value,

            maxLines: 1,

            overflow: TextOverflow.ellipsis,

            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,

            style: TextStyle(color: secondaryTextColor, fontSize: 10),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TASKS
  // ============================================================

  Widget _buildTasks(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tasks',

                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            IconButton(
              onPressed: _addTask,

              icon: const Icon(Icons.add_circle_rounded, color: primaryColor),
            ),
          ],
        ),

        const SizedBox(height: 8),

        if (_tasks.isEmpty)
          _emptySection(
            cardColor,
            textColor,
            secondaryTextColor,
            'No tasks yet',
            'Add tasks to track your progress.',
          )
        else
          ...List.generate(_tasks.length, (index) {
            final task = _tasks[index];

            final bool completed = task['completed'] as bool;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),

              decoration: BoxDecoration(
                color: cardColor,

                borderRadius: BorderRadius.circular(16),
              ),

              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 3,
                ),

                leading: GestureDetector(
                  onTap: () {
                    setState(() {
                      task['completed'] = !completed;
                    });

                    widget.onChanged();
                  },

                  child: Icon(
                    completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,

                    color: completed ? greenColor : secondaryTextColor,
                  ),
                ),

                title: Text(
                  task['title'] as String,

                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,

                    decoration: completed ? TextDecoration.lineThrough : null,
                  ),
                ),

                trailing: IconButton(
                  onPressed: () {
                    setState(() {
                      _tasks.removeAt(index);
                    });

                    widget.onChanged();
                  },

                  icon: Icon(
                    Icons.delete_outline_rounded,

                    color: redColor.withValues(alpha: .70),

                    size: 20,
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  // ============================================================
  // ADD TASK
  // ============================================================

  void _addTask() {
    final controller = TextEditingController();

    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: widget.isDark
              ? const Color(0xFF181B30)
              : Colors.white,

          title: const Text('Add Task'),

          content: TextField(
            controller: controller,

            autofocus: true,

            decoration: const InputDecoration(hintText: 'Task name'),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                final String title = controller.text.trim();

                if (title.isEmpty) {
                  return;
                }

                setState(() {
                  _tasks.add({'title': title, 'completed': false});
                });

                widget.onChanged();

                Navigator.pop(dialogContext);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,

                foregroundColor: Colors.white,
              ),

              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // MILESTONES
  // ============================================================

  Widget _buildMilestones(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Milestones',

                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            IconButton(
              onPressed: _addMilestone,

              icon: const Icon(Icons.add_circle_rounded, color: primaryColor),
            ),
          ],
        ),

        const SizedBox(height: 8),

        if (_milestones.isEmpty)
          _emptySection(
            cardColor,
            textColor,
            secondaryTextColor,
            'No milestones yet',
            'Add milestones for this goal.',
          )
        else
          ...List.generate(_milestones.length, (index) {
            final milestone = _milestones[index];

            final bool completed = milestone['completed'] as bool;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),

              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: cardColor,

                borderRadius: BorderRadius.circular(16),
              ),

              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        milestone['completed'] = !completed;
                      });

                      widget.onChanged();
                    },

                    child: Container(
                      width: 28,
                      height: 28,

                      decoration: BoxDecoration(
                        color: completed
                            ? greenColor.withValues(alpha: .12)
                            : primaryColor.withValues(alpha: .08),

                        shape: BoxShape.circle,
                      ),

                      child: Icon(
                        completed ? Icons.check_rounded : Icons.flag_outlined,

                        size: 16,

                        color: completed ? greenColor : primaryColor,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      milestone['title'] as String,

                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,

                        decoration: completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        _milestones.removeAt(index);
                      });

                      widget.onChanged();
                    },

                    icon: Icon(
                      Icons.delete_outline_rounded,

                      color: redColor.withValues(alpha: .70),

                      size: 20,
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  // ============================================================
  // ADD MILESTONE
  // ============================================================

  void _addMilestone() {
    final controller = TextEditingController();

    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: widget.isDark
              ? const Color(0xFF181B30)
              : Colors.white,

          title: const Text('Add Milestone'),

          content: TextField(
            controller: controller,

            autofocus: true,

            decoration: const InputDecoration(hintText: 'Milestone name'),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                final String title = controller.text.trim();

                if (title.isEmpty) {
                  return;
                }

                setState(() {
                  _milestones.add({'title': title, 'completed': false});
                });

                widget.onChanged();

                Navigator.pop(dialogContext);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,

                foregroundColor: Colors.white,
              ),

              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // EMPTY SECTION
  // ============================================================

  Widget _emptySection(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    String title,
    String subtitle,
  ) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(28),

      decoration: BoxDecoration(
        color: cardColor,

        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 42,

            color: secondaryTextColor.withValues(alpha: .45),
          ),

          const SizedBox(height: 10),

          Text(
            title,

            style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 4),

          Text(
            subtitle,

            textAlign: TextAlign.center,

            style: TextStyle(color: secondaryTextColor, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DELETE CONFIRMATION
  // ============================================================

  void _confirmDelete() {
    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: widget.isDark
              ? const Color(0xFF181B30)
              : Colors.white,

          title: const Text('Delete Goal?'),

          content: const Text('This goal and its tasks will be removed.'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                try {
                  await widget.onDelete();
                } catch (_) {
                  // The parent shows the API error message.
                }
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: redColor,

                foregroundColor: Colors.white,
              ),

              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
