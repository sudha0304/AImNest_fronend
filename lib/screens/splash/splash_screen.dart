import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../services/api/api_client.dart';
import '../auth/token_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  bool _checkingLogin = true;
  bool _hasValidSession = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPersistentLogin();
    });
  }

  // ============================================================
  // CHECK PERSISTENT LOGIN
  // ============================================================

  Future<void> _checkPersistentLogin() async {
    try {
      final String? accessToken = await _tokenStorage.getAccessToken();

      // --------------------------------------------------------
      // NO SAVED TOKEN
      // --------------------------------------------------------

      if (accessToken == null || accessToken.trim().isEmpty) {
        if (!mounted) return;

        setState(() {
          _checkingLogin = false;
          _hasValidSession = false;
        });

        return;
      }

      debugPrint('PERSISTENT LOGIN: Access token found');

      // --------------------------------------------------------
      // VALIDATE TOKEN WITH BACKEND
      // --------------------------------------------------------

      final result = await _apiClient.getCurrentUser(
        accessToken: accessToken.trim(),
      );

      final int statusCode = result['statusCode'] as int;
      final dynamic responseData = result['data'];

      debugPrint('PERSISTENT LOGIN STATUS: $statusCode');

      // --------------------------------------------------------
      // TOKEN VALID
      // --------------------------------------------------------

      if (statusCode >= 200 && statusCode < 300) {
        String userName = await _tokenStorage.getUserName() ?? '';

        String userEmail = await _tokenStorage.getUserEmail() ?? '';

        // Get user information from backend if local
        // storage does not have it.
        if (userName.trim().isEmpty) {
          userName = _extractUserName(responseData);
        }

        if (userEmail.trim().isEmpty) {
          userEmail = _extractUserEmail(responseData);
        }

        if (userName.trim().isEmpty) {
          userName = 'User';
        }

        // Save recovered user information.
        await _tokenStorage.saveUserData(
          userName: userName.trim(),
          userEmail: userEmail.trim(),
        );

        if (!mounted) return;

        setState(() {
          _checkingLogin = false;
          _hasValidSession = true;
        });

        // Keep splash visible for a short moment.
        await Future.delayed(const Duration(milliseconds: 500));

        if (!mounted) return;

        // Automatically open Home.
        _goToHome(
          userName: userName.trim(),
          userEmail: userEmail.trim(),
          accessToken: accessToken.trim(),
        );

        return;
      }

      // --------------------------------------------------------
      // TOKEN EXPIRED / INVALID
      // --------------------------------------------------------

      if (statusCode == 401 || statusCode == 403) {
        debugPrint('PERSISTENT LOGIN: Token expired or invalid');

        await _tokenStorage.clearTokens();

        if (!mounted) return;

        setState(() {
          _checkingLogin = false;
          _hasValidSession = false;
        });

        return;
      }

      // --------------------------------------------------------
      // OTHER SERVER RESPONSE
      // --------------------------------------------------------
      //
      // Do NOT delete the token for temporary server problems.
      // --------------------------------------------------------

      if (!mounted) return;

      setState(() {
        _checkingLogin = false;
        _hasValidSession = false;
      });
    } catch (e) {
      debugPrint('PERSISTENT LOGIN ERROR: $e');

      // IMPORTANT:
      // Network/server error வந்ததுக்காக token clear
      // பண்ணக்கூடாது.
      if (!mounted) return;

      setState(() {
        _checkingLogin = false;
        _hasValidSession = false;
      });
    }
  }

  // ============================================================
  // GO TO LOGIN
  // ============================================================

  void _goToLogin() {
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  // ============================================================
  // GO TO HOME
  // ============================================================

  void _goToHome({
    required String userName,
    required String userEmail,
    required String accessToken,
  }) {
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
      arguments: {
        'userName': userName,
        'userEmail': userEmail,
        'accessToken': accessToken,
      },
    );
  }

  // ============================================================
  // FIND VALUE
  // ============================================================

  dynamic _findValue(dynamic data, String key) {
    if (data is Map) {
      if (data.containsKey(key) && data[key] != null) {
        return data[key];
      }

      for (final value in data.values) {
        final dynamic result = _findValue(value, key);

        if (result != null) {
          return result;
        }
      }
    }

    if (data is List) {
      for (final item in data) {
        final dynamic result = _findValue(item, key);

        if (result != null) {
          return result;
        }
      }
    }

    return null;
  }

  // ============================================================
  // EXTRACT USER NAME
  // ============================================================

  String _extractUserName(dynamic data) {
    const List<String> nameKeys = [
      'name',
      'full_name',
      'fullName',
      'display_name',
      'displayName',
      'username',
      'user_name',
      'userName',
      'first_name',
      'firstName',
    ];

    for (final key in nameKeys) {
      final dynamic value = _findValue(data, key);

      if (value == null) {
        continue;
      }

      final String name = value.toString().trim();

      if (_isValidUserName(name)) {
        return name;
      }
    }

    return '';
  }

  // ============================================================
  // EXTRACT USER EMAIL
  // ============================================================

  String _extractUserEmail(dynamic data) {
    final dynamic value = _findValue(data, 'email');

    if (value == null) {
      return '';
    }

    return value.toString().trim();
  }

  // ============================================================
  // VALID USER NAME
  // ============================================================

  bool _isValidUserName(String value) {
    if (value.isEmpty) {
      return false;
    }

    if (value.contains('@')) {
      return false;
    }

    final String lowerValue = value.toLowerCase();

    if (lowerValue == 'null' ||
        lowerValue == 'undefined' ||
        lowerValue == 'user') {
      return false;
    }

    return true;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ======================================================
          // BACKGROUND
          // ======================================================
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/splash_background.png',
                  fit: BoxFit.cover,
                ),
                Container(color: Colors.white.withValues(alpha: 0.20)),
              ],
            ),
          ),

          // ======================================================
          // CONTENT
          // ======================================================
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isCompact = constraints.maxHeight < 700;

                final double logoSize = isCompact
                    ? constraints.maxHeight * 0.34
                    : math.min(360.0, constraints.maxHeight * 0.4);

                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        SizedBox(
                          height: isCompact ? 12 : constraints.maxHeight * 0.06,
                        ),

                        // ==================================================
                        // LOGO
                        // ==================================================
                        Center(
                          child: Image.asset(
                            'assets/images/almnest_logo.png',
                            width: logoSize,
                            height: logoSize,
                            fit: BoxFit.contain,
                          ),
                        ),

                        SizedBox(
                          height: isCompact ? 16 : constraints.maxHeight * 0.04,
                        ),

                        // ==================================================
                        // TITLE
                        // ==================================================
                        const Text(
                          'AlmNest',
                          style: TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w800,
                            color: Color(0xff143D8F),
                          ),
                        ),

                        SizedBox(height: isCompact ? 6 : 10),

                        // ==================================================
                        // SUBTITLE
                        // ==================================================
                        const Text(
                          'Your Journey to Success',
                          style: TextStyle(
                            fontSize: 21,
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        SizedBox(
                          height: isCompact ? 20 : constraints.maxHeight * 0.05,
                        ),

                        // ==================================================
                        // FEATURE ICONS
                        // ==================================================
                        if (!isCompact) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              buildIcon(Icons.menu_book),
                              buildIcon(Icons.groups),
                              buildIcon(Icons.lightbulb_outline),
                              buildIcon(Icons.track_changes),
                              buildIcon(Icons.work_outline),
                              buildIcon(Icons.bar_chart),
                            ],
                          ),

                          SizedBox(height: constraints.maxHeight * 0.05),
                        ],

                        // ==================================================
                        // LOGIN CHECK
                        // ==================================================
                        if (_checkingLogin)
                          SizedBox(
                            width: double.infinity,
                            height: isCompact ? 64 : 70,
                            child: const Center(
                              child: SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xff123A8C),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (!_hasValidSession)
                          SizedBox(
                            width: double.infinity,
                            height: isCompact ? 64 : 70,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                elevation: 15,
                                backgroundColor: const Color(0xff123A8C),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(40),
                                ),
                              ),
                              onPressed: _goToLogin,
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'CONTINUE',
                                    style: TextStyle(
                                      fontSize: 23,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 15),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          SizedBox(
                            width: double.infinity,
                            height: isCompact ? 64 : 70,
                            child: const Center(
                              child: Text(
                                'Opening AImNest...',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xff123A8C),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                        SizedBox(
                          height: isCompact ? 16 : constraints.maxHeight * 0.03,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FEATURE ICON
  // ============================================================

  static Widget buildIcon(IconData icon) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icon, color: const Color(0xff123A8C), size: 28),
    );
  }
}
