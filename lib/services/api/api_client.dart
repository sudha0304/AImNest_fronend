import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../auth/token_storage.dart';

class ApiClient {
  static const String baseUrl = 'http://192.168.1.10:8000';

  final TokenStorage _tokenStorage = TokenStorage();

  // All simultaneous 401 responses share one refresh operation.
  Future<String?>? _refreshFuture;

  Map<String, String> get _jsonHeaders => const {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Map<String, String> get _acceptHeaders => const {
    'Accept': 'application/json',
  };

  // ---------------------------------------------------------------------------
  // HEALTH CHECK (public)
  // ---------------------------------------------------------------------------

  Future<http.Response> healthCheck() async {
    final uri = Uri.parse('$baseUrl/api/health');
    final response = await http.get(uri, headers: _acceptHeaders);
    debugPrint('HEALTH STATUS: ${response.statusCode}');
    return response;
  }

  // ---------------------------------------------------------------------------
  // PUBLIC AUTH ENDPOINTS
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'email': email,
      'password': password,
    };
    if (phone != null && phone.trim().isNotEmpty) {
      body['phone'] = phone.trim();
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/register'),
        headers: _jsonHeaders,
        body: jsonEncode(body),
      );
      debugPrint('REGISTER STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('REGISTER API ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': email, 'password': password}),
      );
      // Never print the login response body because it may contain tokens.
      debugPrint('LOGIN STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('LOGIN API ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/verify-otp'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': email, 'otp': otp}),
      );
      debugPrint('OTP VERIFY STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('OTP VERIFY API ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resendOtp({required String email}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/resend-otp'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': email, 'otp': ''}),
      );
      debugPrint('RESEND OTP STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('RESEND OTP API ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/forgot-password'),
        headers: _jsonHeaders,
        body: jsonEncode({'email': email}),
      );
      debugPrint('FORGOT PASSWORD STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('FORGOT PASSWORD API ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/reset-password'),
        headers: _jsonHeaders,
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'new_password': newPassword,
        }),
      );
      debugPrint('RESET PASSWORD STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('RESET PASSWORD API ERROR: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // COMMON AUTHENTICATED REQUEST + AUTOMATIC TOKEN REFRESH
  // ---------------------------------------------------------------------------

  Future<http.Response> _authorizedRequest({
    required String method,
    required Uri uri,
    required String accessToken,
    Map<String, String>? headers,
    String? body,
  }) async {
    final requestHeaders = <String, String>{
      ..._acceptHeaders,
      if (headers != null) ...headers,
    };

    // Prefer the latest saved access token. A different request may have
    // refreshed/rotated tokens since this API method received accessToken.
    var tokenToUse = accessToken;
    final storedToken = await _tokenStorage.getAccessToken();
    if (storedToken != null && storedToken.isNotEmpty) {
      tokenToUse = storedToken;
    }

    Future<http.Response> send(String token) {
      final outgoingHeaders = <String, String>{
        ...requestHeaders,
        'Authorization': 'Bearer $token',
      };

      switch (method.toUpperCase()) {
        case 'GET':
          return http.get(uri, headers: outgoingHeaders);
        case 'POST':
          return http.post(uri, headers: outgoingHeaders, body: body);
        case 'PATCH':
          return http.patch(uri, headers: outgoingHeaders, body: body);
        case 'DELETE':
          return http.delete(uri, headers: outgoingHeaders, body: body);
        default:
          throw ArgumentError('Unsupported HTTP method: $method');
      }
    }

    var response = await send(tokenToUse);
    if (response.statusCode != 401) return response;

    // If another request already rotated the token, retry using that token
    // before starting another refresh.
    final latestToken = await _tokenStorage.getAccessToken();
    if (latestToken != null &&
        latestToken.isNotEmpty &&
        latestToken != tokenToUse) {
      response = await send(latestToken);
      if (response.statusCode != 401) return response;
    }

    final refreshedToken = await _refreshAccessToken();
    if (refreshedToken == null) {
      // Keep the original HTTP response so the caller can handle the 401.
      return response;
    }

    // Retry the original request once only. URI, method, body and conversation
    // ID remain unchanged, so refreshing a token does not create a new chat.
    return send(refreshedToken);
  }

  Future<String?> _refreshAccessToken() {
    final pending = _refreshFuture;
    if (pending != null) return pending;

    final operation = _performRefresh();
    _refreshFuture = operation;

    return operation.whenComplete(() {
      if (identical(_refreshFuture, operation)) {
        _refreshFuture = null;
      }
    });
  }

  Future<String?> _performRefresh() async {
    final oldRefreshToken = await _tokenStorage.getRefreshToken();
    if (oldRefreshToken == null || oldRefreshToken.trim().isEmpty) {
      debugPrint('TOKEN REFRESH SKIPPED: no refresh token stored');
      return null;
    }

    try {
      final result = await refreshToken(refreshToken: oldRefreshToken);
      final statusCode = result['statusCode'] as int? ?? 0;
      final dynamic data = result['data'];

      if (statusCode < 200 || statusCode >= 300 || data is! Map) {
        debugPrint('TOKEN REFRESH FAILED: HTTP $statusCode');
        return null;
      }

      final newAccessToken = data['accessToken']?.toString() ?? '';
      final newRefreshToken = data['refreshToken']?.toString() ?? '';

      if (newAccessToken.isEmpty || newRefreshToken.isEmpty) {
        debugPrint('TOKEN REFRESH FAILED: token fields missing');
        return null;
      }

      await _tokenStorage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      debugPrint('TOKEN REFRESH SUCCESS');
      return newAccessToken;
    } catch (e) {
      debugPrint('TOKEN REFRESH ERROR: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // CURRENT USER + DASHBOARD
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> getCurrentUser({
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'GET',
      uri: Uri.parse('$baseUrl/api/auth/me'),
      accessToken: accessToken,
    );
    debugPrint('CURRENT USER STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> getDashboard({
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'GET',
      uri: Uri.parse('$baseUrl/api/dashboard'),
      accessToken: accessToken,
    );
    debugPrint('DASHBOARD STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> analyzeGoal({
    required String goalId,
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'POST',
      uri: Uri.parse('$baseUrl/api/goals/$goalId/analyze'),
      accessToken: accessToken,
    );
    debugPrint('GOAL ANALYSIS STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  // ---------------------------------------------------------------------------
  // AI CONVERSATIONS
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> createConversation({
    required String title,
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'POST',
      uri: Uri.parse('$baseUrl/api/ai/conversations'),
      accessToken: accessToken,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'title': title}),
    );
    debugPrint('CREATE CONVERSATION STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> getConversations({
    required String accessToken,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      final response = await _authorizedRequest(
        method: 'GET',
        uri: Uri.parse('$baseUrl/api/ai/conversations'),
        accessToken: accessToken,
      );

      stopwatch.stop();
      debugPrint('GET CONVERSATIONS STATUS: ${response.statusCode}');
      debugPrint(
        'GET CONVERSATIONS API TIME: ${stopwatch.elapsedMilliseconds} ms',
      );

      return _parseResponse(response);
    } catch (e) {
      stopwatch.stop();
      debugPrint(
        'GET CONVERSATIONS FAILED AFTER '
        '${stopwatch.elapsedMilliseconds} ms: $e',
      );
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getConversation({
    required String conversationId,
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'GET',
      uri: Uri.parse('$baseUrl/api/ai/conversations/$conversationId'),
      accessToken: accessToken,
    );
    debugPrint('GET CONVERSATION STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> getConversationMessages({
    required String conversationId,
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'GET',
      uri: Uri.parse('$baseUrl/api/ai/conversations/$conversationId/messages'),
      accessToken: accessToken,
    );
    debugPrint('GET MESSAGES STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> sendAIMessage({
    required String conversationId,
    required String message,
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'POST',
      uri: Uri.parse('$baseUrl/api/ai/conversations/$conversationId/messages'),
      accessToken: accessToken,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'message': message}),
    );
    debugPrint('SEND AI MESSAGE STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> deleteConversation({
    required String conversationId,
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'DELETE',
      uri: Uri.parse('$baseUrl/api/ai/conversations/$conversationId'),
      accessToken: accessToken,
    );
    debugPrint('DELETE CONVERSATION STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  // ---------------------------------------------------------------------------
  // NOTIFICATIONS
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> getNotifications({
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'GET',
      uri: Uri.parse('$baseUrl/api/notifications'),
      accessToken: accessToken,
    );
    debugPrint('GET NOTIFICATIONS STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> getUnreadNotificationCount({
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'GET',
      uri: Uri.parse('$baseUrl/api/notifications/unread-count'),
      accessToken: accessToken,
    );
    debugPrint('UNREAD NOTIFICATION COUNT STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> markNotificationAsRead({
    required String notificationId,
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'PATCH',
      uri: Uri.parse('$baseUrl/api/notifications/$notificationId/read'),
      accessToken: accessToken,
    );
    debugPrint('MARK NOTIFICATION AS READ STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  // ---------------------------------------------------------------------------
  // SETTINGS
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> getSettings({
    required String accessToken,
  }) async {
    final response = await _authorizedRequest(
      method: 'GET',
      uri: Uri.parse('$baseUrl/api/settings'),
      accessToken: accessToken,
    );
    debugPrint('GET SETTINGS STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> updateSettingsPreferences({
    required String accessToken,
    String? language,
    String? themeMode,
    bool? notificationsEnabled,
  }) async {
    final body = <String, dynamic>{};
    if (language != null) body['language'] = language;
    if (themeMode != null) body['themeMode'] = themeMode;
    if (notificationsEnabled != null) {
      body['notificationsEnabled'] = notificationsEnabled;
    }

    if (body.isEmpty) {
      throw ArgumentError('At least one preference must be provided.');
    }

    final response = await _authorizedRequest(
      method: 'PATCH',
      uri: Uri.parse('$baseUrl/api/settings/preferences'),
      accessToken: accessToken,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    debugPrint('UPDATE SETTINGS STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  // ---------------------------------------------------------------------------
  // TOKEN REFRESH (public endpoint; must not call _authorizedRequest)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> refreshToken({
    required String refreshToken,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/refresh'),
        headers: _jsonHeaders,
        body: jsonEncode({'refresh_token': refreshToken}),
      );
      // Do not log the response body: it may contain new tokens.
      debugPrint('REFRESH STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('REFRESH TOKEN API ERROR: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // LOGOUT (public endpoint)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> logout({required String refreshToken}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/logout'),
        headers: _jsonHeaders,
        body: jsonEncode({'refresh_token': refreshToken}),
      );
      debugPrint('LOGOUT STATUS: ${response.statusCode}');
      return _parseResponse(response);
    } catch (e) {
      debugPrint('LOGOUT API ERROR: $e');
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // RESPONSE PARSER
  // ---------------------------------------------------------------------------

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

      if (decoded is List) {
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
