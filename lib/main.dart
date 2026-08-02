import 'package:flutter/material.dart';

import 'app/routes/app_routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlmNestApp());
}

class AlmNestApp extends StatelessWidget {
  const AlmNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      //======================================================
      // App Information
      //======================================================

      debugShowCheckedModeBanner: false,
      title: 'AImNest',

      //======================================================
      // Theme
      //======================================================

      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xff2563EB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff2563EB),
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

      darkTheme: ThemeData.dark(
        useMaterial3: true,
      ),

      themeMode: ThemeMode.light,

      //======================================================
      // Navigation
      //======================================================

      initialRoute: AppRoutes.splash,

      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
