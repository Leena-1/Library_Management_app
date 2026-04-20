import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import '../models/user_model.dart';

class AuthService {
  static const _tokenKey  = 'auth_token';
  static const _userKey   = 'auth_user';

  Future<Map<String, dynamic>> login(String email, String password, String role) async {
    final res = await http.post(
      Uri.parse("${ApiService.baseUrl}/auth/login"),
      headers: ApiService.headers(),
      body: jsonEncode({"email": email, "password": password, "role": role}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String phone, String password, String role) async {
    final res = await http.post(
      Uri.parse("${ApiService.baseUrl}/auth/register"),
      headers: ApiService.headers(),
      body: jsonEncode({
        "name": name, "email": email, "phone": phone,
        "password": password, "role": role,
      }),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, user.token);
    await prefs.setString(_userKey,  jsonEncode(user.toJson()..['token'] = user.token));
  }

  Future<UserModel?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getString(_userKey);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
