import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../services/api/api_client.dart';
import 'token_storage.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  bool _obscurePassword = true;
  bool _isLoading = false;

  // ============================================================
  // COLORS
  // ============================================================

  static const Color primaryColor = Color(0xff163D7A);

  static const Color buttonColor = Color(0xff143E7A);

  static const Color backgroundColor = Color(0xffF8F8FB);

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      final String email = _usernameController.text.trim();

      final String password = _passwordController.text;

      // ========================================================
      // LOGIN API
      // ========================================================

      final result = await _apiClient.login(email: email, password: password);

      final int statusCode = result['statusCode'] as int;

      final dynamic responseData = result['data'];

      debugPrint('========================================');
      debugPrint('LOGIN STATUS: $statusCode');
      debugPrint('LOGIN RESPONSE: $responseData');
      debugPrint('========================================');

      if (!mounted) {
        return;
      }

      // ========================================================
      // LOGIN SUCCESS
      // ========================================================

      if (statusCode >= 200 && statusCode < 300) {
        // ------------------------------------------------------
        // ACCESS TOKEN
        // ------------------------------------------------------

        final String accessToken = _extractToken(responseData, [
          'accessToken',
          'access_token',
          'token',
        ]);

        debugPrint(
          'ACCESS TOKEN FOUND: '
          '${accessToken.isNotEmpty}',
        );

        // ------------------------------------------------------
        // REFRESH TOKEN
        // ------------------------------------------------------

        final String refreshToken = _extractToken(responseData, [
          'refreshToken',
          'refresh_token',
        ]);

        debugPrint(
          'REFRESH TOKEN FOUND: '
          '${refreshToken.isNotEmpty}',
        );

        // ------------------------------------------------------
        // ACCESS TOKEN VALIDATION
        // ------------------------------------------------------

        if (accessToken.isEmpty) {
          throw Exception('Login response did not contain an access token.');
        }

        // ------------------------------------------------------
        // SAVE TOKENS
        // ------------------------------------------------------

        await _tokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        if (!mounted) {
          return;
        }

        // ======================================================
        // GET CURRENT LOGGED-IN USER
        // ======================================================

        String userName = '';
        String userEmail = email;

        try {
          final currentUserResult = await _apiClient.getCurrentUser(
            accessToken: accessToken,
          );

          final int currentUserStatus = currentUserResult['statusCode'] as int;

          final dynamic currentUserData = currentUserResult['data'];

          debugPrint('========================================');
          debugPrint(
            'CURRENT USER STATUS: '
            '$currentUserStatus',
          );
          debugPrint(
            'CURRENT USER RESPONSE: '
            '$currentUserData',
          );
          debugPrint('========================================');

          if (currentUserStatus >= 200 && currentUserStatus < 300) {
            // --------------------------------------------------
            // GET USER NAME
            // --------------------------------------------------

            userName = _extractUserName(currentUserData);

            // --------------------------------------------------
            // GET USER EMAIL
            // --------------------------------------------------

            final dynamic emailValue = _findValue(currentUserData, 'email');

            if (emailValue != null) {
              final String extractedEmail = emailValue.toString().trim();

              if (extractedEmail.isNotEmpty) {
                userEmail = extractedEmail;
              }
            }
          }
        } catch (e) {
          debugPrint('CURRENT USER FETCH ERROR: $e');
        }

        if (!mounted) {
          return;
        }

        // ======================================================
        // FALLBACK USER NAME
        // ======================================================

        if (userName.isEmpty) {
          userName = _extractUserName(responseData);
        }

        // ======================================================
        // FALLBACK EMAIL
        // ======================================================

        if (userEmail.trim().isEmpty) {
          final dynamic responseEmail = _findValue(responseData, 'email');

          if (responseEmail != null) {
            final String extractedEmail = responseEmail.toString().trim();

            if (extractedEmail.isNotEmpty) {
              userEmail = extractedEmail;
            }
          }
        }

        // ======================================================
        // FINAL USER NAME
        // ======================================================

        if (userName.isEmpty) {
          userName = 'User';
        }

        userName = userName.trim();
        userEmail = userEmail.trim();

        debugPrint('========================================');
        debugPrint('FINAL LOGIN USER NAME: $userName');
        debugPrint('FINAL LOGIN USER EMAIL: $userEmail');
        debugPrint('========================================');

        // ======================================================
        // SAVE USER DATA
        // ======================================================

        await _tokenStorage.saveUserData(
          userName: userName,
          userEmail: userEmail,
        );

        debugPrint('USER DATA SAVED TO SECURE STORAGE');

        if (!mounted) {
          return;
        }

        // ======================================================
        // LOGIN SUCCESS MESSAGE
        // ======================================================

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login successful'),
            backgroundColor: Colors.green,
          ),
        );

        // ======================================================
        // GO TO HOME
        // ======================================================

        Navigator.pushReplacementNamed(
          context,
          AppRoutes.home,
          arguments: {
            'userName': userName,
            'userEmail': userEmail,
            'accessToken': accessToken,
          },
        );
      }
      // ========================================================
      // LOGIN FAILED
      // ========================================================
      else {
        final Map<String, dynamic> errorData =
            responseData is Map<String, dynamic>
            ? responseData
            : <String, dynamic>{};

        final String message = _getErrorMessage(errorData);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');

      if (!mounted) {
        return;
      }

      String message = 'Unable to connect to the server. Please try again.';

      if (e.toString().contains('Login response did not contain')) {
        message = e.toString().replaceFirst('Exception: ', '');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // FORGOT PASSWORD
  // ============================================================

  Future<void> _forgotPassword() async {
    final String email = _usernameController.text.trim();

    // ----------------------------------------------------------
    // EMAIL EMPTY
    // ----------------------------------------------------------

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email address first.'),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // EMAIL VALIDATION
    // ----------------------------------------------------------

    final bool isValidEmail = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    ).hasMatch(email);

    if (!isValidEmail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address.'),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      // ========================================================
      // FORGOT PASSWORD API
      // ========================================================

      final result = await _apiClient.forgotPassword(email: email);

      final int statusCode = result['statusCode'] as int;

      final dynamic responseData = result['data'];

      debugPrint('========================================');
      debugPrint(
        'FORGOT PASSWORD STATUS: '
        '$statusCode',
      );
      debugPrint(
        'FORGOT PASSWORD RESPONSE: '
        '$responseData',
      );
      debugPrint('========================================');

      if (!mounted) {
        return;
      }

      // ========================================================
      // FORGOT PASSWORD SUCCESS
      // ========================================================

      if (statusCode >= 200 && statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset OTP has been sent to your email.'),
            backgroundColor: Colors.green,
          ),
        );

        // ------------------------------------------------------
        // GO TO PASSWORD RESET OTP SCREEN
        // ------------------------------------------------------

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                OTPScreen(email: email, userName: '', isPasswordReset: true),
          ),
        );
      }
      // ========================================================
      // FORGOT PASSWORD FAILED
      // ========================================================
      else {
        final Map<String, dynamic> errorData =
            responseData is Map<String, dynamic>
            ? responseData
            : <String, dynamic>{};

        final String message = _getErrorMessage(errorData);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('FORGOT PASSWORD ERROR: $e');

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to connect to the server. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // EXTRACT TOKEN
  // ============================================================

  String _extractToken(dynamic data, List<String> possibleKeys) {
    for (final key in possibleKeys) {
      final dynamic value = _findValue(data, key);

      if (value != null) {
        final String token = value.toString().trim();

        if (token.isNotEmpty) {
          return token;
        }
      }
    }

    return '';
  }

  // ============================================================
  // FIND VALUE RECURSIVELY
  // ============================================================

  dynamic _findValue(dynamic data, String key) {
    if (data is Map) {
      // Direct key
      if (data.containsKey(key) && data[key] != null) {
        return data[key];
      }

      // Search nested values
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

      if (value != null) {
        final String name = value.toString().trim();

        if (_isValidUserName(name)) {
          debugPrint(
            'USER NAME FOUND FROM KEY '
            '[$key]: $name',
          );

          return name;
        }
      }
    }

    return '';
  }

  // ============================================================
  // VALID USER NAME CHECK
  // ============================================================

  bool _isValidUserName(String value) {
    if (value.isEmpty) {
      return false;
    }

    // Don't accidentally display an email as name.
    if (value.contains('@')) {
      return false;
    }

    final String lowerValue = value.toLowerCase();

    if (lowerValue == 'null' ||
        lowerValue == 'user' ||
        lowerValue == 'undefined') {
      return false;
    }

    return true;
  }

  // ============================================================
  // ERROR MESSAGE
  // ============================================================

  String _getErrorMessage(Map<String, dynamic> data) {
    final dynamic detail = data['detail'];

    if (detail is String && detail.trim().isNotEmpty) {
      return detail;
    }

    if (detail is List && detail.isNotEmpty) {
      final dynamic firstError = detail.first;

      if (firstError is Map<String, dynamic>) {
        final dynamic message = firstError['msg'];

        if (message is String && message.trim().isNotEmpty) {
          return message;
        }
      }

      return detail.toString();
    }

    final dynamic message = data['message'];

    if (message is String && message.trim().isNotEmpty) {
      return message;
    }

    return 'Login failed. Please check your email and password.';
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 10),

                // ==================================================
                // TITLE
                // ==================================================
                const Text(
                  'SIGN IN',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 5),

                // ==================================================
                // LOGO
                // ==================================================
                Image.asset(
                  'assets/images/almnest_logo.png',
                  width: 250,
                  height: 250,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 5),

                // ==================================================
                // WELCOME
                // ==================================================
                const Text(
                  'Welcome back!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 25),

                // ==================================================
                // EMAIL / USERNAME
                // ==================================================
                TextFormField(
                  controller: _usernameController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter Username';
                    }

                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'Username',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ==================================================
                // PASSWORD
                // ==================================================
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  enabled: !_isLoading,
                  onFieldSubmitted: (_) {
                    if (!_isLoading) {
                      _login();
                    }
                  },
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Minimum 6 characters';
                    }

                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: _isLoading
                          ? null
                          : () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                // ==================================================
                // FORGOT PASSWORD
                // ==================================================
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isLoading ? null : _forgotPassword,
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(color: primaryColor),
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                // ==================================================
                // LOGIN BUTTON
                // ==================================================
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xff8A9BB5),
                      disabledForegroundColor: Colors.white,
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // ==================================================
                // SOCIAL LOGIN
                // ==================================================
                const Text(
                  'or login with',
                  style: TextStyle(color: Colors.black54),
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _socialButton(Icons.facebook),
                    _googleButton(),
                    _socialButton(Icons.apple),
                  ],
                ),

                const SizedBox(height: 30),

                const Text("Don't have an account?"),

                // ==================================================
                // SIGN UP
                // ==================================================
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          Navigator.pushNamed(context, AppRoutes.signup);
                        },
                  child: const Text(
                    'Sign up',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SOCIAL BUTTON
  // ============================================================

  Widget _socialButton(IconData icon) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: Icon(icon, color: primaryColor, size: 30),
    );
  }

  // ============================================================
  // GOOGLE BUTTON
  // ============================================================

  Widget _googleButton() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'G',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
      ),
    );
  }
}
