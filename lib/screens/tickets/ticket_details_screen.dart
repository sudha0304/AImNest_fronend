import 'package:flutter/material.dart';

import '../../models/ticket_model.dart';
import '../../services/ticket_service.dart';
import 'ticket_tasks_screen.dart';

class TicketDetailsScreen extends StatefulWidget {
  final String ticketId;

  const TicketDetailsScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailsScreen> createState() => _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends State<TicketDetailsScreen> {
  final TicketService _ticketService = TicketService.instance;

  LearningTicket? _ticket;

  @override
  void initState() {
    super.initState();
    _loadTicket();
  }

  void _loadTicket() {
    _ticket = _ticketService.getTicketById(widget.ticketId);
  }

  Future<void> _openTasks() async {
    if (_ticket == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketTasksScreen(ticketId: _ticket!.id),
      ),
    );

    setState(() {
      _loadTicket();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ticket')),
        body: const Center(child: Text('Ticket not found')),
      );
    }

    final ticket = _ticket!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Ticket Details',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _loadTicket();
                  });

                  await Future.delayed(const Duration(milliseconds: 300));
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitleSection(context, theme, colorScheme, ticket),

                      const SizedBox(height: 18),

                      _buildInfoRow(context, theme, colorScheme, ticket),

                      const SizedBox(height: 18),

                      _buildProgressCard(context, theme, colorScheme, ticket),

                      const SizedBox(height: 18),

                      _buildDescriptionCard(
                        context,
                        theme,
                        colorScheme,
                        ticket,
                      ),

                      const SizedBox(height: 14),

                      _buildObjectiveCard(context, theme, colorScheme, ticket),

                      const SizedBox(height: 18),

                      _buildTasksPreview(context, theme, colorScheme, ticket),
                    ],
                  ),
                ),
              ),
            ),

            _buildBottomAction(context, theme, colorScheme, ticket),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  _categoryIcon(ticket.category),
                  color: colorScheme.onPrimary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.category,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.subcategory,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            ticket.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Learning Ticket',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            context,
            icon: Icons.flag_outlined,
            title: 'Priority',
            value: ticket.priority,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildInfoCard(
            context,
            icon: Icons.calendar_today_outlined,
            title: 'Due Date',
            value: ticket.dueDate ?? 'Not set',
            color: colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 9),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    final progress = ticket.progressPercentage;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Learning Progress',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '$progress%',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: ticket.progress,
              minHeight: 8,
              backgroundColor: colorScheme.outline.withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Icon(
                Icons.check_circle_outline_rounded,
                size: 16,
                color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.55),
              ),
              const SizedBox(width: 5),
              Text(
                '${ticket.completedTasks} of ${ticket.totalTasks} tasks completed',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    return _buildContentCard(
      context,
      title: 'Description',
      icon: Icons.description_outlined,
      child: Text(
        ticket.description,
        style: theme.textTheme.bodyMedium?.copyWith(
          height: 1.55,
          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.72),
        ),
      ),
    );
  }

  Widget _buildObjectiveCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    return _buildContentCard(
      context,
      title: 'Learning Objective',
      icon: Icons.track_changes_outlined,
      child: Text(
        ticket.learningObjective,
        style: theme.textTheme.bodyMedium?.copyWith(
          height: 1.55,
          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.72),
        ),
      ),
    );
  }

  Widget _buildContentCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 21, color: colorScheme.primary),
              const SizedBox(width: 9),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }

  Widget _buildTasksPreview(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.task_alt_rounded,
                size: 21,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 9),
              Text(
                'Tasks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '${ticket.completedTasks}/${ticket.totalTasks}',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          ...ticket.tasks.take(3).map((task) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    task.isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    size: 19,
                    color: task.isCompleted
                        ? Colors.green
                        : colorScheme.outline,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? theme.textTheme.bodyMedium?.color?.withValues(
                                alpha: 0.5,
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          if (ticket.tasks.length > 3)
            Text(
              '+ ${ticket.tasks.length - 3} more tasks',
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    final isCompleted = ticket.isCompleted;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: _openTasks,
          icon: Icon(
            isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded,
          ),
          label: Text(
            isCompleted
                ? 'Review Tasks'
                : ticket.progressPercentage > 0
                ? 'Continue Learning'
                : 'Start Learning',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'linux':
        return Icons.terminal_rounded;

      case 'devops':
        return Icons.settings_suggest_rounded;

      case 'cloud':
        return Icons.cloud_outlined;

      case 'development':
        return Icons.code_rounded;

      default:
        return Icons.confirmation_number_outlined;
    }
  }
}
