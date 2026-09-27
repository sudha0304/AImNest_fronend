import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String baseUrl = 'http://192.168.1.10:8000';

  // ============================================================
  // HEALTH CHECK
  // ============================================================

  Future<http.Response> healthCheck() async {
    final uri = Uri.parse('$baseUrl/api/health');

    debugPrint('HEALTH CHECK URL: $uri');

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    );

    debugPrint('HEALTH STATUS: ${response.statusCode}');
    debugPrint('HEALTH BODY: ${response.body}');

    return response;
  }

  // ============================================================
  // REGISTER
  // ============================================================

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/register');

    debugPrint('REGISTER URL: $uri');
    debugPrint('REGISTER EMAIL: $email');

    try {
      final Map<String, dynamic> requestBody = {
        'name': name,
        'email': email,
        'password': password,
      };

      if (phone != null && phone.trim().isNotEmpty) {
        requestBody['phone'] = phone.trim();
      }

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      debugPrint('REGISTER STATUS: ${response.statusCode}');
      debugPrint('REGISTER BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('REGISTER API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/login');

    debugPrint('LOGIN URL: $uri');
    debugPrint('LOGIN EMAIL: $email');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'password': password}),
      );

      debugPrint('LOGIN STATUS: ${response.statusCode}');
      debugPrint('LOGIN BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('LOGIN API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // VERIFY OTP
  // ============================================================

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/verify-otp');

    debugPrint('OTP VERIFY URL: $uri');
    debugPrint('OTP VERIFY EMAIL: $email');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'otp': otp}),
      );

      debugPrint('OTP STATUS: ${response.statusCode}');
      debugPrint('OTP BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('OTP VERIFY API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // RESEND OTP
  // ============================================================

  Future<Map<String, dynamic>> resendOtp({required String email}) async {
    final uri = Uri.parse('$baseUrl/api/auth/resend-otp');

    debugPrint('RESEND OTP URL: $uri');
    debugPrint('RESEND OTP EMAIL: $email');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'otp': ''}),
      );

      debugPrint('RESEND OTP STATUS: ${response.statusCode}');
      debugPrint('RESEND OTP BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('RESEND OTP API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // FORGOT PASSWORD
  // ============================================================

  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    final uri = Uri.parse('$baseUrl/api/auth/forgot-password');

    debugPrint('FORGOT PASSWORD URL: $uri');
    debugPrint('FORGOT PASSWORD EMAIL: $email');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email}),
      );

      debugPrint('FORGOT PASSWORD STATUS: ${response.statusCode}');
      debugPrint('FORGOT PASSWORD BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('FORGOT PASSWORD API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // RESET PASSWORD
  // ============================================================

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/reset-password');

    debugPrint('RESET PASSWORD URL: $uri');
    debugPrint('RESET PASSWORD EMAIL: $email');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'new_password': newPassword,
        }),
      );

      debugPrint('RESET PASSWORD STATUS: ${response.statusCode}');
      debugPrint('RESET PASSWORD BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('RESET PASSWORD API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // CURRENT USER
  // ============================================================

  Future<Map<String, dynamic>> getCurrentUser({
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/me');

    debugPrint('CURRENT USER URL: $uri');

    try {
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('CURRENT USER STATUS: ${response.statusCode}');
      debugPrint('CURRENT USER BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('CURRENT USER API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // REFRESH TOKEN
  // ============================================================

  Future<Map<String, dynamic>> refreshToken({
    required String refreshToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/auth/refresh');

    debugPrint('REFRESH TOKEN URL: $uri');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      debugPrint('REFRESH STATUS: ${response.statusCode}');
      debugPrint('REFRESH BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('REFRESH TOKEN API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<Map<String, dynamic>> logout({required String refreshToken}) async {
    final uri = Uri.parse('$baseUrl/api/auth/logout');

    debugPrint('LOGOUT URL: $uri');

    try {
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      debugPrint('LOGOUT STATUS: ${response.statusCode}');
      debugPrint('LOGOUT BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('LOGOUT API ERROR: $e');
      rethrow;
    }
  }

  // ============================================================
  // COMMON RESPONSE PARSER
  // ============================================================

  Map<String, dynamic> _parseResponse(http.Response response) {
    if (response.body.trim().isEmpty) {
      return {
        'statusCode': response.statusCode,
        'data': <String, dynamic>{'message': 'Empty response from server'},
      };
    }

    try {
      final dynamic decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return {'statusCode': response.statusCode, 'data': decoded};
      }

      return {
        'statusCode': response.statusCode,
        'data': <String, dynamic>{
          'message': 'Invalid response format from server',
        },
      };
    } catch (e) {
      debugPrint('RESPONSE JSON PARSE ERROR: $e');

      return {
        'statusCode': response.statusCode,
        'data': <String, dynamic>{
          'message': 'Invalid JSON response from server',
        },
      };
    }
  }
}
