import 'package:flutter/material.dart';

import 'widgets/dashboard_app_bar.dart';
import 'widgets/welcome_section.dart';
import 'widgets/search_bar.dart';
import 'widgets/ai_card.dart';
import 'widgets/continue_learning.dart';
import 'widgets/recent_activity.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _slideController;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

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
      begin: const Offset(0, .15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),

      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                //-------------------------------------------------
                // Dashboard App Bar
                //-------------------------------------------------
                const SliverToBoxAdapter(child: DashboardAppBar()),

                const SliverToBoxAdapter(child: SizedBox(height: 18)),

                //-------------------------------------------------
                // Welcome
                //-------------------------------------------------
                const SliverToBoxAdapter(child: WelcomeSection()),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                //-------------------------------------------------
                // Search
                //-------------------------------------------------
                const SliverToBoxAdapter(child: SearchSection()),

                const SliverToBoxAdapter(child: SizedBox(height: 22)),

                //-------------------------------------------------
                // AI Assistant
                //-------------------------------------------------
                const SliverToBoxAdapter(child: AIAssistantCard()),

                const SliverToBoxAdapter(child: SizedBox(height: 30)),

                //-------------------------------------------------
                // Continue Learning
                //-------------------------------------------------
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      "Continue Learning",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                const SliverToBoxAdapter(child: ContinueLearning()),

                const SliverToBoxAdapter(child: SizedBox(height: 26)),

                //-------------------------------------------------
                // Recent Activity
                //-------------------------------------------------
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      "Recent Activity",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 14)),

                const SliverToBoxAdapter(child: RecentActivity()),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
