
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TokenService {
  static const _tokenKey = 'jwt_token';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    print("🔍 Checking token validity: $token");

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
