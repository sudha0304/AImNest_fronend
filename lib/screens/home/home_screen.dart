import 'package:flutter/material.dart';

import '../dashboard/dashboard_screen.dart';
import '../Goals/goals_screen.dart';
import '../ai/ai_screen.dart';
import '../workspace/workspace_screen.dart';
import '../profile/profile_screen.dart';

import 'widgets/aimnest_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // ============================================================
  // PAGES
  // ============================================================

  late final List<Widget> _pages;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _pages = [
      DashboardScreen(
        onOpenAI: () {
          _changeTab(2);
        },
      ),

      const LearningScreen(),

      const AIScreen(),

      const WorkspaceScreen(),

      const ProfileScreen(),
    ];
  }

  // ============================================================
  // CHANGE TAB
  // ============================================================

  void _changeTab(int index) {
    if (!mounted) return;

    setState(() {
      _currentIndex = index;
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ==========================================================
      // BACKGROUND
      // ==========================================================
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // ==========================================================
      // BODY
      // ==========================================================
      body: IndexedStack(index: _currentIndex, children: _pages),

      // ==========================================================
      // CUSTOM AIMNEST WAVE NAVIGATION
      // ==========================================================
      bottomNavigationBar: AImNestBottomNav(
        currentIndex: _currentIndex,
        onTap: _changeTab,
      ),
    );
  }
}
