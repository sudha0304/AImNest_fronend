import '../models/goal_analysis_model.dart';
import 'api/api_client.dart';

class GoalService {
  final ApiClient _apiClient;

  GoalService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  // ============================================================
  // COMMON RESPONSE HANDLING
  // ============================================================

  void _checkResponse(
    Map<String, dynamic> response, {
    required String defaultMessage,
  }) {
    final statusCode = response['statusCode'] as int? ?? 500;

    if (statusCode < 200 || statusCode >= 300) {
      final data = response['data'];
      var message = defaultMessage;

      if (data is Map) {
        final detail = data['detail'];
        final serverMessage = data['message'];

        if (detail != null) {
          message = detail.toString();
        } else if (serverMessage != null) {
          message = serverMessage.toString();
        }
      }

      throw Exception(message);
    }
  }

  Map<String, dynamic> _extractMap(
    Map<String, dynamic> response, {
    required String defaultMessage,
  }) {
    _checkResponse(response, defaultMessage: defaultMessage);

    final data = response['data'];

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    throw Exception('Invalid response format from server');
  }

  // ============================================================
  // GET ALL GOALS
  // ============================================================

  Future<List<Map<String, dynamic>>> getGoals({
    required String accessToken,
  }) async {
    final response = await _apiClient.getGoals(accessToken: accessToken);

    _checkResponse(response, defaultMessage: 'Failed to load goals');

    final data = response['data'];

    if (data is! List) {
      throw Exception('Invalid goals list response from server');
    }

    return data.map<Map<String, dynamic>>((item) {
      if (item is! Map) {
        throw Exception('Invalid goal item received from server');
      }

      return Map<String, dynamic>.from(item);
    }).toList();
  }

  // ============================================================
  // GET SINGLE GOAL
  // ============================================================

  Future<Map<String, dynamic>> getGoal({
    required String goalId,
    required String accessToken,
  }) async {
    final response = await _apiClient.getGoal(
      goalId: goalId,
      accessToken: accessToken,
    );

    return _extractMap(response, defaultMessage: 'Failed to load goal');
  }

  // ============================================================
  // CREATE GOAL
  // ============================================================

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
    final response = await _apiClient.createGoal(
      accessToken: accessToken,
      title: title,
      description: description,
      category: category,
      priority: priority,
      deadline: deadline,
      status: status,
      progress: progress,
      completed: completed,
    );

    return _extractMap(response, defaultMessage: 'Failed to create goal');
  }

  // ============================================================
  // UPDATE GOAL
  // ============================================================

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
    final response = await _apiClient.updateGoal(
      goalId: goalId,
      accessToken: accessToken,
      title: title,
      description: description,
      category: category,
      priority: priority,
      deadline: deadline,
      status: status,
      progress: progress,
      completed: completed,
    );

    return _extractMap(response, defaultMessage: 'Failed to update goal');
  }

  // ============================================================
  // DELETE GOAL
  // ============================================================

  Future<void> deleteGoal({
    required String goalId,
    required String accessToken,
  }) async {
    final response = await _apiClient.deleteGoal(
      goalId: goalId,
      accessToken: accessToken,
    );

    _checkResponse(response, defaultMessage: 'Failed to delete goal');
  }

  // ============================================================
  // ANALYZE GOAL WITH AI
  // ============================================================

  Future<GoalAnalysis> analyzeGoal({
    required String goalId,
    required String accessToken,
  }) async {
    final response = await _apiClient.analyzeGoal(
      goalId: goalId,
      accessToken: accessToken,
    );

    final data = _extractMap(
      response,
      defaultMessage: 'Failed to analyze goal',
    );

    return GoalAnalysis.fromJson(data);
  }
}
