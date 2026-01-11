import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../constant/api_url.dart';
import '../../auth/data/token_service.dart';

class UserService {
  static const String baseUrl = ApiUrl.baseUrl;

  static Future<String?> getCurrentUserRollNumber() async {
    try {
      final token = await TokenService.getToken();
      if (token == null) return null;

      // Decode token to get user ID
      final parts = token.split('.');
      if (parts.length != 3) return null;
      
      String payload = parts[1];
      final pad = payload.length % 4;
      if (pad > 0) {
        payload += List.filled(4 - pad, '=').join();
      }
      
      final decoded = utf8.decode(base64Url.decode(payload));
      final Map<String, dynamic> payloadMap = json.decode(decoded);
      final userId = payloadMap['id'];
      
      if (userId == null) return null;

      // Get student data using user ID
      final response = await http.get(
        Uri.parse('$baseUrl/students/user/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['registration_no'];
      }
      
      return null;
    } catch (e) {
      print('Error getting roll number: $e');
      return null;
    }
  }
}