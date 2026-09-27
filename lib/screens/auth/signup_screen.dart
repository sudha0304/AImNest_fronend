import 'package:flutter/material.dart';

import '../../services/api/api_client.dart';
import 'otp_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final ApiClient _apiClient = ApiClient();

  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ============================================================
  // STATE
  // ============================================================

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
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  // ============================================================
  // SIGN UP
  // ============================================================

  Future<void> _signUp() async {
    final String name = nameController.text.trim();
    final String email = emailController.text.trim();
    final String phone = phoneController.text.trim();
    final String password = passwordController.text;

    // ==========================================================
    // REQUIRED FIELD VALIDATION
    // ==========================================================

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    // ==========================================================
    // NAME VALIDATION
    // ==========================================================

    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name must contain at least 2 characters'),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    // ==========================================================
    // PASSWORD VALIDATION
    // ==========================================================

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must contain at least 6 characters'),
          backgroundColor: Colors.red,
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
      // REGISTER USER
      // ========================================================

      final result = await _apiClient.register(
        name: name,
        email: email,
        password: password,
        phone: phone.isEmpty ? null : phone,
      );

      final int statusCode = result['statusCode'] as int;

      final Map<String, dynamic> data = result['data'] as Map<String, dynamic>;

      if (!mounted) {
        return;
      }

      // ========================================================
      // REGISTRATION SUCCESS
      // ========================================================

      if (statusCode >= 200 && statusCode < 300) {
        debugPrint('========================================');
        debugPrint('REGISTRATION SUCCESS');
        debugPrint('REGISTERED NAME: $name');
        debugPrint('REGISTERED EMAIL: $email');
        debugPrint('========================================');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // ======================================================
        // IMPORTANT
        //
        // Pass the name entered during signup directly to OTP.
        // ======================================================

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OTPScreen(email: email, userName: name),
          ),
        );
      } else {
        // ======================================================
        // REGISTRATION FAILED
        // ======================================================

        final String message = _getErrorMessage(data);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('SIGN UP ERROR: $e');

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
  // ERROR MESSAGE
  // ============================================================

  String _getErrorMessage(Map<String, dynamic> data) {
    final dynamic detail = data['detail'];

    if (detail is String && detail.isNotEmpty) {
      return detail;
    }

    if (detail is List && detail.isNotEmpty) {
      final dynamic firstError = detail.first;

      if (firstError is Map<String, dynamic>) {
        final dynamic message = firstError['msg'];

        if (message != null) {
          return message.toString();
        }
      }

      return detail.toString();
    }

    final dynamic message = data['message'];

    if (message is String && message.isNotEmpty) {
      return message;
    }

    return 'Registration failed. Please try again.';
  }

  // ============================================================
  // TEXT FIELD DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
      prefixIcon: Icon(icon, size: 21, color: Colors.grey),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xffB8B8BE), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Color(0xffB8B8BE), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);

    final double screenHeight = mediaQuery.size.height;
    final double keyboardHeight = mediaQuery.viewInsets.bottom;

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                bottom: keyboardHeight > 0 ? 20 : 15,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  children: [
                    // ==================================================
                    // TOP TITLE
                    // ==================================================
                    SizedBox(height: screenHeight < 700 ? 18 : 28),

                    const Text(
                      'SIGN UP',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    // ==================================================
                    // LOGO
                    // ==================================================
                    SizedBox(height: screenHeight < 700 ? 10 : 15),

                    Image.asset(
                      'assets/images/almnest_logo.png',
                      width: screenHeight < 700 ? 120 : 145,
                      height: screenHeight < 700 ? 120 : 145,
                      fit: BoxFit.contain,
                    ),

                    // ==================================================
                    // CREATE ACCOUNT TITLE
                    // ==================================================
                    SizedBox(height: screenHeight < 700 ? 8 : 12),

                    const Text(
                      'Create your account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==================================================
                    // NAME
                    // ==================================================
                    TextField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: _inputDecoration(
                        hintText: 'Name',
                        icon: Icons.person_outline,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ==================================================
                    // EMAIL
                    // ==================================================
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        hintText: 'Email',
                        icon: Icons.email_outlined,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ==================================================
                    // PHONE
                    // ==================================================
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        hintText: 'Phone (Optional)',
                        icon: Icons.phone_outlined,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ==================================================
                    // PASSWORD
                    // ==================================================
                    TextField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!_isLoading) {
                          _signUp();
                        }
                      },
                      decoration: _inputDecoration(
                        hintText: 'Password',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: Colors.grey,
                            size: 21,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ==================================================
                    // SIGN UP BUTTON
                    // ==================================================
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          disabledBackgroundColor: Colors.grey.shade400,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 23,
                                height: 23,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 17),

                    // ==================================================
                    // SOCIAL LOGIN TEXT
                    // ==================================================
                    const Text(
                      'or sign up with',
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),

                    const SizedBox(height: 12),

                    // ==================================================
                    // SOCIAL BUTTONS
                    // ==================================================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _socialButton(icon: Icons.facebook, onPressed: () {}),

                        const SizedBox(width: 28),

                        _socialButton(
                          child: const Text(
                            'G',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                          onPressed: () {},
                        ),

                        const SizedBox(width: 28),

                        _socialButton(icon: Icons.apple, onPressed: () {}),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // ==================================================
                    // LOGIN TEXT
                    // ==================================================
                    const Text(
                      'Already have an account?',
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),

                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              Navigator.pop(context);
                            },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 5,
                        ),
                      ),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: buttonColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // SOCIAL BUTTON
  // ============================================================

  Widget _socialButton({
    IconData? icon,
    Widget? child,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 46,
      height: 46,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xffE0E7FF),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: child ?? Icon(icon, size: 21, color: primaryColor),
      ),
    );
  }
}
