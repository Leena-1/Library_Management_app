import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import '../models/issue_model.dart';

class IssueService {
  // Issue a book (user)
  Future<Map<String, dynamic>> issueBook(String token, String bookId) async {
    final res = await http.post(
      Uri.parse("${ApiService.baseUrl}/issues"),
      headers: ApiService.headers(token: token),
      body: jsonEncode({"bookId": bookId}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // User sends a return REQUEST — does NOT immediately mark as returned
  Future<Map<String, dynamic>> requestReturn(
      String token, String issueId) async {
    final res = await http.put(
      Uri.parse("${ApiService.baseUrl}/issues/request-return"),
      headers: ApiService.headers(token: token),
      body: jsonEncode({"issueId": issueId}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // Admin accepts the return — marks as returned and credits book copy
  Future<Map<String, dynamic>> acceptReturn(
      String token, String issueId) async {
    final res = await http.put(
      Uri.parse("${ApiService.baseUrl}/issues/accept-return"),
      headers: ApiService.headers(token: token),
      body: jsonEncode({"issueId": issueId}),
    );
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // User sees only their own issues
  Future<List<IssueRecord>> getMyIssues(String token) async {
    final res = await http.get(
      Uri.parse("${ApiService.baseUrl}/issues/my"),
      headers: ApiService.headers(token: token),
    );
    final List data = jsonDecode(res.body) as List;
    return data
        .map((e) => IssueRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Admin: all issues
  Future<List<IssueRecord>> getAllIssues(String token) async {
    final res = await http.get(
      Uri.parse("${ApiService.baseUrl}/issues/all"),
      headers: ApiService.headers(token: token),
    );
    final List data = jsonDecode(res.body) as List;
    return data
        .map((e) => IssueRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Admin: specific user's issues
  Future<List<IssueRecord>> getUserIssues(
      String token, String userId) async {
    final res = await http.get(
      Uri.parse("${ApiService.baseUrl}/issues/user/$userId"),
      headers: ApiService.headers(token: token),
    );
    final List data = jsonDecode(res.body) as List;
    return data
        .map((e) => IssueRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
