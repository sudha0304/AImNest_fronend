import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // ============================================================
  // SAVE TOKENS
  // ============================================================

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken.trim());

    await _storage.write(key: _refreshTokenKey, value: refreshToken.trim());
  }

  // ============================================================
  // SAVE USER DATA
  // ============================================================

  Future<void> saveUserData({
    required String userName,
    required String userEmail,
  }) async {
    await _storage.write(key: _userNameKey, value: userName.trim());

    await _storage.write(key: _userEmailKey, value: userEmail.trim());
  }

  // ============================================================
  // GET ACCESS TOKEN
  // ============================================================

  Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  // ============================================================
  // GET REFRESH TOKEN
  // ============================================================

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  // ============================================================
  // GET USER NAME
  // ============================================================

  Future<String?> getUserName() async {
    return await _storage.read(key: _userNameKey);
  }

  // ============================================================
  // GET USER EMAIL
  // ============================================================

  Future<String?> getUserEmail() async {
    return await _storage.read(key: _userEmailKey);
  }

  // ============================================================
  // CLEAR EVERYTHING
  // ============================================================

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);

    await _storage.delete(key: _refreshTokenKey);

    await _storage.delete(key: _userNameKey);

    await _storage.delete(key: _userEmailKey);
  }
}
