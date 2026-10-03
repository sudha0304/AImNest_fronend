import 'package:flutter/material.dart';

import '../../models/ticket_model.dart';
import '../../services/ticket_service.dart';

class TicketTasksScreen extends StatefulWidget {
  final String ticketId;

  const TicketTasksScreen({super.key, required this.ticketId});

  @override
  State<TicketTasksScreen> createState() => _TicketTasksScreenState();
}

class _TicketTasksScreenState extends State<TicketTasksScreen> {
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

  void _toggleTask(String taskId) {
    _ticketService.toggleTask(widget.ticketId, taskId);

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
        appBar: AppBar(title: const Text('Tasks')),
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
          'Learning Tasks',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTicketHeader(context, theme, colorScheme, ticket),

                    const SizedBox(height: 18),

                    _buildProgressCard(context, theme, colorScheme, ticket),

                    const SizedBox(height: 22),

                    Text(
                      'Tasks',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Complete each task to finish this ticket.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    ...ticket.tasks.asMap().entries.map((entry) {
                      final index = entry.key;
                      final task = entry.value;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTaskCard(
                          context,
                          theme,
                          colorScheme,
                          task,
                          index,
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            _buildBottomStatus(context, theme, colorScheme, ticket),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketHeader(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.confirmation_number_outlined,
              color: colorScheme.onPrimary,
              size: 25,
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
                  ticket.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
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
        children: [
          Row(
            children: [
              Text(
                'Progress',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '$progress%',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontSize: 22,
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
              minHeight: 9,
              backgroundColor: colorScheme.outline.withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
          ),

          const SizedBox(height: 11),

          Row(
            children: [
              Icon(
                ticket.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.task_alt_rounded,
                size: 17,
                color: ticket.isCompleted ? Colors.green : colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                '${ticket.completedTasks}/${ticket.totalTasks} tasks completed',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    TicketTask task,
    int index,
  ) {
    final completed = task.isCompleted;

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          _toggleTask(task.id);
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: completed
                  ? Colors.green.withValues(alpha: 0.25)
                  : colorScheme.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  _toggleTask(task.id);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 28,
                  width: 28,
                  decoration: BoxDecoration(
                    color: completed ? Colors.green : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: completed
                          ? Colors.green
                          : colorScheme.outline.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                  ),
                  child: completed
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 18,
                        )
                      : null,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Task ${index + 1}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      task.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : null,
                        color: completed
                            ? theme.textTheme.titleSmall?.color?.withValues(
                                alpha: 0.5,
                              )
                            : null,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      task.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.4,
                        color: theme.textTheme.bodySmall?.color?.withValues(
                          alpha: completed ? 0.4 : 0.65,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomStatus(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    if (ticket.isCompleted) {
      return Container(
        width: double.infinity,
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
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified_rounded, color: Colors.green),
              SizedBox(width: 8),
              Text(
                'Ticket Completed 🎉',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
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
        height: 52,
        child: ElevatedButton.icon(
          onPressed: () {
            if (ticket.progressPercentage == 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Start by completing your first task.'),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${ticket.progressPercentage}% completed. Keep going!',
                  ),
                ),
              );
            }
          },
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(
            ticket.progressPercentage == 0
                ? 'Start Learning'
                : 'Continue Learning',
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
}
