import 'package:flutter/material.dart';

// ============================================================
// SPLASH
// ============================================================

import '../../screens/splash/splash_screen.dart';

// ============================================================
// AUTHENTICATION
// ============================================================

import '../../screens/auth/login_screen.dart';
import '../../screens/auth/otp_screen.dart';
import '../../screens/auth/signup_screen.dart';

// ============================================================
// HOME
// ============================================================

import '../../screens/home/home_screen.dart';

// ============================================================
// WORKSPACE
// ============================================================

import '../../screens/workspace/create_workspace_screen.dart';

// ============================================================
// SETTINGS
// ============================================================

import '../../screens/settings/settings_screen.dart';

class AppRoutes {
  AppRoutes._();

  // ============================================================
  // ROUTE NAMES
  // ============================================================

  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String otp = '/otp';

  static const String home = '/home';

  static const String createWorkspace = '/create-workspace';

  static const String settings = '/settings';

  // ============================================================
  // ROUTE GENERATOR
  // ============================================================

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      // ========================================================
      // SPLASH
      // ========================================================

      case splash:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return const SplashScreen();
          },
        );

      // ========================================================
      // LOGIN
      // ========================================================

      case login:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return const LoginScreen();
          },
        );

      // ========================================================
      // SIGNUP
      // ========================================================

      case signup:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return const SignUpScreen();
          },
        );

      // ========================================================
      // OTP
      // ========================================================

      case otp:
        return _otpRoute(routeSettings);

      // ========================================================
      // HOME
      // ========================================================

      case home:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return const HomeScreen();
          },
        );

      // ========================================================
      // CREATE WORKSPACE
      // ========================================================

      case createWorkspace:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return const CreateWorkspaceScreen();
          },
        );

      // ========================================================
      // SETTINGS
      // ========================================================

      case settings:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return const SettingsScreen();
          },
        );

      // ========================================================
      // UNKNOWN ROUTE
      // ========================================================

      default:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return Scaffold(
              appBar: AppBar(title: const Text('Page Not Found')),
              body: Center(
                child: Text(
                  'No route found\n${routeSettings.name}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            );
          },
        );
    }
  }

  // ============================================================
  // OTP ROUTE
  // ============================================================

  static Route<dynamic> _otpRoute(RouteSettings routeSettings) {
    final dynamic arguments = routeSettings.arguments;

    String email = '';
    String userName = 'User';

    // ----------------------------------------------------------
    // MAP ARGUMENTS
    // ----------------------------------------------------------

    if (arguments is Map) {
      final dynamic emailValue = arguments['email'];
      final dynamic nameValue = arguments['userName'];

      if (emailValue != null) {
        email = emailValue.toString().trim();
      }

      if (nameValue != null) {
        final String name = nameValue.toString().trim();

        if (name.isNotEmpty) {
          userName = name;
        }
      }
    }
    // ----------------------------------------------------------
    // STRING ARGUMENT
    // ----------------------------------------------------------
    else if (arguments is String) {
      email = arguments.trim();
    }

    // ----------------------------------------------------------
    // EMAIL VALIDATION
    // ----------------------------------------------------------

    if (email.isEmpty) {
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (context) {
          return Scaffold(
            appBar: AppBar(title: const Text('OTP Verification')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Email is required for OTP verification.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          );
        },
      );
    }

    // ----------------------------------------------------------
    // OTP SCREEN
    // ----------------------------------------------------------

    return MaterialPageRoute(
      settings: routeSettings,
      builder: (context) {
        return OTPScreen(email: email, userName: userName);
      },
    );
  }
}
