import 'package:flutter/material.dart';

import '../services/api/api_client.dart';
import '../services/auth/token_storage.dart';

class ThemeController {
  ThemeController._();

  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(
    ThemeMode.light,
  );

  static final ApiClient _apiClient = ApiClient();
  static final TokenStorage _tokenStorage = TokenStorage();

  // Change theme immediately in the app.
  static void setDarkMode(bool enabled) {
    themeMode.value = enabled ? ThemeMode.dark : ThemeMode.light;
  }

  // Load saved theme preferences from the backend.
  static Future<void> loadPreferencesFromBackend() async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        debugPrint('No access token. Using default theme.');
        return;
      }

      final response = await _apiClient.getSettings(accessToken: accessToken);

      final statusCode = response['statusCode'];

      if (statusCode is! int || statusCode < 200 || statusCode >= 300) {
        debugPrint('Failed to load settings: $response');
        return;
      }

      final data = response['data'];

      if (data is! Map) {
        debugPrint('Invalid settings response.');
        return;
      }

      final savedTheme = data['themeMode'] ?? data['theme_mode'];

      switch (savedTheme) {
        case 'dark':
          themeMode.value = ThemeMode.dark;
          break;

        case 'light':
          themeMode.value = ThemeMode.light;
          break;

        case 'system':
          themeMode.value = ThemeMode.system;
          break;

        default:
          debugPrint('Unknown theme preference: $savedTheme');
      }
    } catch (e) {
      debugPrint('LOAD THEME PREFERENCES ERROR: $e');
    }
  }

  // Save the selected theme preference to the backend.
  static Future<bool> saveDarkModePreference(bool enabled) async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        debugPrint('Cannot save theme: access token unavailable.');
        return false;
      }

      final response = await _apiClient.updateSettingsPreferences(
        accessToken: accessToken,
        themeMode: enabled ? 'dark' : 'light',
      );

      final statusCode = response['statusCode'];

      if (statusCode is int && statusCode >= 200 && statusCode < 300) {
        debugPrint('Theme preference saved successfully.');
        return true;
      }

      debugPrint('FAILED TO SAVE THEME: $response');
      return false;
    } catch (e) {
      debugPrint('SAVE THEME PREFERENCES ERROR: $e');
      return false;
    }
  }
}
