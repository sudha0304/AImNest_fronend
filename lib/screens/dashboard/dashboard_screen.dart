import 'package:flutter/material.dart';

import 'widgets/dashboard_app_bar.dart';
import 'widgets/welcome_section.dart';
import 'widgets/search_bar.dart';
import 'widgets/ai_card.dart';
import 'widgets/continue_learning.dart';
import 'widgets/recent_activity.dart';

class DashboardScreen extends StatefulWidget {
  // ============================================================
  // OPEN AI CALLBACK
  // ============================================================

  final VoidCallback onOpenAI;

  const DashboardScreen({super.key, required this.onOpenAI});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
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

    // =========================================================
    // FADE ANIMATION
    // =========================================================

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // =========================================================
    // SLIDE ANIMATION
    // =========================================================

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // =========================================================
    // FADE
    // =========================================================

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    // =========================================================
    // SLIDE
    // =========================================================

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    // =========================================================
    // START ANIMATIONS
    // =========================================================

    _fadeController.forward();
    _slideController.forward();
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

    return Scaffold(
      // =======================================================
      // BACKGROUND
      // =======================================================
      backgroundColor: theme.scaffoldBackgroundColor,

      // =======================================================
      // BODY
      // =======================================================
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,

          child: SlideTransition(
            position: _slideAnimation,

            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),

              slivers: [
                // =================================================
                // DASHBOARD APP BAR
                // =================================================
                const SliverToBoxAdapter(child: DashboardAppBar()),

                const SliverToBoxAdapter(child: SizedBox(height: 18)),

                // =================================================
                // WELCOME
                // =================================================
                const SliverToBoxAdapter(child: WelcomeSection()),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // =================================================
                // SEARCH
                // =================================================
                const SliverToBoxAdapter(child: SearchSection()),

                const SliverToBoxAdapter(child: SizedBox(height: 22)),

                // =================================================
                // AI ASSISTANT
                // =================================================
                //
                // The callback is passed to the AI card.
                //
                // When the Ask AImNest AI action calls
                // this callback:
                //
                // Dashboard
                //      ↓
                // HomeScreen._changeTab(2)
                //      ↓
                // AI Screen
                //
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
                // RECENT ACTIVITY
                // =================================================
                const SliverToBoxAdapter(child: RecentActivity()),

                // =================================================
                // BOTTOM SPACE
                // =================================================
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
