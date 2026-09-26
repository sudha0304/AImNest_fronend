import 'package:flutter/material.dart';

import '../models/workspace_model.dart';
import '../../services/workspace_service.dart';

import 'create_workspace_screen.dart';
import 'widgets/member_avatar.dart';
import 'widgets/task_tile.dart';

class WorkspaceDetailsScreen extends StatefulWidget {
  final WorkspaceModel workspace;

  const WorkspaceDetailsScreen({super.key, required this.workspace});

  @override
  State<WorkspaceDetailsScreen> createState() => _WorkspaceDetailsScreenState();
}

class _WorkspaceDetailsScreenState extends State<WorkspaceDetailsScreen> {
  // ==========================================================
  // SERVICE
  // ==========================================================

  final WorkspaceService _workspaceService = WorkspaceService.instance;

  // ==========================================================
  // TAB
  // ==========================================================

  int _selectedTab = 0;

  final List<String> _tabs = const [
    'Overview',
    'Members',
    'Tasks',
    'Resources',
    'Activity',
  ];

  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color _accent = Color(0xff6C3BFF);
  static const Color _blue = Color(0xff2563EB);
  static const Color _green = Color(0xff22C55E);
  static const Color _orange = Color(0xffF59E0B);

  // ==========================================================
  // LOCAL DATA
  // ==========================================================

  late List<String> _members;

  final List<Map<String, dynamic>> _tasks = [
    {'title': 'Create Workspace', 'completed': true},
    {'title': 'Invite Members', 'completed': true},
    {'title': 'Add Learning Resources', 'completed': false},
    {'title': 'Create Milestones', 'completed': false},
    {'title': 'Complete First Goal', 'completed': false},
  ];

  final List<Map<String, dynamic>> _resources = [
    {
      'name': 'Architecture.pdf',
      'size': '2.4 MB',
      'type': 'PDF',
      'icon': Icons.picture_as_pdf_rounded,
      'color': Colors.red,
    },
    {
      'name': 'Study Notes.docx',
      'size': '890 KB',
      'type': 'Document',
      'icon': Icons.description_rounded,
      'color': _blue,
    },
    {
      'name': 'docker-compose.yml',
      'size': '5 KB',
      'type': 'Code',
      'icon': Icons.code_rounded,
      'color': _green,
    },
  ];

  final List<Map<String, dynamic>> _activities = [];

  // ==========================================================
  // INIT
  // ==========================================================

  @override
  void initState() {
    super.initState();

    _members = List<String>.from(widget.workspace.members);

    _activities.addAll([
      {
        'title': 'Workspace created',
        'subtitle': 'Workspace is ready to use',
        'icon': Icons.check_circle_rounded,
        'color': _green,
      },
      {
        'title': 'Members joined',
        'subtitle': '${_members.length} members',
        'icon': Icons.people_alt_rounded,
        'color': _blue,
      },
      {
        'title': 'Workspace goal',
        'subtitle': widget.workspace.goal,
        'icon': Icons.flag_rounded,
        'color': _accent,
      },
      {
        'title': 'Progress updated',
        'subtitle': '${(widget.workspace.progress * 100).toInt()}% completed',
        'icon': Icons.trending_up_rounded,
        'color': _orange,
      },
    ]);
  }

  // ==========================================================
  // STATUS
  // ==========================================================

  String get statusText {
    if (widget.workspace.progress >= .80) {
      return 'Almost Completed';
    }

    if (widget.workspace.progress >= .40) {
      return 'In Progress';
    }

    return 'Getting Started';
  }

  // ==========================================================
  // EDIT WORKSPACE
  // ==========================================================

