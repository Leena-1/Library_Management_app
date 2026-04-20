import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import '../models/book_model.dart';

class BookService {
  Future<List<Book>> getBooks(String token) async {
    final res = await http.get(
      Uri.parse("${ApiService.baseUrl}/books"),
      headers: ApiService.headers(token: token),
    );
    final List data = jsonDecode(res.body) as List;
    return data.map((e) => Book.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Book> addBook(String token, Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse("${ApiService.baseUrl}/books"),
      headers: ApiService.headers(token: token),
      body: jsonEncode(data),
    );
    return Book.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<Book> updateBook(String token, String id, Map<String, dynamic> data) async {
    final res = await http.put(
      Uri.parse("${ApiService.baseUrl}/books/$id"),
      headers: ApiService.headers(token: token),
      body: jsonEncode(data),
    );
    return Book.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }

  Future<void> deleteBook(String token, String id) async {
    await http.delete(
      Uri.parse("${ApiService.baseUrl}/books/$id"),
      headers: ApiService.headers(token: token),
    );
  }
}
