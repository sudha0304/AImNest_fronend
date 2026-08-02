import 'package:flutter/material.dart';

// Splash
import '../../screens/splash/splash_screen.dart';

// Authentication
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/signup_screen.dart';
import '../../screens/auth/otp_screen.dart';

// Home
import '../../screens/home/home_screen.dart';

// Workspace
import '../../screens/workspace/create_workspace_screen.dart';

// Settings
import '../../screens/settings/settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  //------------------------------------------------
  // Route Names
  //------------------------------------------------

  static const String splash = "/";
  static const String login = "/login";
  static const String signup = "/signup";
  static const String otp = "/otp";

  static const String home = "/home";

  static const String createWorkspace = "/create-workspace";

  static const String settings = "/settings";

  //------------------------------------------------
  // Route Generator
  //------------------------------------------------

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      //----------------------------------------
      // Splash
      //----------------------------------------

      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      //----------------------------------------
      // Login
      //----------------------------------------

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      //----------------------------------------
      // Signup
      //----------------------------------------

      case signup:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());

      //----------------------------------------
      // OTP
      //----------------------------------------

      case otp:
        return MaterialPageRoute(builder: (_) => const OTPScreen());

      //----------------------------------------
      // Home
      //----------------------------------------

      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      //----------------------------------------
      // Create Workspace
      //----------------------------------------

      case createWorkspace:
        return MaterialPageRoute(builder: (_) => const CreateWorkspaceScreen());

      //----------------------------------------
      // Settings
      //----------------------------------------

      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      //----------------------------------------
      // Unknown Route
      //----------------------------------------

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text("Page Not Found")),
            body: Center(
              child: Text(
                "No route found\n${routeSettings.name}",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        );
    }
  }
}
