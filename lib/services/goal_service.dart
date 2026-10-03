import '../models/goal_analysis_model.dart';
import 'api/api_client.dart';

class GoalService {
  final ApiClient _apiClient;

  GoalService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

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

    final int statusCode = response['statusCode'] as int? ?? 500;

    final dynamic rawData = response['data'];

    if (statusCode < 200 || statusCode >= 300) {
      String message = 'Failed to analyze goal';

      if (rawData is Map<String, dynamic>) {
        final detail = rawData['detail'];

        if (detail != null) {
          message = detail.toString();
        } else if (rawData['message'] != null) {
          message = rawData['message'].toString();
        }
      }

      throw Exception(message);
    }

    if (rawData is! Map<String, dynamic>) {
      throw Exception('Invalid goal analysis response from server');
    }

    return GoalAnalysis.fromJson(rawData);
  }
}