  Future<void> _editWorkspace() async {
    final bool? updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateWorkspaceScreen(workspace: widget.workspace),
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      Navigator.pop(context, true);
    }
  }

  // ==========================================================
  // DELETE WORKSPACE
  // ==========================================================

  Future<void> _deleteWorkspace() async {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xff181B30) : Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.delete_forever_rounded,
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Delete Workspace',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete\n\n'
            '"${widget.workspace.name}"?\n\n'
            'This action cannot be undone.',
            style: TextStyle(
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
              height: 1.5,
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    _workspaceService.deleteWorkspace(widget.workspace.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        content: Text('${widget.workspace.name} deleted successfully'),
      ),
    );

    Navigator.pop(context, true);
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Color backgroundColor = isDark
        ? const Color(0xff0D1020)
        : const Color(0xffF6F7FB);

    final Color cardColor = isDark ? const Color(0xff181B30) : Colors.white;

    final Color primaryText = isDark ? Colors.white : const Color(0xff151A2F);

    final Color secondaryText = isDark
        ? Colors.grey.shade400
        : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: backgroundColor,

      // ======================================================
      // APP BAR
      // ======================================================
      appBar: AppBar(
        backgroundColor: backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: primaryText),
        ),

        title: Text(
          'Workspace Details',
          style: TextStyle(
            color: primaryText,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        actions: [
          IconButton(
            tooltip: 'Edit Workspace',
            onPressed: _editWorkspace,
            icon: const Icon(Icons.edit_rounded, color: _accent),
          ),
          IconButton(
            tooltip: 'Delete Workspace',
            onPressed: _deleteWorkspace,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
          ),
        ],
      ),

      // ======================================================
      // BODY
      // ======================================================
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroCard(
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      isDark: isDark,
                    ),

                    const SizedBox(height: 18),

                    _buildTabs(isDark: isDark, primaryText: primaryText),

                    const SizedBox(height: 18),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: _buildSelectedContent(
                        cardColor: cardColor,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ======================================================
      // FLOATING BUTTON
      // ======================================================
      floatingActionButton: FloatingActionButton(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        elevation: 6,
        onPressed: _showAddOptions,
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  // ==========================================================
  // HERO CARD
  // ==========================================================

  Widget _buildHeroCard({
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xff211B4A), Color(0xff151A35)]
              : const [Color(0xffF0EBFF), Color(0xffEEF4FF)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _accent.withValues(alpha: isDark ? .20 : .10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_accent, _blue]),
              borderRadius: BorderRadius.circular(19),
              boxShadow: [
                BoxShadow(
                  color: _accent.withValues(alpha: .25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.workspaces_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.workspace.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  widget.workspace.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _accent,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  widget.workspace.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // TABS
  // ==========================================================

  Widget _buildTabs({required bool isDark, required Color primaryText}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff181B30) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: .06) : Colors.grey.shade200,
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: List.generate(_tabs.length, (index) {
            final bool selected = _selectedTab == index;

            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTab = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? _accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _tabs[index],
                    style: TextStyle(
                      color: selected
                          ? Colors.white
                          : primaryText.withValues(alpha: .65),
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ==========================================================
  // SELECTED CONTENT
  // ==========================================================

  Widget _buildSelectedContent({
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    switch (_selectedTab) {
      case 0:
        return _buildOverviewTab(
          cardColor: cardColor,
          primaryText: primaryText,
          secondaryText: secondaryText,
          isDark: isDark,
        );

      case 1:
        return _buildMembersTab(
          cardColor: cardColor,
          primaryText: primaryText,
          secondaryText: secondaryText,
          isDark: isDark,
        );

      case 2:
        return _buildTasksTab(
          cardColor: cardColor,
          primaryText: primaryText,
          secondaryText: secondaryText,
          isDark: isDark,
        );

      case 3:
        return _buildResourcesTab(
          cardColor: cardColor,
          primaryText: primaryText,
          secondaryText: secondaryText,
          isDark: isDark,
        );

      case 4:
        return _buildActivityTab(
          cardColor: cardColor,
          primaryText: primaryText,
          secondaryText: secondaryText,
          isDark: isDark,
        );

      default:
        return const SizedBox();
    }
  }

  // ==========================================================
  // OVERVIEW
  // ==========================================================

  Widget _buildOverviewTab({
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    final int totalTasks = _tasks.length;

    final int completedTasks = _tasks
        .where((task) => task['completed'] == true)
        .length;

    final int pendingTasks = totalTasks - completedTasks;

    final int percentage = (widget.workspace.progress * 100).round();

    return Column(
      key: const ValueKey('overview'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          title: 'Workspace Overview',
          subtitle: 'Everything important at a glance',
          primaryText: primaryText,
          secondaryText: secondaryText,
          trailing: '$percentage%',
        ),

        const SizedBox(height: 14),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Progress Summary',
                      style: TextStyle(
                        color: primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _statusChip(text: statusText, color: _accent, isDark: isDark),
                ],
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  _metric(
                    value: '$percentage%',
                    label: 'Progress',
                    icon: Icons.trending_up_rounded,
                    color: _accent,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                  _divider(isDark),
                  _metric(
                    value: '$totalTasks',
                    label: 'Tasks',
                    icon: Icons.task_alt_rounded,
                    color: _blue,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                  _divider(isDark),
                  _metric(
                    value: '$completedTasks',
                    label: 'Completed',
                    icon: Icons.check_circle_rounded,
                    color: _green,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                  _divider(isDark),
                  _metric(
                    value: '${_members.length}',
                    label: 'Members',
                    icon: Icons.people_alt_rounded,
                    color: _orange,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Overall Progress',
                    style: TextStyle(
                      color: primaryText,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$percentage%',
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 9),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: widget.workspace.progress.clamp(0.0, 1.0),
                  minHeight: 10,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: .08)
                      : Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation(_accent),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _titleRow(
                title: 'Task Status',
                subtitle: 'Current task distribution',
                primaryText: primaryText,
                secondaryText: secondaryText,
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _taskStatusCard(
                      value: completedTasks,
                      label: 'Completed',
                      icon: Icons.check_circle_rounded,
                      color: _green,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _taskStatusCard(
                      value: pendingTasks,
                      label: 'Pending',
                      icon: Icons.pending_actions_rounded,
                      color: _orange,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              ..._tasks
                  .take(3)
                  .map(
                    (task) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _overviewTaskRow(
                        title: task['title'] as String,
                        completed: task['completed'] as bool,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                      ),
                    ),
                  ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _titleRow(
                title: 'Workspace Priority',
                subtitle: 'Priority configured for this workspace',
                primaryText: primaryText,
                secondaryText: secondaryText,
              ),
              const SizedBox(height: 15),
              _priorityRow(
                priority: widget.workspace.priority,
                primaryText: primaryText,
                secondaryText: secondaryText,
                isDark: isDark,
              ),
            ],
          ),
        ),

        if (widget.workspace.endDate != null) ...[
          const SizedBox(height: 14),
          _card(
            cardColor: cardColor,
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _titleRow(
                  title: 'Upcoming Deadline',
                  subtitle: 'Workspace target date',
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                ),
                const SizedBox(height: 14),
                _deadlineCard(
                  date: widget.workspace.endDate!,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _titleRow(
                title: 'Workspace Members',
                subtitle: '${_members.length} members in this workspace',
                primaryText: primaryText,
                secondaryText: secondaryText,
                trailing: TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedTab = 1;
                    });
                  },
                  child: const Text(
                    'View all',
                    style: TextStyle(color: _accent),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              if (_members.isEmpty)
                _emptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No members yet',
                  subtitle: 'Add members to collaborate',
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                )
              else
                Row(
                  children: [
                    MemberAvatar(members: _members.length),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _members.take(3).join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _buildInfoCard(
          cardColor: cardColor,
          primaryText: primaryText,
          secondaryText: secondaryText,
          isDark: isDark,
        ),
      ],
    );
  }

  // ==========================================================
  // MEMBERS
  // ==========================================================

  Widget _buildMembersTab({
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    return Column(
      key: const ValueKey('members'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          title: 'Workspace Members',
          subtitle: 'People working in this workspace',
          primaryText: primaryText,
          secondaryText: secondaryText,
          trailing: '${_members.length} Members',
        ),

        const SizedBox(height: 12),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          padding: 18,
          child: Column(
            children: [
              if (_members.isEmpty)
                _emptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No members yet',
                  subtitle: 'Add members to collaborate',
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                )
              else
                ...List.generate(_members.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _memberRow(
                      name: _members[index],
                      index: index,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      isDark: isDark,
                    ),
                  );
                }),

              const SizedBox(height: 4),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showAddMemberDialog,
                  icon: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: _accent,
                  ),
                  label: const Text(
                    'Add Member',
                    style: TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: _accent.withValues(alpha: .30)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // TASKS
  // ==========================================================

  Widget _buildTasksTab({
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    final int completed = _tasks
        .where((task) => task['completed'] == true)
        .length;

    return Column(
      key: const ValueKey('tasks'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          title: 'Workspace Tasks',
          subtitle: 'Track your workspace progress',
          primaryText: primaryText,
          secondaryText: secondaryText,
          trailing: '$completed/${_tasks.length}',
        ),

        const SizedBox(height: 12),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: isDark ? .12 : .06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(Icons.task_alt_rounded, color: _accent),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Task Progress',
                            style: TextStyle(
                              color: primaryText,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$completed of ${_tasks.length} tasks completed',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              ..._tasks.map((task) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskTile(
                    title: task['title'] as String,
                    completed: task['completed'] as bool,
                    onTap: () {
                      _showTaskDetails(
                        task['title'] as String,
                        task['completed'] as bool,
                      );
                    },
                  ),
                );
              }),

              const SizedBox(height: 4),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showAddTaskDialog,
                  icon: const Icon(Icons.add_task_rounded, color: _accent),
                  label: const Text(
                    'Add Task',
                    style: TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: _accent.withValues(alpha: .30)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // RESOURCES
  // ==========================================================

  Widget _buildResourcesTab({
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    return Column(
      key: const ValueKey('resources'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          title: 'Resources',
          subtitle: 'Learning materials and files',
          primaryText: primaryText,
          secondaryText: secondaryText,
          trailing: '${_resources.length} Files',
        ),

        const SizedBox(height: 12),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          padding: 14,
          child: Column(
            children: [
              if (_resources.isEmpty)
                _emptyState(
                  icon: Icons.folder_open_rounded,
                  title: 'No resources yet',
                  subtitle: 'Add files and learning materials',
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                )
              else
                ...List.generate(_resources.length, (index) {
                  final resource = _resources[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _resourceTile(
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      icon: resource['icon'] as IconData,
                      iconColor: resource['color'] as Color,
                      title: resource['name'] as String,
                      subtitle: '${resource['size']} • ${resource['type']}',
                      isDark: isDark,
                    ),
                  );
                }),

              const SizedBox(height: 4),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showAddResourceDialog,
                  icon: const Icon(Icons.upload_file_rounded, color: _accent),
                  label: const Text(
                    'Add Resource',
                    style: TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: _accent.withValues(alpha: .30)),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // ACTIVITY
  // ==========================================================

  Widget _buildActivityTab({
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    return Column(
      key: const ValueKey('activity'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeading(
          title: 'Recent Activity',
          subtitle: 'Latest workspace updates',
          primaryText: primaryText,
          secondaryText: secondaryText,
          trailing: 'Live',
        ),

        const SizedBox(height: 12),

        _card(
          cardColor: cardColor,
          isDark: isDark,
          padding: 18,
          child: Column(
            children: [
              ...List.generate(_activities.length, (index) {
                final activity = _activities[index];

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == _activities.length - 1 ? 0 : 20,
                  ),
                  child: _activityRow(
                    icon: activity['icon'] as IconData,
                    color: activity['color'] as Color,
                    title: activity['title'] as String,
                    subtitle: activity['subtitle'] as String,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // INFO CARD
  // ==========================================================

  Widget _buildInfoCard({
    required Color cardColor,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    return _card(
      cardColor: cardColor,
      isDark: isDark,
      padding: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Workspace Information',
            style: TextStyle(
              color: primaryText,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          _infoRow(
            icon: Icons.flag_rounded,
            label: 'Priority',
            value: widget.workspace.priority,
            color: _orange,
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),

          const SizedBox(height: 13),

          _infoRow(
            icon: Icons.category_rounded,
            label: 'Category',
            value: widget.workspace.category,
            color: _accent,
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),

          if (widget.workspace.startDate != null &&
              widget.workspace.endDate != null) ...[
            const SizedBox(height: 13),
            _infoRow(
              icon: Icons.calendar_month_rounded,
              label: 'Duration',
              value:
                  '${_formatDate(widget.workspace.startDate!)} → ${_formatDate(widget.workspace.endDate!)}',
              color: _blue,
              primaryText: primaryText,
              secondaryText: secondaryText,
            ),
          ],

          const SizedBox(height: 13),

          _infoRow(
            icon: Icons.timelapse_rounded,
            label: 'Status',
            value: statusText,
            color: _green,
            primaryText: primaryText,
            secondaryText: secondaryText,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // CARD
  // ==========================================================

  Widget _card({
    required Color cardColor,
    required bool isDark,
    required Widget child,
    double padding = 16,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: .06) : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? .12 : .035),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  // ==========================================================
  // SECTION HEADING
  // ==========================================================

  Widget _buildSectionHeading({
    required String title,
    required String subtitle,
    required Color primaryText,
    required Color secondaryText,
    String? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: secondaryText, fontSize: 12),
              ),
            ],
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: const TextStyle(
              color: _accent,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
      ],
    );
  }

  // ==========================================================
  // TITLE ROW
  // ==========================================================

  Widget _titleRow({
    required String title,
    required String subtitle,
    required Color primaryText,
    required Color secondaryText,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(color: secondaryText, fontSize: 11),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  // ==========================================================
  // METRIC
  // ==========================================================

  Widget _metric({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 18),
          ),

          const SizedBox(height: 7),

          Text(
            value,
            style: TextStyle(
              color: primaryText,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: secondaryText,
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // DIVIDER
  // ==========================================================

  Widget _divider(bool isDark) {
    return Container(
      width: 1,
      height: 55,
      color: isDark ? Colors.white.withValues(alpha: .08) : Colors.grey.shade200,
    );
  }

  // ==========================================================
  // TASK STATUS CARD
  // ==========================================================

  Widget _taskStatusCard({
    required int value,
    required String label,
    required IconData icon,
    required Color color,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: .035) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 19),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(color: secondaryText, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // OVERVIEW TASK
  // ==========================================================

  Widget _overviewTaskRow({
    required String title,
    required bool completed,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    final Color color = completed ? _green : _orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: .035)
            : const Color(0xffF7F8FC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(
            completed
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: color,
            size: 20,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: primaryText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                decoration: completed
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
          ),

          Text(
            completed ? 'Done' : 'Pending',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // PRIORITY
  // ==========================================================

  Widget _priorityRow({
    required String priority,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    final String normalized = priority.toLowerCase();

    final Color color = normalized.contains('high')
        ? Colors.red
        : normalized.contains('medium')
        ? _orange
        : _green;

    final double level = normalized.contains('high')
        ? .90
        : normalized.contains('medium')
        ? .60
        : .30;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: .035)
            : const Color(0xffF7F8FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),

              const SizedBox(width: 8),

              Text(
                priority,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              Text(
                'Current priority',
                style: TextStyle(color: secondaryText, fontSize: 10),
              ),
            ],
          ),

          const SizedBox(height: 11),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: level,
              minHeight: 7,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: .08)
                  : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // DEADLINE
  // ==========================================================

  Widget _deadlineCard({
    required DateTime date,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    final DateTime now = DateTime.now();
    final bool overdue = date.isBefore(now);

    final int days = date.difference(now).inDays;

    final Color color = overdue ? Colors.red : _blue;

    String label;

    if (overdue) {
      label = 'Past due';
    } else if (days == 0) {
      label = 'Due today';
    } else if (days == 1) {
      label = 'Due tomorrow';
    } else {
      label = '$days days remaining';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: .035)
            : const Color(0xffF7F8FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(Icons.calendar_month_rounded, color: color, size: 21),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Workspace target date',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(date),
                  style: TextStyle(color: secondaryText, fontSize: 11),
                ),
              ],
            ),
          ),

          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // STATUS CHIP
  // ==========================================================

  Widget _statusChip({
    required String text,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? .14 : .09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================================
  // MEMBER ROW
  // ==========================================================

  Widget _memberRow({
    required String name,
    required int index,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
  }) {
    const List<Color> colors = [_accent, _blue, _green, _orange];

    final Color avatarColor = colors[index % colors.length];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff20243D) : const Color(0xffF7F8FC),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: avatarColor.withValues(alpha: .15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: TextStyle(
                  color: avatarColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  index == 0 ? 'Owner' : 'Member',
                  style: TextStyle(color: secondaryText, fontSize: 11),
                ),
              ],
            ),
          ),

          if (index == 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: _accent.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Owner',
                style: TextStyle(
                  color: _accent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================================
  // RESOURCE TILE
  // ==========================================================

  Widget _resourceTile({
    required Color primaryText,
    required Color secondaryText,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xff20243D) : const Color(0xffF7F8FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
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
                    color: primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: secondaryText, fontSize: 11),
                ),
              ],
            ),
          ),

          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: secondaryText),
        ],
      ),
    );
  }

  // ==========================================================
  // ACTIVITY ROW
  // ==========================================================

  Widget _activityRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .10),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // INFO ROW
  // ==========================================================

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: color, size: 19),
        ),

        const SizedBox(width: 11),

        Text(label, style: TextStyle(color: secondaryText, fontSize: 12)),

        const Spacer(),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // EMPTY STATE
  // ==========================================================

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 25),
      child: Column(
        children: [
          Icon(icon, size: 45, color: secondaryText.withValues(alpha: .5)),

          const SizedBox(height: 10),

          Text(
            title,
            style: TextStyle(color: primaryText, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 4),

          Text(subtitle, style: TextStyle(color: secondaryText, fontSize: 12)),
        ],
      ),
    );
  }

  // ==========================================================
  // TASK DETAILS
  // ==========================================================

  void _showTaskDetails(String title, bool completed) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xff181B30) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sheetHandle(isDark),

              const SizedBox(height: 22),

              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: completed
                          ? _green.withValues(alpha: .12)
                          : _accent.withValues(alpha: .12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      completed
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked,
                      color: completed ? _green : _accent,
                    ),
                  ),

                  const SizedBox(width: 13),

                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Text(
                completed
                    ? 'This task has been completed.'
                    : 'This task is still pending.',
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xff20243D)
                      : const Color(0xffF7F8FC),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timelapse_rounded,
                      color: completed ? _green : _accent,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      completed ? 'Completed' : 'Pending',
                      style: TextStyle(
                        color: completed ? _green : _accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              if (!completed)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final int index = _tasks.indexWhere(
                        (task) => task['title'] == title,
                      );

                      if (index != -1) {
                        setState(() {
                          _tasks[index]['completed'] = true;
                        });
                      }

                      Navigator.pop(sheetContext);

                      _addActivity(
                        title: 'Task completed',
                        subtitle: title,
                        icon: Icons.check_circle_rounded,
                        color: _green,
                      );
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Mark as Completed'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================
  // ADD OPTIONS
  // ==========================================================

  void _showAddOptions() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xff181B30) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetHandle(isDark),

              const SizedBox(height: 20),

              Text(
                'Add to Workspace',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),

              const SizedBox(height: 18),

              _addOption(
                context: sheetContext,
                icon: Icons.add_task_rounded,
                color: _accent,
                title: 'Add Task',
                subtitle: 'Create a new workspace task',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showAddTaskDialog();
                },
              ),

              const SizedBox(height: 10),

              _addOption(
                context: sheetContext,
                icon: Icons.person_add_alt_1_rounded,
                color: _blue,
                title: 'Add Member',
                subtitle: 'Add someone to this workspace',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showAddMemberDialog();
                },
              ),

              const SizedBox(height: 10),

              _addOption(
                context: sheetContext,
                icon: Icons.upload_file_rounded,
                color: _green,
                title: 'Add Resource',
                subtitle: 'Add a learning resource',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showAddResourceDialog();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================================
  // ADD OPTION
  // ==========================================================

  Widget _addOption({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? const Color(0xff20243D) : const Color(0xffF7F7FA),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // ADD MEMBER DIALOG
  // ==========================================================

  void _showAddMemberDialog() {
    final controller = TextEditingController();

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xff181B30) : Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            'Add Member',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            decoration: InputDecoration(
              hintText: 'Enter member name',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              filled: true,
              fillColor: isDark
                  ? const Color(0xff20243D)
                  : const Color(0xffF7F8FC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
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
                final String name = controller.text.trim();

                if (name.isEmpty) return;

                setState(() {
                  _members.add(name);
                });

                _addActivity(
                  title: 'Member added',
                  subtitle: name,
                  icon: Icons.person_add_alt_1_rounded,
                  color: _blue,
                );

                Navigator.pop(dialogContext);

                _showMessage('$name added to workspace');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // ADD TASK DIALOG
  // ==========================================================

  void _showAddTaskDialog() {
    final controller = TextEditingController();

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xff181B30) : Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            'Add Task',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
            decoration: InputDecoration(
              hintText: 'Enter task title',
              prefixIcon: const Icon(Icons.task_alt_rounded),
              filled: true,
              fillColor: isDark
                  ? const Color(0xff20243D)
                  : const Color(0xffF7F8FC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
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
                final String title = controller.text.trim();

                if (title.isEmpty) return;

                setState(() {
                  _tasks.add({'title': title, 'completed': false});
                });

                _addActivity(
                  title: 'Task added',
                  subtitle: title,
                  icon: Icons.add_task_rounded,
                  color: _accent,
                );

                Navigator.pop(dialogContext);

                _showMessage('Task added successfully');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // ADD RESOURCE DIALOG
  // ==========================================================

  void _showAddResourceDialog() {
    final nameController = TextEditingController();

    final sizeController = TextEditingController();

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xff181B30) : Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            'Add Resource',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Resource name',
                  prefixIcon: const Icon(Icons.insert_drive_file_outlined),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xff20243D)
                      : const Color(0xffF7F8FC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: sizeController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: 'File size e.g. 2 MB',
                  prefixIcon: const Icon(Icons.storage_rounded),
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xff20243D)
                      : const Color(0xffF7F8FC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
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

                final String size = sizeController.text.trim();

                if (name.isEmpty) return;

                final String extension = name.contains('.')
                    ? name.split('.').last.toUpperCase()
                    : 'FILE';

                IconData icon = Icons.insert_drive_file_rounded;

                Color color = _accent;

                if (extension == 'PDF') {
                  icon = Icons.picture_as_pdf_rounded;
                  color = Colors.red;
                } else if (extension == 'DOCX' || extension == 'DOC') {
                  icon = Icons.description_rounded;
                  color = _blue;
                } else if (extension == 'YML' ||
                    extension == 'YAML' ||
                    extension == 'JSON') {
                  icon = Icons.code_rounded;
                  color = _green;
                }

                setState(() {
                  _resources.add({
                    'name': name,
                    'size': size.isEmpty ? 'Unknown size' : size,
                    'type': extension,
                    'icon': icon,
                    'color': color,
                  });
                });

                _addActivity(
                  title: 'Resource added',
                  subtitle: name,
                  icon: Icons.upload_file_rounded,
                  color: _green,
                );

                Navigator.pop(dialogContext);

                _showMessage('Resource added successfully');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  // ==========================================================
  // ACTIVITY
  // ==========================================================

  void _addActivity({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    setState(() {
      _activities.insert(0, {
        'title': title,
        'subtitle': subtitle,
        'icon': icon,
        'color': color,
      });
    });
  }

  // ==========================================================
  // SHEET HANDLE
  // ==========================================================

  Widget _sheetHandle(bool isDark) {
    return Center(
      child: Container(
        width: 45,
        height: 5,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  // ==========================================================
  // MESSAGE
  // ==========================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: _accent,
        ),
      );
  }

  // ==========================================================
  // DATE
  // ==========================================================

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
