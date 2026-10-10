import 'package:flutter/material.dart';

import '../../services/api/api_client.dart';
import '../../services/auth/token_storage.dart';

import 'widgets/dashboard_app_bar.dart';
import 'widgets/welcome_section.dart';
import 'widgets/search_bar.dart';
import 'widgets/ai_card.dart';
import 'widgets/continue_learning.dart';

class DashboardScreen extends StatefulWidget {
  // ============================================================
  // OPEN AI CALLBACK
  // ============================================================

  final VoidCallback onOpenAI;

  // ============================================================
  // USER NAME
  // ============================================================

  final String userName;

  const DashboardScreen({
    super.key,
    required this.onOpenAI,
    required this.userName,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  // ============================================================
  // API
  // ============================================================

  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  // ============================================================
  // DASHBOARD STATE
  // ============================================================

  bool _isLoadingDashboard = true;
  String? _dashboardError;

  List<Map<String, dynamic>> _recentActivities = [];

  String? _apiUserName;

  // ============================================================
  // ANIMATIONS
  // ============================================================

  late final AnimationController _fadeController;
  late final AnimationController _slideController;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();

    _loadDashboard();
  }

  // ============================================================
  // LOAD DASHBOARD API
  // ============================================================

  Future<void> _loadDashboard() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDashboard = true;
      _dashboardError = null;
    });

    try {
      final accessToken = await _tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.trim().isEmpty) {
        throw Exception('Access token not found. Please log in again.');
      }

      final response = await _apiClient.getDashboard(accessToken: accessToken);

      final statusCode = response['statusCode'];

      if (statusCode is! int || statusCode < 200 || statusCode >= 300) {
        final responseData = response['data'];

        final message = responseData is Map
            ? responseData['detail'] ??
                  responseData['message'] ??
                  'Unable to load dashboard.'
            : 'Unable to load dashboard.';

        throw Exception(message.toString());
      }

      final dynamic rawData = response['data'];

      if (rawData is! Map) {
        throw Exception('Invalid dashboard response.');
      }

      final dashboard = Map<String, dynamic>.from(rawData);

      // ----------------------------------------------------------
      // USER DETAILS
      // ----------------------------------------------------------

      final dynamic rawUser = dashboard['user'];

      String? userName;

      if (rawUser is Map) {
        final user = Map<String, dynamic>.from(rawUser);
        final dynamic name = user['name'];

        if (name is String && name.trim().isNotEmpty) {
          userName = name.trim();
        }
      }

      // ----------------------------------------------------------
      // RECENT ACTIVITIES
      // ----------------------------------------------------------

      final List<Map<String, dynamic>> activities = [];

      final dynamic rawActivities = dashboard['recentActivity'];

      if (rawActivities is List) {
        for (final item in rawActivities) {
          if (item is Map) {
            activities.add(Map<String, dynamic>.from(item));
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _apiUserName = userName;
        _recentActivities = activities;
        _isLoadingDashboard = false;
        _dashboardError = null;
      });

      debugPrint('DASHBOARD LOADED SUCCESSFULLY');
      debugPrint('DASHBOARD STATUS: $statusCode');
      debugPrint('DASHBOARD USER: $_apiUserName');
      debugPrint('RECENT ACTIVITIES: ${_recentActivities.length}');
      debugPrint('DASHBOARD PROGRESS: ${dashboard['progress']}');
      debugPrint('DASHBOARD WORKSPACES: ${dashboard['workspaces']}');
      debugPrint('DASHBOARD GOALS: ${dashboard['todayGoals']}');
    } catch (e) {
      debugPrint('DASHBOARD LOAD ERROR: $e');

      if (!mounted) return;

      setState(() {
        _isLoadingDashboard = false;
        _dashboardError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ============================================================
  // FORMAT ACTIVITY TIME
  // ============================================================

  String _formatActivityTime(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return '';
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) {
      return '';
    }

    final localDate = date.toLocal();
    final difference = DateTime.now().difference(localDate);

    if (difference.isNegative) {
      return 'Just now';
    }

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }

    if (difference.inDays == 1) {
      return 'Yesterday';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    }

    return '${localDate.day}/${localDate.month}/${localDate.year}';
  }

  // ============================================================
  // ACTIVITY ICON
  // ============================================================

  IconData _getActivityIcon(Map<String, dynamic> activity) {
    final iconName = (activity['icon'] ?? activity['action'] ?? '')
        .toString()
        .toLowerCase();

    if (iconName.contains('complete') || iconName.contains('check')) {
      return Icons.check_circle_outline_rounded;
    }

    if (iconName.contains('workspace')) {
      return Icons.work_outline_rounded;
    }

    if (iconName.contains('goal')) {
      return Icons.flag_outlined;
    }

    if (iconName.contains('task')) {
      return Icons.task_alt_rounded;
    }

    if (iconName.contains('ai') ||
        iconName.contains('assistant') ||
        iconName.contains('conversation')) {
      return Icons.auto_awesome_rounded;
    }

    if (iconName.contains('member') || iconName.contains('user')) {
      return Icons.person_outline_rounded;
    }

    if (iconName.contains('resource') || iconName.contains('file')) {
      return Icons.description_outlined;
    }

    return Icons.history_rounded;
  }

  // ============================================================
  // ACTIVITY COLOR
  // ============================================================

  Color _getActivityColor(BuildContext context, Map<String, dynamic> activity) {
    final dynamic rawColor = activity['color'];

    if (rawColor is String) {
      var hex = rawColor.trim().replaceFirst('#', '');

      if (hex.startsWith('0x')) {
        hex = hex.substring(2);
      }

      if (hex.length == 6) {
        hex = 'FF$hex';
      }

      if (hex.length == 8) {
        final parsed = int.tryParse(hex, radix: 16);

        if (parsed != null) {
          return Color(parsed);
        }
      }
    }

    final icon = _getActivityIcon(activity);

    if (icon == Icons.check_circle_outline_rounded) {
      return Colors.green;
    }

    if (icon == Icons.auto_awesome_rounded) {
      return Colors.purple;
    }

    if (icon == Icons.flag_outlined) {
      return Colors.orange;
    }

    return Theme.of(context).colorScheme.primary;
  }

  // ============================================================
  // RECENT ACTIVITY SECTION
  // ============================================================

  Widget _buildRecentActivity(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // ----------------------------------------------------------
    // LOADING
    // ----------------------------------------------------------

    if (_isLoadingDashboard) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // ----------------------------------------------------------
    // ERROR
    // ----------------------------------------------------------

    if (_dashboardError != null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_off_outlined, color: colorScheme.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Unable to load dashboard data.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _dashboardError!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _loadDashboard,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      );
    }

    // ----------------------------------------------------------
    // EMPTY ACTIVITY
    // ----------------------------------------------------------

    if (_recentActivities.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.18),
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.history_rounded,
                size: 32,
                color: colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              const SizedBox(height: 10),
              Text(
                'No recent activity yet',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Your workspace activity will appear here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ----------------------------------------------------------
    // ACTIVITY LIST
    // ----------------------------------------------------------

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          children: List.generate(_recentActivities.length, (index) {
            final activity = _recentActivities[index];

            final title =
                (activity['title'] ?? activity['action'] ?? 'Activity')
                    .toString();

            final subtitle =
                (activity['subtitle'] ?? activity['description'] ?? '')
                    .toString();

            final time = _formatActivityTime(
              activity['createdAt'] ?? activity['created_at'],
            );

            final icon = _getActivityIcon(activity);
            final iconColor = _getActivityColor(context, activity);

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == _recentActivities.length - 1 ? 0 : 18,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                        if (time.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            time,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final String displayName =
        (_apiUserName != null && _apiUserName!.trim().isNotEmpty)
        ? _apiUserName!
        : widget.userName;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: RefreshIndicator(
              onRefresh: _loadDashboard,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // =================================================
                  // DASHBOARD APP BAR
                  // =================================================
                  const SliverToBoxAdapter(child: DashboardAppBar()),

                  const SliverToBoxAdapter(child: SizedBox(height: 18)),

                  // =================================================
                  // WELCOME
                  // =================================================
                  SliverToBoxAdapter(
                    child: WelcomeSection(userName: displayName),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 20)),

                  // =================================================
                  // SEARCH
                  // =================================================
                  const SliverToBoxAdapter(child: SearchSection()),

                  const SliverToBoxAdapter(child: SizedBox(height: 22)),

                  // =================================================
                  // AI ASSISTANT
                  // =================================================
                  SliverToBoxAdapter(
                    child: GestureDetector(
                      onTap: widget.onOpenAI,
                      child: const AIAssistantCard(),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 30)),

                  // =================================================
                  // CONTINUE LEARNING TITLE
                  // =================================================
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Continue Learning',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 14)),

                  // =================================================
                  // CONTINUE LEARNING
                  // Existing UI preserved because the backend
                  // currently returns an empty courses list.
                  // =================================================
                  const SliverToBoxAdapter(child: ContinueLearning()),

                  const SliverToBoxAdapter(child: SizedBox(height: 26)),

                  // =================================================
                  // RECENT ACTIVITY TITLE
                  // =================================================
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        'Recent Activity',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 14)),

                  // =================================================
                  // LIVE RECENT ACTIVITY FROM BACKEND
                  // =================================================
                  SliverToBoxAdapter(child: _buildRecentActivity(context)),

                  // =================================================
                  // BOTTOM SPACE
                  // =================================================
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
