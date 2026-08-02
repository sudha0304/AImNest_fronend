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

  //--------------------------------------------------------
  // Pages
  //--------------------------------------------------------

  final List<Widget> _pages = const [
    DashboardScreen(),

    // Goals Screen
    LearningScreen(),

    // AI Screen
    AIScreen(),

    // Workspace
    WorkspaceScreen(),

    // Profile
    ProfileScreen(),
  ];

  //--------------------------------------------------------
  // Change Bottom Navigation Tab
  //--------------------------------------------------------

  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),

      body: IndexedStack(index: _currentIndex, children: _pages),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _changeTab,
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xff2563EB).withOpacity(.15),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: "Home",
          ),

          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: "Goals",
          ),

          NavigationDestination(
            icon: Icon(Icons.smart_toy_outlined),
            selectedIcon: Icon(Icons.smart_toy),
            label: "AI",
          ),

          NavigationDestination(
            icon: Icon(Icons.workspaces_outline),
            selectedIcon: Icon(Icons.workspaces),
            label: "Workspace",
          ),

          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
