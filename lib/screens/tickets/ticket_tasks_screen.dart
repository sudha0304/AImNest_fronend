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
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  double _selectedProgress = 0;

  @override
  void initState() {
    super.initState();
    _loadTicket();
  }

  Future<void> _loadTicket() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ticket = await _ticketService.getTicketById(widget.ticketId);

      if (!mounted) return;

      if (ticket == null) {
        setState(() {
          _ticket = null;
          _isLoading = false;
          _errorMessage = 'Ticket not found.';
        });
        return;
      }

      setState(() {
        _ticket = ticket;
        _selectedProgress = ticket.progressPercentage.toDouble();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _friendlyError(error);
      });
    }
  }

  Future<void> _saveProgress(int progress) async {
    if (_isSaving || _ticket == null) return;

    final previousTicket = _ticket!;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final updatedTicket = await _ticketService.updateTicketProgress(
        ticketId: widget.ticketId,
        progress: progress,
      );

      if (!mounted) return;

      setState(() {
        _ticket = updatedTicket;
        _selectedProgress = updatedTicket.progressPercentage.toDouble();
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updatedTicket.isCompleted
                ? 'Ticket completed successfully!'
                : 'Progress saved: '
                      '${updatedTicket.progressPercentage}%',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _ticket = previousTicket;
        _selectedProgress = previousTicket.progressPercentage.toDouble();
        _isSaving = false;
        _errorMessage = _friendlyError(error);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save progress: ${_friendlyError(error)}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _friendlyError(Object error) {
    return error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Learning Progress',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading || _isSaving ? null : _loadTicket,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _ticket == null
            ? _buildErrorState(theme, colors)
            : _buildContent(context, theme, colors, _ticket!),
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, ColorScheme colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.confirmation_number_outlined,
              size: 54,
              color: colors.primary,
            ),
            const SizedBox(height: 14),
            Text(
              _errorMessage ?? 'Unable to load this ticket.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _loadTicket,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    LearningTicket ticket,
  ) {
    final progress = ticket.progressPercentage;
    final bool isCompleted = ticket.isCompleted;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _buildTicketHeader(theme, colors, ticket),
              const SizedBox(height: 18),
              _buildProgressCard(theme, colors, ticket),
              const SizedBox(height: 22),
              Text(
                'Update progress',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose your current completion percentage. '
                'Your change will be saved to your account.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withValues(
                    alpha: 0.68,
                  ),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              _buildProgressEditor(theme, colors, progress),
              const SizedBox(height: 20),
              _buildStatusInfo(theme, colors, isCompleted),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                _buildInlineError(colors),
              ],
            ],
          ),
        ),
        _buildBottomAction(context, theme, colors, ticket),
      ],
    );
  }

  Widget _buildTicketHeader(
    ThemeData theme,
    ColorScheme colors,
    LearningTicket ticket,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.primary.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.confirmation_number_outlined,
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
                const SizedBox(height: 5),
                Text(
                  ticket.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (ticket.difficulty.trim().isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    'Difficulty: ${ticket.difficulty}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    ThemeData theme,
    ColorScheme colors,
    LearningTicket ticket,
  ) {
    final progress = ticket.progressPercentage;
    final bool isCompleted = ticket.isCompleted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outline.withValues(alpha: 0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Current progress',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '$progress%',
                style: TextStyle(
                  color: isCompleted ? Colors.green : colors.primary,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: ticket.progress,
              minHeight: 9,
              backgroundColor: colors.outline.withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation<Color>(
                isCompleted ? Colors.green : colors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.schedule_rounded,
                size: 18,
                color: isCompleted ? Colors.green : colors.primary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isCompleted ? 'Completed' : _statusLabel(ticket.status),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressEditor(
    ThemeData theme,
    ColorScheme colors,
    int savedProgress,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outline.withValues(alpha: 0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Selected progress',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${_selectedProgress.round()}%',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Slider(
            value: _selectedProgress.clamp(0.0, 100.0).toDouble(),
            min: 0,
            max: 100,
            divisions: 10,
            label: '${_selectedProgress.round()}%',
            onChanged: _isSaving
                ? null
                : (value) {
                    setState(() {
                      _selectedProgress = value;
                    });
                  },
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [0, 25, 50, 75, 100].map((value) {
              final selected = _selectedProgress.round() == value;

              return ChoiceChip(
                label: Text('$value%'),
                selected: selected,
                onSelected: _isSaving
                    ? null
                    : (_) {
                        setState(() {
                          _selectedProgress = value.toDouble();
                        });
                      },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'Saved progress: $savedProgress%',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusInfo(
    ThemeData theme,
    ColorScheme colors,
    bool isCompleted,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: (isCompleted ? Colors.green : colors.primary).withValues(
          alpha: 0.08,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isCompleted ? Icons.verified_rounded : Icons.info_outline_rounded,
            color: isCompleted ? Colors.green : colors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isCompleted
                  ? 'This ticket is complete. You can adjust '
                        'the progress if needed.'
                  : 'Saving 100% will mark this ticket as completed. '
                        'Saving a value above 0% marks it in progress.',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineError(ColorScheme colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(_errorMessage!, style: TextStyle(color: colors.error)),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    LearningTicket ticket,
  ) {
    final changed = _selectedProgress.round() != ticket.progressPercentage;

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
          onPressed: _isSaving || !changed
              ? null
              : () => _saveProgress(_selectedProgress.round()),
          icon: _isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_rounded),
          label: Text(_isSaving ? 'Saving...' : 'Save Progress'),
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            disabledBackgroundColor: colors.primary.withValues(alpha: 0.35),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status.toLowerCase().replaceAll('-', '_').trim()) {
      case 'in_progress':
      case 'in progress':
        return 'In progress';
      case 'completed':
        return 'Completed';
      case 'open':
      case 'not_started':
      case 'not started':
        return 'Not started';
      default:
        if (status.trim().isEmpty) return 'Not started';

        return status
            .replaceAll('_', ' ')
            .split(' ')
            .map(
              (word) => word.isEmpty
                  ? word
                  : '${word[0].toUpperCase()}'
                        '${word.substring(1)}',
            )
            .join(' ');
    }
  }
}
