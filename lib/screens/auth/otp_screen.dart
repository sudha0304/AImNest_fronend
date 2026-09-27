import 'package:flutter/material.dart';

import '../../app/routes/app_routes.dart';
import '../../services/api/api_client.dart';
import 'reset_password_screen.dart';

class OTPScreen extends StatefulWidget {
  final String email;
  final String userName;

  // true  = Forgot Password OTP
  // false = Signup OTP
  final bool isPasswordReset;

  const OTPScreen({
    super.key,
    required this.email,
    required this.userName,
    this.isPasswordReset = false,
  });

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final ApiClient _apiClient = ApiClient();

  // ============================================================
  // OTP CONTROLLERS
  // ============================================================

  final List<TextEditingController> controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );

  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  bool _isResending = false;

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
    for (final controller in controllers) {
      controller.dispose();
    }

    for (final node in focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  // ============================================================
  // OTP VALUE
  // ============================================================

  String get _otp {
    return controllers.map((controller) => controller.text.trim()).join();
  }

  // ============================================================
  // CLEAR OTP
  // ============================================================

  void _clearOtp() {
    for (final controller in controllers) {
      controller.clear();
    }

    FocusScope.of(context).requestFocus(focusNodes[0]);
  }

  // ============================================================
  // FIND VALUE RECURSIVELY
  // ============================================================

  dynamic _findValue(dynamic data, String key) {
    if (data is Map) {
      if (data.containsKey(key) && data[key] != null) {
        return data[key];
      }

      for (final value in data.values) {
        final result = _findValue(value, key);

        if (result != null) {
          return result;
        }
      }
    }

    if (data is List) {
      for (final item in data) {
        final result = _findValue(item, key);

        if (result != null) {
          return result;
        }
      }
    }

    return null;
  }

  // ============================================================
  // EXTRACT ACCESS TOKEN
  // ============================================================

  String _extractAccessToken(dynamic data) {
    final token = _findValue(data, 'access_token');

    if (token != null) {
      final value = token.toString().trim();

      if (value.isNotEmpty) {
        return value;
      }
    }

    final alternateToken = _findValue(data, 'token');

    if (alternateToken != null) {
      final value = alternateToken.toString().trim();

      if (value.isNotEmpty) {
        return value;
      }
    }

    return '';
  }

  // ============================================================
  // OTP BOX
  // ============================================================

  Widget otpBox(int index) {
    return SizedBox(
      width: 45,
      height: 55,
      child: TextField(
        controller: controllers[index],
        focusNode: focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        enabled: !_isLoading && !_isResending,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: '',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryColor, width: 1.5),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            FocusScope.of(context).requestFocus(focusNodes[index + 1]);
          } else if (value.isEmpty && index > 0) {
            FocusScope.of(context).requestFocus(focusNodes[index - 1]);
          }
        },
      ),
    );
  }

  // ============================================================
  // VERIFY OTP
  // ============================================================

  Future<void> verifyOtp() async {
    final String otp = _otp;

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 6-digit OTP'),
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
      // PASSWORD RESET FLOW
      // ========================================================

      if (widget.isPasswordReset) {
        // For password reset, the OTP is validated
        // together with the new password.
        //
        // Therefore we move to the Reset Password screen
        // and pass the OTP along with the email.

        if (!mounted) {
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResetPasswordScreen(email: widget.email, otp: otp),
          ),
        );

        return;
      }

      // ========================================================
      // SIGNUP OTP VERIFICATION
      // ========================================================

      final result = await _apiClient.verifyOtp(email: widget.email, otp: otp);

      final int statusCode = result['statusCode'] as int;

      final dynamic responseData = result['data'];

      debugPrint('========================================');
      debugPrint('OTP VERIFY STATUS: $statusCode');
      debugPrint('OTP VERIFY RESPONSE: $responseData');
      debugPrint('SIGNUP USER NAME: ${widget.userName}');
      debugPrint('========================================');

      if (!mounted) {
        return;
      }

      // ========================================================
      // OTP SUCCESS
      // ========================================================

      if (statusCode >= 200 && statusCode < 300) {
        final String accessToken = _extractAccessToken(responseData);

        debugPrint(
          'ACCESS TOKEN FOUND: '
          '${accessToken.isNotEmpty}',
        );

        String userName = widget.userName.trim();

        if (userName.isEmpty) {
          userName = 'User';
        }

        debugPrint('FINAL USER NAME: $userName');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('OTP verified successfully'),
            backgroundColor: Colors.green,
          ),
        );

        // ======================================================
        // GO TO HOME
        // ======================================================

        Navigator.pushReplacementNamed(
          context,
          AppRoutes.home,
          arguments: {'userName': userName, 'accessToken': accessToken},
        );
      } else {
        // ======================================================
        // OTP FAILED
        // ======================================================

        String message = 'Invalid or expired OTP';

        if (responseData is Map) {
          final detail = responseData['detail'];

          final apiMessage = responseData['message'];

          if (detail != null) {
            message = detail.toString();
          } else if (apiMessage != null) {
            message = apiMessage.toString();
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('OTP VERIFY ERROR: $e');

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
  // RESEND OTP
  // ============================================================

  Future<void> resendOtp() async {
    if (_isLoading || _isResending) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isResending = true;
    });

    try {
      final result = await _apiClient.resendOtp(email: widget.email);

      final int statusCode = result['statusCode'] as int;

      final dynamic responseData = result['data'];

      debugPrint('========================================');
      debugPrint('RESEND OTP STATUS: $statusCode');
      debugPrint('RESEND OTP RESPONSE: $responseData');
      debugPrint('========================================');

      if (!mounted) {
        return;
      }

      if (statusCode >= 200 && statusCode < 300) {
        _clearOtp();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('A new OTP has been sent to your email.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        String message = 'Unable to resend OTP';

        if (responseData is Map) {
          final detail = responseData['detail'];

          final apiMessage = responseData['message'];

          if (detail != null) {
            message = detail.toString();
          } else if (apiMessage != null) {
            message = apiMessage.toString();
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('RESEND OTP ERROR: $e');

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
          _isResending = false;
        });
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            children: [
              // ==================================================
              // TITLE
              // ==================================================
              const SizedBox(height: 10),

              Text(
                widget.isPasswordReset ? 'RESET PASSWORD' : 'OTP VERIFICATION',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),

              const SizedBox(height: 18),

              // ==================================================
              // LOGO
              // ==================================================
              Image.asset(
                'assets/images/almnest_logo.png',
                width: screenHeight < 700 ? 130 : 155,
                height: screenHeight < 700 ? 130 : 155,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 15),

              // ==================================================
              // HEADER
              // ==================================================
              Text(
                widget.isPasswordReset
                    ? 'Verify password reset'
                    : 'Verify your account',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                widget.isPasswordReset
                    ? 'Enter the OTP sent to\n${widget.email}'
                    : 'Enter the OTP sent to\n${widget.email}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: Colors.grey),
              ),

              const SizedBox(height: 25),

              // ==================================================
              // OTP BOXES
              // ==================================================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) => otpBox(index)),
              ),

              const SizedBox(height: 28),

              // ==================================================
              // VERIFY BUTTON
              // ==================================================
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: (_isLoading || _isResending) ? null : verifyOtp,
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
                      : Text(
                          widget.isPasswordReset ? 'Continue' : 'Verify',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              // ==================================================
              // RESEND OTP
              // ==================================================
              TextButton(
                onPressed: (_isLoading || _isResending) ? null : resendOtp,
                child: _isResending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primaryColor,
                        ),
                      )
                    : const Text(
                        'Resend OTP',
                        style: TextStyle(
                          color: buttonColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
