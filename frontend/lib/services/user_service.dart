import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import '../models/user_model.dart';

class UserService {
  Future<UserModel> getProfile(String token) async {
    final res = await http.get(
      Uri.parse("${ApiService.baseUrl}/users/profile"),
      headers: ApiService.headers(token: token),
    );
    return UserModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> updateProfile(
      String token, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse("${ApiService.baseUrl}/users/profile"),
      headers: ApiService.headers(token: token),
      body: jsonEncode(data),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<UserModel>> getAllUsers(String token) async {
    final res = await http.get(
      Uri.parse("${ApiService.baseUrl}/users"),
      headers: ApiService.headers(token: token),
    );
    final List data = jsonDecode(res.body) as List;
    return data.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<UserModel> getUserById(String token, String id) async {
    final res = await http.get(
      Uri.parse("${ApiService.baseUrl}/users/$id"),
      headers: ApiService.headers(token: token),
    );
    return UserModel.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}
