import 'package:flutter/material.dart';

import '../../models/ticket_model.dart';
import '../../services/ticket_service.dart';
import 'ticket_details_screen.dart';

class CategoryTicketsScreen extends StatefulWidget {
  final String category;

  const CategoryTicketsScreen({super.key, required this.category});

  @override
  State<CategoryTicketsScreen> createState() => _CategoryTicketsScreenState();
}

class _CategoryTicketsScreenState extends State<CategoryTicketsScreen> {
  final TicketService _ticketService = TicketService.instance;

  List<LearningTicket> _tickets = [];
  String _selectedFilter = 'All';
  bool _isLoading = true;
  String? _loadError;

  static const List<String> _filters = [
    'All',
    'Not Started',
    'In Progress',
    'Completed',
  ];

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets({bool forceRefresh = true}) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final tickets = await _ticketService.getTicketsByCategory(
        widget.category,
      );
      if (!mounted) return;

      setState(() {
        _tickets = tickets;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = _friendlyError(error);
        _isLoading = false;
      });
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '').trim();
    return message.isEmpty
        ? 'Unable to load tickets. Please try again.'
        : message;
  }

  List<LearningTicket> get _filteredTickets {
    switch (_selectedFilter) {
      case 'Not Started':
        return _tickets
            .where(
              (ticket) => !ticket.isCompleted && ticket.progressPercentage == 0,
            )
            .toList();
      case 'In Progress':
        return _tickets
            .where(
              (ticket) =>
                  !ticket.isCompleted &&
                  ticket.progressPercentage > 0 &&
                  ticket.progressPercentage < 100,
            )
            .toList();
      case 'Completed':
        return _tickets.where((ticket) => ticket.isCompleted).toList();
      case 'All':
      default:
        return _tickets;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text(
          widget.category,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh tickets',
            onPressed: _isLoading ? null : () => _loadTickets(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTickets,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (_isLoading && _tickets.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_loadError != null && _tickets.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildErrorState(context, theme, colorScheme),
              )
            else ...[
              SliverToBoxAdapter(
                child: _buildHeader(context, theme, colorScheme),
              ),
              SliverToBoxAdapter(
                child: _buildFilterBar(context, theme, colorScheme),
              ),
              if (_loadError != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      'Refresh failed: $_loadError',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ),
                ),
              if (_filteredTickets.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context, theme, colorScheme),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final ticket = _filteredTickets[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTicketCard(
                          context,
                          theme,
                          colorScheme,
                          ticket,
                        ),
                      );
                    }, childCount: _filteredTickets.length),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 52, color: colorScheme.error),
            const SizedBox(height: 14),
            Text(
              'Could not load tickets',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _loadError ?? 'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => _loadTickets(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final total = _tickets.length;
    final completed = _tickets.where((ticket) => ticket.isCompleted).length;
    final inProgress = _tickets
        .where(
          (ticket) =>
              !ticket.isCompleted &&
              ticket.progressPercentage > 0 &&
              ticket.progressPercentage < 100,
        )
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _categoryIcon(widget.category),
                    color: colorScheme.onPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${widget.category} Learning',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Learn ${widget.category} through structured tickets and practical learning.',
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.4,
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.65,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _buildStat(context, '$total', 'Tickets'),
                _buildStat(context, '$inProgress', 'In Progress'),
                _buildStat(context, '$completed', 'Completed'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final selected = _selectedFilter == filter;
          return ChoiceChip(
            label: Text(filter),
            selected: selected,
            onSelected: (_) => setState(() => _selectedFilter = filter),
            selectedColor: colorScheme.primary,
            backgroundColor: theme.cardColor,
            side: BorderSide(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outline.withValues(alpha: 0.12),
            ),
            labelStyle: TextStyle(
              color: selected
                  ? colorScheme.onPrimary
                  : theme.textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          );
        },
      ),
    );
  }

  Widget _buildTicketCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    LearningTicket ticket,
  ) {
    final progress = ticket.progressPercentage.clamp(0, 100);

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TicketDetailsScreen(ticketId: ticket.id),
            ),
          );
          if (!mounted) return;
          await _loadTickets();
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildPriorityChip(ticket.priority, colorScheme),
                  const Spacer(),
                  _buildStatusChip(ticket, colorScheme),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                ticket.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (ticket.subcategory.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  ticket.subcategory,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                ticket.description.trim().isEmpty
                    ? 'No description provided.'
                    : ticket.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.4,
                  color: theme.textTheme.bodySmall?.color?.withValues(
                    alpha: 0.65,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Progress',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$progress%',
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress / 100,
                  minHeight: 6,
                  backgroundColor: colorScheme.outline.withValues(alpha: 0.10),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.task_alt_rounded,
                    size: 16,
                    color: theme.textTheme.bodySmall?.color?.withValues(
                      alpha: 0.55,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    ticket.totalTasks > 0
                        ? '${ticket.completedTasks}/${ticket.totalTasks} tasks'
                        : 'Progress-based tracking',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withValues(
                        alpha: 0.6,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: theme.textTheme.bodySmall?.color?.withValues(
                      alpha: 0.45,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip(String priority, ColorScheme colorScheme) {
    final normalized = priority.toLowerCase();
    final IconData icon = normalized == 'high'
        ? Icons.keyboard_double_arrow_up_rounded
        : normalized == 'low'
        ? Icons.keyboard_double_arrow_down_rounded
        : Icons.drag_handle_rounded;
    final label = priority.isEmpty
        ? 'Medium'
        : '${priority[0].toUpperCase()}${priority.substring(1).toLowerCase()}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colorScheme.primary),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(LearningTicket ticket, ColorScheme colorScheme) {
    final bool completed = ticket.isCompleted;
    final bool inProgress = !completed && ticket.progressPercentage > 0;
    final String text = completed
        ? 'Completed'
        : inProgress
        ? 'In Progress'
        : 'Not Started';
    final Color color = completed ? Colors.green : colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.confirmation_number_outlined,
              size: 60,
              color: colorScheme.primary.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              'No tickets found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _selectedFilter == 'All'
                  ? 'There are no tickets for ${widget.category} yet.'
                  : 'There are no tickets in this filter.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
              ),
            ),
          ],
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
