import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../services/api/api_client.dart';
import '../../services/auth/token_storage.dart';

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

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Hide keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      // Call backend login API
      final result = await _apiClient.login(
        email: _usernameController.text.trim(),
        password: _passwordController.text,
      );

      final int statusCode = result['statusCode'] as int;

      final Map<String, dynamic> data = result['data'] as Map<String, dynamic>;

      if (!mounted) {
        return;
      }

      // ----------------------------------------------------------
      // LOGIN SUCCESS
      // ----------------------------------------------------------
      if (statusCode >= 200 && statusCode < 300) {
        final String? accessToken = data['accessToken'] as String?;

        final String? refreshToken = data['refreshToken'] as String?;

        // Make sure backend returned both tokens
        if (accessToken == null || accessToken.isEmpty) {
          throw Exception('Login response did not contain an access token.');
        }

        if (refreshToken == null || refreshToken.isEmpty) {
          throw Exception('Login response did not contain a refresh token.');
        }

        // Save tokens securely
        await _tokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login successful'),
            backgroundColor: Colors.green,
          ),
        );

        // Go to Home
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
      // ----------------------------------------------------------
      // LOGIN FAILED
      // ----------------------------------------------------------
      else {
        final String message = _getErrorMessage(data);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');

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

  String _getErrorMessage(Map<String, dynamic> data) {
    final dynamic detail = data['detail'];

    // FastAPI string error
    if (detail is String && detail.trim().isNotEmpty) {
      return detail;
    }

    // FastAPI validation error
    if (detail is List && detail.isNotEmpty) {
      final dynamic firstError = detail.first;

      if (firstError is Map<String, dynamic>) {
        final dynamic message = firstError['msg'];

        if (message is String && message.trim().isNotEmpty) {
          return message;
        }
      }
    }

    // Generic backend message
    final dynamic message = data['message'];

    if (message is String && message.trim().isNotEmpty) {
      return message;
    }

    return 'Login failed. Please check your email and password.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F8FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 10),

                // ------------------------------------------------
                // Title
                // ------------------------------------------------
                const Text(
                  "SIGN IN",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff163D7A),
                  ),
                ),

                const SizedBox(height: 5),

                // ------------------------------------------------
                // Logo
                // ------------------------------------------------
                Image.asset(
                  "assets/images/almnest_logo.png",
                  width: 250,
                  height: 250,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 5),

                const Text(
                  "Welcome back!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff163D7A),
                  ),
                ),

                const SizedBox(height: 25),

                // ------------------------------------------------
                // Username / Email
                // ------------------------------------------------
                TextFormField(
                  controller: _usernameController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter Username";
                    }

                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: "Username",
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ------------------------------------------------
                // Password
                // ------------------------------------------------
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
                      return "Minimum 6 characters";
                    }

                    return null;
                  },
                  decoration: InputDecoration(
                    hintText: "Password",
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

                // ------------------------------------------------
                // Forgot Password
                // ------------------------------------------------
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isLoading ? null : () {},
                    child: const Text(
                      "Forgot Password?",
                      style: TextStyle(color: Color(0xff163D7A)),
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                // ------------------------------------------------
                // Login Button
                // ------------------------------------------------
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff143E7A),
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
                            "Login",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 0),

                const Text(
                  "or login with",
                  style: TextStyle(color: Colors.black54),
                ),

                const SizedBox(height: 18),

                // ------------------------------------------------
                // Social Login
                // ------------------------------------------------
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

                // ------------------------------------------------
                // Sign Up
                // ------------------------------------------------
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          Navigator.pushNamed(context, AppRoutes.signup);
                        },
                  child: const Text(
                    "Sign up",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff163D7A),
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
      child: Icon(icon, color: const Color(0xff163D7A), size: 30),
    );
  }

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
          "G",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xff163D7A),
          ),
        ),
      ),
    );
  }
}
