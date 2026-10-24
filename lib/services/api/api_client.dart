import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import '../auth/token_storage.dart';

class ApiClient {
  static const String baseUrl = 'http://192.168.1.10:8000';

  final TokenStorage _tokenStorage = TokenStorage();

  Future<String?>? _refreshFuture;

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

  // DASHBOARD API

  // GET /api/dashboard

  // ============================================================

  Future<Map<String, dynamic>> getDashboard({
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/dashboard');

    debugPrint('DASHBOARD URL: $uri');

    try {
      final response = await http.get(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('DASHBOARD STATUS: ${response.statusCode}');

      debugPrint('DASHBOARD BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('DASHBOARD API ERROR: $e');

      rethrow;
    }
  }

  // ============================================================
  // GOALS CRUD
  // ============================================================

  Future<Map<String, dynamic>> getGoals({required String accessToken}) async {
    final uri = Uri.parse('$baseUrl/api/goals');
    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
    debugPrint('GET GOALS STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> getGoal({
    required String goalId,
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/goals/$goalId');
    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
    debugPrint('GET GOAL STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> createGoal({
    required String accessToken,
    required String title,
    required String description,
    required String category,
    required String priority,
    required String deadline,
    String status = 'active',
    int progress = 0,
    bool completed = false,
  }) async {
    final uri = Uri.parse('$baseUrl/api/goals');
    final response = await _postWithTokenRetry(
      uri: uri,
      accessToken: accessToken,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'deadline': deadline,
        'status': status,
        'progress': progress,
        'completed': completed,
      }),
    );
    debugPrint('CREATE GOAL STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> updateGoal({
    required String goalId,
    required String accessToken,
    String? title,
    String? description,
    String? category,
    String? priority,
    String? deadline,
    String? status,
    int? progress,
    bool? completed,
  }) async {
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (category != null) body['category'] = category;
    if (priority != null) body['priority'] = priority;
    if (deadline != null) body['deadline'] = deadline;
    if (status != null) body['status'] = status;
    if (progress != null) body['progress'] = progress;
    if (completed != null) body['completed'] = completed;

    if (body.isEmpty) {
      throw ArgumentError('At least one goal field must be provided.');
    }

    final uri = Uri.parse('$baseUrl/api/goals/$goalId');
    final response = await http.patch(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode(body),
    );
    debugPrint('UPDATE GOAL STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> deleteGoal({
    required String goalId,
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/goals/$goalId');
    final response = await http.delete(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
    debugPrint('DELETE GOAL STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  // ============================================================

  // GOAL AI ANALYSIS

  // ============================================================

  Future<Map<String, dynamic>> analyzeGoal({
    required String goalId,

    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/goals/$goalId/analyze');

    debugPrint('GOAL ANALYSIS URL: $uri');

    try {
      final response = await http.post(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('GOAL ANALYSIS STATUS: ${response.statusCode}');

      debugPrint('GOAL ANALYSIS BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('GOAL ANALYSIS API ERROR: $e');

      rethrow;
    }
  }

  Future<Map<String, dynamic>> getGoalAnalysis({
    required String goalId,
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/goals/$goalId/analysis');
    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );
    debugPrint('GET GOAL ANALYSIS STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  // Generate and persist goal roadmap tasks using the existing backend API.
  Future<Map<String, dynamic>> generateGoalTickets({
    required String goalId,
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/goals/$goalId/generate-tickets');
    final response = await _postWithTokenRetry(
      uri: uri,
      accessToken: accessToken,
      headers: const {'Accept': 'application/json'},
      body: '',
    );
    debugPrint('GENERATE GOAL TICKETS STATUS: ${response.statusCode}');
    return _parseResponse(response);
  }

  // ============================================================
  // TICKETS API
  // ============================================================

  /// Fetch tickets belonging to the authenticated user.
  Future<Map<String, dynamic>> getTickets({required String accessToken}) async {
    final uri = Uri.parse('$baseUrl/api/tickets');

    final response = await _requestWithTokenRetry(
      uri: uri,
      accessToken: accessToken,
      method: 'GET',
      headers: const {'Accept': 'application/json'},
    );

    debugPrint('GET TICKETS STATUS: ${response.statusCode}');
    debugPrint('GET TICKETS BODY: ${response.body}');

    return _parseResponse(response);
  }

  /// Fetch one ticket by its backend ID.
  Future<Map<String, dynamic>> getTicket({
    required String ticketId,
    required String accessToken,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/tickets/${Uri.encodeComponent(ticketId)}',
    );

    final response = await _requestWithTokenRetry(
      uri: uri,
      accessToken: accessToken,
      method: 'GET',
      headers: const {'Accept': 'application/json'},
    );

    debugPrint('GET TICKET STATUS: ${response.statusCode}');
    debugPrint('GET TICKET BODY: ${response.body}');

    return _parseResponse(response);
  }

  /// Update supported fields on a ticket.
  Future<Map<String, dynamic>> updateTicket({
    required String ticketId,
    required String accessToken,
    String? title,
    String? description,
    String? category,
    String? difficulty,
    String? priority,
    String? status,
    int? progress,
  }) async {
    final body = <String, dynamic>{};

    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (category != null) body['category'] = category;
    if (difficulty != null) body['difficulty'] = difficulty;
    if (priority != null) body['priority'] = priority;
    if (status != null) body['status'] = status;
    if (progress != null) body['progress'] = progress;

    if (body.isEmpty) {
      throw ArgumentError('At least one ticket field must be provided.');
    }

    if (progress != null && (progress < 0 || progress > 100)) {
      throw ArgumentError.value(
        progress,
        'progress',
        'Progress must be between 0 and 100.',
      );
    }

    final uri = Uri.parse(
      '$baseUrl/api/tickets/${Uri.encodeComponent(ticketId)}',
    );

    final response = await _requestWithTokenRetry(
      uri: uri,
      accessToken: accessToken,
      method: 'PATCH',
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    );

    debugPrint('UPDATE TICKET STATUS: ${response.statusCode}');
    debugPrint('UPDATE TICKET BODY: ${response.body}');

    return _parseResponse(response);
  }

  // ============================================================

  // AUTOMATIC ACCESS TOKEN REFRESH

  // ============================================================

  Future<String?> _refreshAccessToken() {
    final pending = _refreshFuture;

    if (pending != null) return pending;

    final refreshOperation = _performRefresh();

    _refreshFuture = refreshOperation;

    return refreshOperation.whenComplete(() {
      if (identical(_refreshFuture, refreshOperation)) {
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
        debugPrint(
          'TOKEN REFRESH FAILED: response did not contain both tokens',
        );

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

  Future<http.Response> _postWithTokenRetry({
    required Uri uri,

    required String accessToken,

    required Map<String, String> headers,

    required String body,
  }) async {
    var tokenToUse = accessToken;

    // Prefer the newest token saved by another request, if there is one.

    final storedAccessToken = await _tokenStorage.getAccessToken();

    if (storedAccessToken != null && storedAccessToken.isNotEmpty) {
      tokenToUse = storedAccessToken;
    }

    Future<http.Response> send(String token) {
      return http.post(
        uri,

        headers: {...headers, 'Authorization': 'Bearer $token'},

        body: body,
      );
    }

    var response = await send(tokenToUse);

    if (response.statusCode != 401) return response;

    // If another request rotated the token after our first read, try it first.

    final latestAccessToken = await _tokenStorage.getAccessToken();

    if (latestAccessToken != null &&
        latestAccessToken.isNotEmpty &&
        latestAccessToken != tokenToUse) {
      response = await send(latestAccessToken);

      if (response.statusCode != 401) return response;
    }

    final refreshedAccessToken = await _refreshAccessToken();

    if (refreshedAccessToken == null) return response;

    // Retry the original request only once after a successful refresh.

    return send(refreshedAccessToken);
  }

  /// Authenticated GET/PATCH requests with one token-refresh retry.
  Future<http.Response> _requestWithTokenRetry({
    required Uri uri,
    required String accessToken,
    required String method,
    required Map<String, String> headers,
    String? body,
  }) async {
    var tokenToUse = accessToken;

    // Prefer the latest token if another request has already refreshed it.
    final storedAccessToken = await _tokenStorage.getAccessToken();
    if (storedAccessToken != null && storedAccessToken.isNotEmpty) {
      tokenToUse = storedAccessToken;
    }

    Future<http.Response> send(String token) {
      final requestHeaders = <String, String>{
        ...headers,
        'Authorization': 'Bearer $token',
      };

      switch (method.toUpperCase()) {
        case 'GET':
          return http.get(uri, headers: requestHeaders);
        case 'PATCH':
          return http.patch(uri, headers: requestHeaders, body: body);
        default:
          throw UnsupportedError('Unsupported HTTP method: $method');
      }
    }

    var response = await send(tokenToUse);
    if (response.statusCode != 401) return response;

    // If another request refreshed the token meanwhile, try that token first.
    final latestAccessToken = await _tokenStorage.getAccessToken();
    if (latestAccessToken != null &&
        latestAccessToken.isNotEmpty &&
        latestAccessToken != tokenToUse) {
      response = await send(latestAccessToken);
      if (response.statusCode != 401) return response;
    }

    final refreshedAccessToken = await _refreshAccessToken();
    if (refreshedAccessToken == null) return response;

    return send(refreshedAccessToken);
  }

  // ============================================================

  // AI - CREATE CONVERSATION

  // ============================================================

  Future<Map<String, dynamic>> createConversation({
    required String title,

    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/ai/conversations');

    debugPrint('CREATE CONVERSATION URL: $uri');

    debugPrint('CREATE CONVERSATION TITLE: $title');

    try {
      final response = await _postWithTokenRetry(
        uri: uri,

        accessToken: accessToken,

        headers: {
          'Content-Type': 'application/json',

          'Accept': 'application/json',
        },

        body: jsonEncode({'title': title}),
      );

      debugPrint('CREATE CONVERSATION STATUS: ${response.statusCode}');

      debugPrint('CREATE CONVERSATION BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('CREATE CONVERSATION ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // AI - GET CONVERSATIONS

  // ============================================================

  Future<Map<String, dynamic>> getConversations({
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/ai/conversations');

    debugPrint('GET CONVERSATIONS URL: $uri');

    try {
      final response = await http.get(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('GET CONVERSATIONS STATUS: ${response.statusCode}');

      debugPrint('GET CONVERSATIONS BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('GET CONVERSATIONS ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // AI - GET SINGLE CONVERSATION

  // ============================================================

  Future<Map<String, dynamic>> getConversation({
    required String conversationId,

    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/ai/conversations/$conversationId');

    debugPrint('GET CONVERSATION URL: $uri');

    try {
      final response = await http.get(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('GET CONVERSATION STATUS: ${response.statusCode}');

      debugPrint('GET CONVERSATION BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('GET CONVERSATION ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // AI - GET CONVERSATION MESSAGES

  // ============================================================

  Future<Map<String, dynamic>> getConversationMessages({
    required String conversationId,

    required String accessToken,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/ai/conversations/$conversationId/messages',
    );

    debugPrint('GET MESSAGES URL: $uri');

    try {
      final response = await http.get(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('GET MESSAGES STATUS: ${response.statusCode}');

      debugPrint('GET MESSAGES BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('GET MESSAGES ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // AI - SEND MESSAGE

  // ============================================================

  Future<Map<String, dynamic>> sendAIMessage({
    required String conversationId,

    required String message,

    required String accessToken,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/ai/conversations/$conversationId/messages',
    );

    debugPrint('SEND AI MESSAGE URL: $uri');

    debugPrint('SEND AI MESSAGE: $message');

    try {
      final response = await _postWithTokenRetry(
        uri: uri,

        accessToken: accessToken,

        headers: {
          'Content-Type': 'application/json',

          'Accept': 'application/json',
        },

        body: jsonEncode({'message': message}),
      );

      debugPrint('SEND AI MESSAGE STATUS: ${response.statusCode}');

      debugPrint('SEND AI MESSAGE BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('SEND AI MESSAGE ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // AI - DELETE CONVERSATION

  // ============================================================

  Future<Map<String, dynamic>> deleteConversation({
    required String conversationId,

    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/ai/conversations/$conversationId');

    debugPrint('DELETE CONVERSATION URL: $uri');

    try {
      final response = await http.delete(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('DELETE CONVERSATION STATUS: ${response.statusCode}');

      debugPrint('DELETE CONVERSATION BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('DELETE CONVERSATION ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // NOTIFICATIONS API

  // ============================================================

  // GET /api/notifications

  Future<Map<String, dynamic>> getNotifications({
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/notifications');

    debugPrint('GET NOTIFICATIONS URL: $uri');

    try {
      final response = await http.get(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('GET NOTIFICATIONS STATUS: ${response.statusCode}');

      debugPrint('GET NOTIFICATIONS BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('GET NOTIFICATIONS ERROR: $e');

      rethrow;
    }
  }

  // GET /api/notifications/unread-count

  Future<Map<String, dynamic>> getUnreadNotificationCount({
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/notifications/unread-count');

    debugPrint('GET UNREAD NOTIFICATION COUNT URL: $uri');

    try {
      final response = await http.get(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('UNREAD NOTIFICATION COUNT STATUS: ${response.statusCode}');

      debugPrint('UNREAD NOTIFICATION COUNT BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('GET UNREAD NOTIFICATION COUNT ERROR: $e');

      rethrow;
    }
  }

  // PATCH /api/notifications/{notificationId}/read

  Future<Map<String, dynamic>> markNotificationAsRead({
    required String notificationId,

    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/notifications/$notificationId/read');

    debugPrint('MARK NOTIFICATION AS READ URL: $uri');

    try {
      final response = await http.patch(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('MARK NOTIFICATION AS READ STATUS: ${response.statusCode}');

      debugPrint('MARK NOTIFICATION AS READ BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('MARK NOTIFICATION AS READ ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // GET SETTINGS

  // GET /api/settings

  // ============================================================

  Future<Map<String, dynamic>> getSettings({
    required String accessToken,
  }) async {
    final uri = Uri.parse('$baseUrl/api/settings');

    debugPrint('GET SETTINGS URL: $uri');

    try {
      final response = await http.get(
        uri,

        headers: {
          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },
      );

      debugPrint('GET SETTINGS STATUS: ${response.statusCode}');

      debugPrint('GET SETTINGS BODY: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('GET SETTINGS API ERROR: $e');

      rethrow;
    }
  }

  // ============================================================

  // UPDATE SETTINGS PREFERENCES

  // PATCH /api/settings/preferences

  // ============================================================

  Future<Map<String, dynamic>> updateSettingsPreferences({
    required String accessToken,

    String? language,

    String? themeMode,

    bool? notificationsEnabled,
  }) async {
    final uri = Uri.parse('$baseUrl/api/settings/preferences');

    final Map<String, dynamic> requestBody = {};

    if (language != null) {
      requestBody['language'] = language;
    }

    if (themeMode != null) {
      requestBody['themeMode'] = themeMode;
    }

    if (notificationsEnabled != null) {
      requestBody['notificationsEnabled'] = notificationsEnabled;
    }

    if (requestBody.isEmpty) {
      throw ArgumentError('At least one preference must be provided.');
    }

    debugPrint('UPDATE SETTINGS URL: $uri');

    debugPrint('UPDATE SETTINGS BODY: $requestBody');

    try {
      final response = await http.patch(
        uri,

        headers: {
          'Content-Type': 'application/json',

          'Accept': 'application/json',

          'Authorization': 'Bearer $accessToken',
        },

        body: jsonEncode(requestBody),
      );

      debugPrint('UPDATE SETTINGS STATUS: ${response.statusCode}');

      debugPrint('UPDATE SETTINGS RESPONSE: ${response.body}');

      return _parseResponse(response);
    } catch (e) {
      debugPrint('UPDATE SETTINGS API ERROR: $e');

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
