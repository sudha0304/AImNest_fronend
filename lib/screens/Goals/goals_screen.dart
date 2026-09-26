import 'package:flutter/material.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  // ============================================================
  // COLORS
  // ============================================================

  static const Color primaryColor = Color(0xFF6C3BFF);
  static const Color blueColor = Color(0xFF2563EB);
  static const Color greenColor = Color(0xFF22C55E);
  static const Color orangeColor = Color(0xFFF59E0B);
  static const Color redColor = Color(0xFFEF4444);

  // ============================================================
  // SEARCH
  // ============================================================

  final TextEditingController _searchController = TextEditingController();

  // ============================================================
  // CATEGORY
  // ============================================================

  int _selectedCategory = 0;

  final List<String> _categories = [
    'All',
    'DevOps',
    'AWS',
    'Cloud',
    'Kubernetes',
    'Career',
  ];

  // ============================================================
  // GOALS
  // ============================================================

  final List<Map<String, dynamic>> _goals = [
    {
      'id': 'goal_1',
      'title': 'Become a DevOps Engineer',
      'description': 'Build strong DevOps skills and become job ready.',
      'category': 'DevOps',
      'priority': 'High',
      'deadline': '30 Sep 2026',
      'completed': false,
      'tasks': <Map<String, dynamic>>[
        {'title': 'Learn Linux Fundamentals', 'completed': true},
        {'title': 'Learn Git and GitHub', 'completed': true},
        {'title': 'Learn Docker', 'completed': false},
        {'title': 'Learn Kubernetes', 'completed': false},
        {'title': 'Learn AWS', 'completed': false},
      ],
      'milestones': <Map<String, dynamic>>[
        {'title': 'Linux & Git Complete', 'completed': true},
        {'title': 'Docker Complete', 'completed': false},
        {'title': 'Kubernetes Complete', 'completed': false},
        {'title': 'AWS Complete', 'completed': false},
      ],
    },
    {
      'id': 'goal_2',
      'title': 'AWS Certification',
      'description': 'Prepare for AWS certification with structured learning.',
      'category': 'AWS',
      'priority': 'High',
      'deadline': '15 Oct 2026',
      'completed': false,
      'tasks': <Map<String, dynamic>>[
        {'title': 'Learn EC2', 'completed': true},
        {'title': 'Learn S3', 'completed': true},
        {'title': 'Learn IAM', 'completed': true},
        {'title': 'Learn VPC', 'completed': false},
        {'title': 'Practice Mock Exams', 'completed': false},
      ],
      'milestones': <Map<String, dynamic>>[
        {'title': 'AWS Fundamentals', 'completed': true},
        {'title': 'Core Services', 'completed': false},
        {'title': 'Mock Exam', 'completed': false},
      ],
    },
  ];

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool isDark = theme.brightness == Brightness.dark;

    final Color backgroundColor = isDark
        ? const Color(0xFF0D1020)
        : const Color(0xFFF6F7FB);

    final Color cardColor = isDark ? const Color(0xFF181B30) : Colors.white;

    final Color textColor = isDark ? Colors.white : const Color(0xFF151A2F);

    final Color secondaryTextColor = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    final visibleGoals = _getVisibleGoals();

    return Scaffold(
      backgroundColor: backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================
      appBar: AppBar(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        title: Text(
          'Goals',
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,
      ),

      // ========================================================
      // BODY
      // ========================================================
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),

          slivers: [
            // ==================================================
            // HEADER
            // ==================================================
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'My Goals 🎯',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Set goals, track progress and achieve more.',
                      style: TextStyle(color: secondaryTextColor, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),

            // ==================================================
            // SEARCH
            // ==================================================
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),

                child: TextField(
                  controller: _searchController,

                  onChanged: (_) {
                    setState(() {});
                  },

                  style: TextStyle(color: textColor),

                  decoration: InputDecoration(
                    hintText: 'Search goals...',

                    hintStyle: TextStyle(color: secondaryTextColor),

                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: secondaryTextColor,
                    ),

                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();

                              setState(() {});
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              color: secondaryTextColor,
                            ),
                          )
                        : null,

                    filled: true,

                    fillColor: cardColor,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),

                      borderSide: const BorderSide(
                        color: primaryColor,
                        width: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 26)),

            // ==================================================
            // CONTINUE GOAL
            // ==================================================
            SliverToBoxAdapter(
              child: _sectionTitle('Continue Goal', textColor),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 14)),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: _buildContinueGoal(
                  cardColor,
                  textColor,
                  secondaryTextColor,
                  isDark,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ==================================================
            // CATEGORIES
            // ==================================================
            SliverToBoxAdapter(child: _sectionTitle('Categories', textColor)),

            const SliverToBoxAdapter(child: SizedBox(height: 14)),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 46,

                child: ListView.separated(
                  padding: const EdgeInsets.only(left: 20, right: 20),

                  scrollDirection: Axis.horizontal,

                  physics: const BouncingScrollPhysics(),

                  itemCount: _categories.length,

                  separatorBuilder: (_, __) => const SizedBox(width: 10),

                  itemBuilder: (context, index) {
                    final bool selected = _selectedCategory == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = index;
                        });
                      },

                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),

                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),

                        decoration: BoxDecoration(
                          color: selected ? primaryColor : cardColor,

                          borderRadius: BorderRadius.circular(22),

                          border: Border.all(
                            color: selected
                                ? primaryColor
                                : isDark
                                ? Colors.white.withValues(alpha: .08)
                                : Colors.grey.shade200,
                          ),
                        ),

                        child: Text(
                          _categories[index],

                          style: TextStyle(
                            color: selected ? Colors.white : textColor,

                            fontSize: 11,

                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ==================================================
            // MY GOALS
            // ==================================================
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'My Goals',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    Text(
                      '${visibleGoals.length} goals',
                      style: TextStyle(color: secondaryTextColor, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 14)),

            // ==================================================
            // GOAL LIST
            // ==================================================
            if (visibleGoals.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: _buildEmptyState(
                    cardColor,
                    textColor,
                    secondaryTextColor,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final goal = visibleGoals[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),

                      child: _buildGoalCard(
                        goal,
                        cardColor,
                        textColor,
                        secondaryTextColor,
                        isDark,
                      ),
                    );
                  }, childCount: visibleGoals.length),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 130)),
          ],
        ),
      ),

      // ========================================================
      // NEW GOAL
      // ========================================================
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateGoalDialog,

        backgroundColor: primaryColor,

        foregroundColor: Colors.white,

        icon: const Icon(Icons.add_rounded),

        label: const Text(
          'New Goal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),

      child: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================================
  // CONTINUE GOAL
  // ============================================================

  Widget _buildContinueGoal(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    bool isDark,
  ) {
    final goal = _goals.first;

    final double progress = _calculateGoalProgress(goal);

    final int percentage = (progress * 100).round();

    final tasks = List<Map<String, dynamic>>.from(goal['tasks'] as List);

    final int completedTasks = tasks
        .where((task) => task['completed'] == true)
        .length;

    return GestureDetector(
      onTap: () {
        _openGoalDetails(goal, isDark);
      },

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF20264A) : const Color(0xFF2452C9),

          borderRadius: BorderRadius.circular(22),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .10),

              blurRadius: 14,

              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // --------------------------------------------------
            // TOP
            // --------------------------------------------------
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .15),

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: const Icon(
                    Icons.rocket_launch_rounded,
                    color: Colors.white,
                    size: 25,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        goal['title'] as String,

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        goal['description'] as String,

                        maxLines: 2,

                        overflow: TextOverflow.ellipsis,

                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .75),

                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --------------------------------------------------
            // PROGRESS LABEL
            // --------------------------------------------------
            Row(
              children: [
                const Text(
                  'Progress',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),

                const Spacer(),

                Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // --------------------------------------------------
            // PROGRESS
            // --------------------------------------------------
            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: LinearProgressIndicator(
                value: progress,

                minHeight: 7,

                backgroundColor: Colors.white.withValues(alpha: .18),

                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              '$completedTasks / ${tasks.length} Tasks Completed',

              style: TextStyle(
                color: Colors.white.withValues(alpha: .78),

                fontSize: 10,
              ),
            ),

            const SizedBox(height: 16),

            // --------------------------------------------------
            // BUTTON
            // --------------------------------------------------
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                onPressed: () {
                  _openGoalDetails(goal, isDark);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,

                  foregroundColor: isDark
                      ? const Color(0xFF4D35C8)
                      : const Color(0xFF2452C9),

                  elevation: 0,

                  padding: const EdgeInsets.symmetric(vertical: 13),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),

                child: const Text(
                  'Continue Goal',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // GOAL CARD
  // ============================================================

  Widget _buildGoalCard(
    Map<String, dynamic> goal,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    bool isDark,
  ) {
    final double progress = _calculateGoalProgress(goal);

    final int percentage = (progress * 100).round();

    final bool completed = goal['completed'] as bool;

    final Color color = _goalColor(goal['category'] as String);

    final tasks = List<Map<String, dynamic>>.from(goal['tasks'] as List);

    final int completedTasks = tasks
        .where((task) => task['completed'] == true)
        .length;

    return GestureDetector(
      onTap: () {
        _openGoalDetails(goal, isDark);
      },

      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: cardColor,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: .06)
                : Colors.grey.shade200,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? .08 : .035),

              blurRadius: 12,

              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              children: [
                // ------------------------------------------------
                // ICON
                // ------------------------------------------------
                Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Icon(
                    completed ? Icons.check_circle_rounded : Icons.flag_rounded,

                    color: color,
                  ),
                ),

                const SizedBox(width: 12),

                // ------------------------------------------------
                // TITLE
                // ------------------------------------------------
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        goal['title'] as String,

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        goal['description'] as String,

                        maxLines: 1,

                        overflow: TextOverflow.ellipsis,

                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // ------------------------------------------------
                // PERCENTAGE
                // ------------------------------------------------
                Text(
                  '$percentage%',

                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // ----------------------------------------------------
            // PROGRESS
            // ----------------------------------------------------
            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: LinearProgressIndicator(
                value: progress,

                minHeight: 7,

                backgroundColor: isDark
                    ? Colors.white.withValues(alpha: .07)
                    : Colors.grey.shade200,

                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),

            const SizedBox(height: 12),

            // ----------------------------------------------------
            // TASKS
            // ----------------------------------------------------
            Row(
              children: [
                Icon(
                  Icons.task_alt_rounded,
                  size: 14,
                  color: secondaryTextColor,
                ),

                const SizedBox(width: 5),

                Text(
                  '$completedTasks/${tasks.length} Tasks',

                  style: TextStyle(color: secondaryTextColor, fontSize: 10),
                ),

                const Spacer(),

                Icon(
                  Icons.calendar_today_rounded,
                  size: 13,
                  color: secondaryTextColor,
                ),

                const SizedBox(width: 5),

                Text(
                  goal['deadline'] as String,

                  style: TextStyle(color: secondaryTextColor, fontSize: 10),
                ),

                const SizedBox(width: 4),

                Icon(Icons.arrow_forward_ios_rounded, size: 12, color: color),
              ],
            ),

            const SizedBox(height: 11),

            // ----------------------------------------------------
            // TAGS
            // ----------------------------------------------------
            Row(
              children: [
                _tag(goal['category'] as String, color),

                const SizedBox(width: 7),

                _tag(
                  goal['priority'] as String,
                  goal['priority'] == 'High' ? redColor : orangeColor,
                ),

                const Spacer(),

                if (completed) _tag('Completed', greenColor),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TAG
  // ============================================================

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),

      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),

        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        text,

        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState(
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: cardColor,

        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          Icon(
            Icons.flag_outlined,
            size: 45,
            color: secondaryTextColor.withValues(alpha: .45),
          ),

          const SizedBox(height: 12),

          Text(
            'No goals found',

            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Create a new goal to get started.',

            textAlign: TextAlign.center,

            style: TextStyle(color: secondaryTextColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTER GOALS
  // ============================================================

  List<Map<String, dynamic>> _getVisibleGoals() {
    final String search = _searchController.text.trim().toLowerCase();

    return _goals.where((goal) {
      final String title = goal['title'].toString().toLowerCase();

      final String description = goal['description'].toString().toLowerCase();

      final String category = goal['category'].toString().toLowerCase();

      // --------------------------------------------------------
      // SEARCH
      // --------------------------------------------------------

      if (search.isNotEmpty) {
        final bool matchesSearch =
            title.contains(search) ||
            description.contains(search) ||
            category.contains(search);

        if (!matchesSearch) {
          return false;
        }
      }

      // --------------------------------------------------------
      // CATEGORY
      // --------------------------------------------------------

      if (_selectedCategory != 0) {
        final selected = _categories[_selectedCategory].toLowerCase();

        if (category != selected) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // ============================================================
  // GOAL PROGRESS
  // ============================================================

  double _calculateGoalProgress(Map<String, dynamic> goal) {
    if (goal['completed'] == true) {
      return 1.0;
    }

    final tasks = List<Map<String, dynamic>>.from(goal['tasks'] as List);

    if (tasks.isEmpty) {
      return 0.0;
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
                  onPressed: () {
                    final String name = nameController.text.trim();

                    if (name.isEmpty) {
                      _showMessage('Please enter a goal name.');
                      return;
                    }

                    final String deadline = targetDate == null
                        ? 'Not set'
                        : _formatDate(targetDate!);

                    setState(() {
                      _goals.insert(0, {
                        'id': DateTime.now().millisecondsSinceEpoch.toString(),

                        'title': name,

                        'description': descriptionController.text.trim().isEmpty
                            ? 'New goal'
                            : descriptionController.text.trim(),

                        'category': category,

                        'priority': priority,

                        'deadline': deadline,

                        'completed': false,

                        'tasks': <Map<String, dynamic>>[],

                        'milestones': <Map<String, dynamic>>[],
                      });
                    });

                    Navigator.pop(dialogContext);

                    _showMessage('Goal created successfully 🎯');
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

          onChanged: () {
            setState(() {});
          },

          onDelete: () {
            setState(() {
              _goals.removeWhere((item) => item['id'] == goal['id']);
            });

            Navigator.pop(sheetContext);

            _showMessage('Goal deleted.');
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

  final VoidCallback onChanged;

  final VoidCallback onDelete;

  const _GoalDetailsSheet({
    required this.goal,
    required this.isDark,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  State<_GoalDetailsSheet> createState() => _GoalDetailsSheetState();
}

class _GoalDetailsSheetState extends State<_GoalDetailsSheet> {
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
      return 0.0;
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

        const SizedBox(height: 18),

        // ------------------------------------------------------
        // COMPLETE
        // ------------------------------------------------------
        if (widget.goal['completed'] != true)
          SizedBox(
            width: double.infinity,

            child: ElevatedButton.icon(
              onPressed: _completeGoal,

              icon: const Icon(Icons.check_circle_outline_rounded),

              label: const Text('Mark Goal Completed'),

              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,

                foregroundColor: Colors.white,

                padding: const EdgeInsets.symmetric(vertical: 14),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          )
        else
          Container(
            width: double.infinity,

            padding: const EdgeInsets.symmetric(vertical: 14),

            decoration: BoxDecoration(
              color: greenColor.withValues(alpha: .10),

              borderRadius: BorderRadius.circular(14),
            ),

            child: const Center(
              child: Text(
                'Goal Completed ✓',

                style: TextStyle(
                  color: greenColor,

                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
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
  // COMPLETE GOAL
  // ============================================================

  void _completeGoal() {
    setState(() {
      widget.goal['completed'] = true;

      for (final task in _tasks) {
        task['completed'] = true;
      }

      for (final milestone in _milestones) {
        milestone['completed'] = true;
      }
    });

    widget.onChanged();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Goal completed successfully 🎉'),

        backgroundColor: greenColor,

        behavior: SnackBarBehavior.floating,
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
              onPressed: () {
                Navigator.pop(dialogContext);

                widget.onDelete();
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
