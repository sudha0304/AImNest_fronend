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
  bool _isLoading = true;
  bool _isOpeningTasks = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTicket();
  }

  Future<void> _loadTicket({bool forceRefresh = true}) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ticket = await _ticketService.getTicketById(widget.ticketId);
      if (!mounted) return;

      setState(() {
        _ticket = ticket;
        _isLoading = false;
        if (ticket == null) {
          _errorMessage = 'Ticket not found. It may have been deleted.';
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _friendlyError(error);
      });
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '').trim();
    return message.isEmpty
        ? 'Unable to load ticket details. Please try again.'
        : message;
  }

  Future<void> _openTasks() async {
    final ticket = _ticket;
    if (ticket == null || _isOpeningTasks) return;

    setState(() => _isOpeningTasks = true);
    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TicketTasksScreen(ticketId: ticket.id),
        ),
      );
      if (!mounted) return;
      await _loadTicket();
    } finally {
      if (mounted) setState(() => _isOpeningTasks = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : () => _loadTicket(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading && _ticket == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _ticket == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.confirmation_number_outlined,
                size: 54,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 14),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => _loadTicket(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    final ticket = _ticket;
    if (ticket == null) {
      return const Center(child: Text('Ticket not found.'));
    }

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: _loadTicket,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
            children: [
              _buildTitleSection(context, ticket),
              const SizedBox(height: 18),
              _buildInfoRow(context, ticket),
              const SizedBox(height: 18),
              _buildProgressCard(context, ticket),
              const SizedBox(height: 18),
              _buildDescriptionCard(context, ticket),
              if (ticket.learningObjective.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                _buildObjectiveCard(context, ticket),
              ],
              const SizedBox(height: 18),
              _buildTasksPreview(context, ticket),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
        if (_isLoading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _buildBottomAction(context, ticket),
        ),
      ],
    );
  }

  Widget _buildTitleSection(BuildContext context, LearningTicket ticket) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.primary.withValues(alpha: 0.12)),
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
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  _categoryIcon(ticket.category),
                  color: colors.onPrimary,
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
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (ticket.subcategory.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        ticket.subcategory,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color?.withValues(
                            alpha: 0.65,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _statusChip(context, ticket),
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

  Widget _statusChip(BuildContext context, LearningTicket ticket) {
    final status = ticket.isCompleted
        ? 'Completed'
        : ticket.progressPercentage > 0 ||
              ticket.status.toLowerCase() == 'in_progress'
        ? 'In Progress'
        : ticket.status.replaceAll('_', ' ');

    final color = ticket.isCompleted
        ? Colors.green
        : ticket.progressPercentage > 0 ||
              ticket.status.toLowerCase() == 'in_progress'
        ? Colors.orange
        : Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, LearningTicket ticket) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            context,
            icon: Icons.flag_outlined,
            title: 'Priority',
            value: ticket.priority.isEmpty ? 'Medium' : ticket.priority,
            color: colors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildInfoCard(
            context,
            icon: Icons.calendar_today_outlined,
            title: 'Due Date',
            value: _formatDate(ticket.dueDate),
            color: colors.primary,
          ),
        ),
      ],
    );
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return 'Not set';
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    final local = parsed.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/${local.year}';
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
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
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

  Widget _buildProgressCard(BuildContext context, LearningTicket ticket) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = ticket.progressPercentage.clamp(0, 100);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outline.withValues(alpha: 0.12)),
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
                  color: colors.primary,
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
              value: progress / 100,
              minHeight: 8,
              backgroundColor: colors.outline.withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                ticket.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.track_changes_rounded,
                size: 16,
                color: ticket.isCompleted ? Colors.green : colors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ticket.isCompleted
                      ? 'Ticket completed'
                      : 'Update progress from the learning screen',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.textTheme.bodySmall?.color?.withValues(
                      alpha: 0.7,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context, LearningTicket ticket) {
    return _buildContentCard(
      context,
      title: 'Description',
      icon: Icons.description_outlined,
      child: Text(
        ticket.description.trim().isEmpty
            ? 'No description provided.'
            : ticket.description,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          height: 1.55,
          color: Theme.of(
            context,
          ).textTheme.bodyMedium?.color?.withValues(alpha: 0.78),
        ),
      ),
    );
  }

  Widget _buildObjectiveCard(BuildContext context, LearningTicket ticket) {
    return _buildContentCard(
      context,
      title: 'Learning Objective',
      icon: Icons.track_changes_outlined,
      child: Text(
        ticket.learningObjective,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          height: 1.55,
          color: Theme.of(
            context,
          ).textTheme.bodyMedium?.color?.withValues(alpha: 0.78),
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
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 21, color: colors.primary),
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

  Widget _buildTasksPreview(BuildContext context, LearningTicket ticket) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.task_alt_rounded, size: 21, color: colors.primary),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Learning Activity',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${ticket.progressPercentage}%',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (ticket.tasks.isEmpty)
            Text(
              'Individual checklist items are not available for this ticket yet. '
              'You can update the ticket progress in the next screen.',
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.45,
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.7,
                ),
              ),
            )
          else ...[
            ...ticket.tasks
                .take(3)
                .map(
                  (task) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Icon(
                          task.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 19,
                          color: task.isCompleted
                              ? Colors.green
                              : colors.outline,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (ticket.tasks.length > 3)
              Text(
                '+ ${ticket.tasks.length - 3} more activities',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context, LearningTicket ticket) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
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
          onPressed: _isOpeningTasks || _isLoading ? null : _openTasks,
          icon: _isOpeningTasks
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded,
                ),
          label: Text(
            _isOpeningTasks
                ? 'Opening...'
                : isCompleted
                ? 'Review Progress'
                : ticket.progressPercentage > 0
                ? 'Continue Learning'
                : 'Start Learning',
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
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
