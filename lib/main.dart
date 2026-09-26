import 'package:flutter/material.dart';

import 'app/routes/app_routes.dart';
import 'app/theme_controller.dart';
import 'services/api/api_test.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Temporary backend connectivity test.
  // Remove this after confirming the API connection.
  testApiConnection();

  runApp(const AlmNestApp());
}

class AlmNestApp extends StatelessWidget {
  const AlmNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.themeMode,
      builder: (context, currentThemeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'AImNest',

          // ==========================================================
          // LIGHT THEME
          // ==========================================================
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,

            primaryColor: const Color(0xff2563EB),

            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xff2563EB),
              brightness: Brightness.light,
            ),

            scaffoldBackgroundColor: const Color(0xffF8FAFC),

            fontFamily: 'Poppins',

            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.black,
            ),
          ),

          // ==========================================================
          // DARK THEME
          // ==========================================================
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,

            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xff6C3BFF),
              brightness: Brightness.dark,
            ),

            scaffoldBackgroundColor: const Color(0xff0F1020),

            cardColor: const Color(0xff191A2E),

            fontFamily: 'Poppins',

            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
              backgroundColor: Color(0xff0F1020),
              foregroundColor: Colors.white,
            ),

            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: Color(0xff151629),
              selectedItemColor: Color(0xff8B6CFF),
              unselectedItemColor: Colors.grey,
            ),

            inputDecorationTheme: const InputDecorationTheme(
              filled: true,
              fillColor: Color(0xff191A2E),
            ),
          ),

          // ==========================================================
          // THEME MODE
          // ==========================================================
          themeMode: currentThemeMode,

          // ==========================================================
          // ROUTES
          // ==========================================================
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
