import 'package:flutter/material.dart';

import '../dashboard/dashboard_screen.dart';
import '../Goals/goals_screen.dart';
import '../ai/ai_screen.dart';
import '../workspace/workspace_screen.dart';
import '../profile/profile_screen.dart';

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

  final List<Widget> _pages = const [
    DashboardScreen(),
    LearningScreen(),
    AIScreen(),
    WorkspaceScreen(),
    ProfileScreen(),
  ];

  // ============================================================
  // CHANGE TAB
  // ============================================================

  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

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
      // BOTTOM NAVIGATION
      // ==========================================================
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,

        onDestinationSelected: _changeTab,

        height: 72,

        backgroundColor: isDarkMode ? const Color(0xff151629) : Colors.white,

        indicatorColor: isDarkMode
            ? const Color(0xff6C3BFF).withValues(alpha: 0.25)
            : const Color(0xff2563EB).withValues(alpha: 0.15),

        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

        // ========================================================
        // LABEL STYLE
        // ========================================================
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: isDarkMode
                  ? const Color(0xffB9A7FF)
                  : const Color(0xff2563EB),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            );
          }

          return TextStyle(
            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
            fontSize: 12,
          );
        }),

        // ========================================================
        // DESTINATIONS
        // ========================================================
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Goals',
          ),

          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: 'AI',
          ),

          NavigationDestination(
            icon: Icon(Icons.workspaces_outline),
            selectedIcon: Icon(Icons.workspaces),
            label: 'Workspace',
          ),

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
