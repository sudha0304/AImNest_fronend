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
  // LOGGED-IN USER DATA
  // ============================================================

  String _userName = 'User';
  String _userEmail = '';

  // ============================================================
  // PAGES
  // ============================================================

  late List<Widget> _pages;

  bool _pagesInitialized = false;

  // ============================================================
  // GET USER DATA FROM ROUTE ARGUMENTS
  // ============================================================

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_pagesInitialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map<String, dynamic>) {
      // ----------------------------------------------------------
      // USER NAME
      // ----------------------------------------------------------

      final name = args['userName'];

      if (name != null && name.toString().trim().isNotEmpty) {
        _userName = name.toString().trim();
      }

      // ----------------------------------------------------------
      // USER EMAIL
      // ----------------------------------------------------------

      final email = args['userEmail'];

      if (email != null && email.toString().trim().isNotEmpty) {
        _userEmail = email.toString().trim();
      }
    }

    // ============================================================
    // INITIALIZE PAGES
    // ============================================================

    _pages = [
      // ==========================================================
      // HOME / DASHBOARD
      // ==========================================================
      DashboardScreen(
        userName: _userName,
        onOpenAI: () {
          _changeTab(2);
        },
      ),

      // ==========================================================
      // LEARNING
      // ==========================================================
      const LearningScreen(),

      // ==========================================================
      // AI
      // ==========================================================
      AIScreen(userName: _userName),

      // ==========================================================
      // WORKSPACE
      // ==========================================================
      const WorkspaceScreen(),

      // ==========================================================
      // PROFILE
      // ==========================================================
      ProfileScreen(userName: _userName, userEmail: _userEmail),
    ];

    _pagesInitialized = true;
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
      body: IndexedStack(
        index: _currentIndex,
        children: _pagesInitialized ? _pages : const [SizedBox.shrink()],
      ),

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
