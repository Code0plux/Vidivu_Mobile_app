
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TokenService {
  static const _tokenKey = 'jwt_token';
  static const _userKey = 'user_data';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userData));
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return jsonDecode(userData);
    }
    return null;
  }

  static Future<String?> getUserRole() async {
    final userData = await getUserData();
    return userData?['role'];
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);

    if (token == null || token.isEmpty) {
      return false;
    }

    // Check expiry using a lightweight local decoder (no external package required)
    bool isExpired = _isTokenExpired(token);
    return !isExpired;
  }

  static bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      String payload = parts[1];

      if (payload.isEmpty) return true;

      // Add padding if necessary
      final pad = payload.length % 4;
      if (pad > 0) {
        payload += List.filled(4 - pad, '=').join();
      }

      final decoded = utf8.decode(base64Url.decode(payload));
      final Map<String, dynamic> payloadMap = json.decode(decoded);

      if (!payloadMap.containsKey('exp')) return false;

      final expValue = payloadMap['exp'];
      final exp = expValue is int ? expValue : int.tryParse(expValue.toString()) ?? 0;

      final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isAfter(expiryDate);
    } catch (_) {
      // If anything goes wrong decoding, treat token as expired
      return true;
    }
  }
}
