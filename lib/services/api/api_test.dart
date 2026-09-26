import 'package:flutter/foundation.dart';

import 'api_client.dart';

Future<void> testApiConnection() async {
  try {
    final response = await ApiClient().healthCheck();

    debugPrint('API STATUS: ${response.statusCode}');
    debugPrint('API BODY: ${response.body}');
  } catch (e) {
    debugPrint('API ERROR: $e');
  }
}
