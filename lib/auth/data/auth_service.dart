import 'dart:convert' show jsonEncode, jsonDecode;
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:vidivu_app/auth/data/token_service.dart';
import 'package:vidivu_app/auth/domain/user_model.dart';
import 'package:vidivu_app/constant/api_url.dart';

class AuthService {
  Future<User?> registerUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
  }) async {
    final url = Uri.parse('${api_url.baseUrl}/api/auth/register');
    final response = await post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "email": email,
        "password": password,
        "firstName": firstName,
        "lastName": lastName,
        "role": role,
      }),
    );
        if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      await TokenService.saveToken(token);
      return User.fromJson(data['user']);
    } else {
      throw Exception('Registration failed: ${response.body}');
    }
  }

Future<User?> loginUser(String email, String password) async {
  final url = Uri.parse('${api_url.baseUrl}/api/auth/login');
  print("Sending POST to: $url");

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'password': password}),
  );

  print("Response Code: ${response.statusCode}");
  print("Response Body: ${response.body}");

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final token = data['token'];

    await TokenService.saveToken(token);
    print("Token saved successfully.");

    return User.fromJson(data['user']);
  } else {
    throw Exception('Login failed: ${response.body}');
  }
}

}