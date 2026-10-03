import 'package:flutter/material.dart';

import '../dashboard/dashboard_screen.dart';
import '../Goals/goals_screen.dart';
import '../ai/ai_screen.dart';
import '../tickets/tickets_screen.dart';
import '../profile/profile_screen.dart';

import 'widgets/aimnest_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ============================================================
  // CURRENT TAB
  // ============================================================

  int _currentIndex = 0;

  // ============================================================
  // USER DATA
  // ============================================================

  String _userName = 'User';
  String _userEmail = '';

  // ============================================================
  // ACCESS TOKEN
  // ============================================================

  String _accessToken = '';

  // ============================================================
  // PAGES
  // ============================================================

  late List<Widget> _pages;

  bool _pagesInitialized = false;

  // ============================================================
  // READ LOGIN ARGUMENTS
  // ============================================================

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_pagesInitialized) {
      return;
    }

    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map<String, dynamic>) {
      // --------------------------------------------------------
      // USER NAME
      // --------------------------------------------------------

      final dynamic name = args['userName'];

      if (name != null && name.toString().trim().isNotEmpty) {
        _userName = name.toString().trim();
      }

      // --------------------------------------------------------
      // USER EMAIL
      // --------------------------------------------------------

      final dynamic email = args['userEmail'];

      if (email != null && email.toString().trim().isNotEmpty) {
        _userEmail = email.toString().trim();
      }

      // --------------------------------------------------------
      // ACCESS TOKEN
      // --------------------------------------------------------

      final dynamic token = args['accessToken'];

      if (token != null && token.toString().trim().isNotEmpty) {
        _accessToken = token.toString().trim();
      }
    }

    // ==========================================================
    // INITIALIZE ALL HOME PAGES
    // ==========================================================

    _pages = [
      // --------------------------------------------------------
      // 0. DASHBOARD
      // --------------------------------------------------------
      DashboardScreen(
        userName: _userName,
        onOpenAI: () {
          _changeTab(2);
        },
      ),

      // --------------------------------------------------------
      // 1. GOALS
      // --------------------------------------------------------
      //
      // IMPORTANT:
      //
      // LearningScreen is already inside your
      // goals_screen.dart file.
      //
      // We are NOT importing or creating a separate
      // learning_screen.dart file.
      //
      // The access token received from LoginScreen is
      // passed directly into LearningScreen.
      // --------------------------------------------------------
      LearningScreen(accessToken: _accessToken),

      // --------------------------------------------------------
      // 2. AI ASSISTANT
      // --------------------------------------------------------
      AIScreen(userName: _userName),

      // --------------------------------------------------------
      // 3. TICKETS
      // --------------------------------------------------------
      const TicketsScreen(),

      // --------------------------------------------------------
      // 4. PROFILE
      // --------------------------------------------------------
      ProfileScreen(userName: _userName, userEmail: _userEmail),
    ];

    _pagesInitialized = true;
  }

  // ============================================================
  // CHANGE TAB
  // ============================================================

  void _changeTab(int index) {
    if (!mounted) {
      return;
    }

    if (index < 0 || index >= _pages.length) {
      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    // ----------------------------------------------------------
    // WAIT UNTIL PAGES ARE INITIALIZED
    // ----------------------------------------------------------

    if (!_pagesInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // ----------------------------------------------------------
    // HOME SCREEN
    // ----------------------------------------------------------

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),

      // --------------------------------------------------------
      // BOTTOM NAVIGATION
      // --------------------------------------------------------
      bottomNavigationBar: AImNestBottomNav(
        currentIndex: _currentIndex,
        onTap: _changeTab,
      ),
    );
  }
}
