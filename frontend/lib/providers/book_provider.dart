import 'package:flutter/material.dart';
import '../services/book_service.dart';
import '../models/book_model.dart';

class BookProvider extends ChangeNotifier {
  final BookService _svc = BookService();
  List<Book> _books = [];
  bool _loading = false;
  String? _error;
  String _search = '';

  List<Book> get books {
    if (_search.isEmpty) return _books;
    final q = _search.toLowerCase();
    return _books.where((b) =>
      b.title.toLowerCase().contains(q) ||
      b.author.toLowerCase().contains(q) ||
      b.category.toLowerCase().contains(q)).toList();
  }

  bool    get isLoading => _loading;
  String? get error     => _error;

  void setSearch(String q) { _search = q; notifyListeners(); }

  Future<void> fetchBooks(String token) async {
    _loading = true; _error = null; notifyListeners();
    try {
      _books = await _svc.getBooks(token);
    } catch (_) {
      _error = 'Failed to load books';
    }
    _loading = false; notifyListeners();
  }

  Future<bool> addBook(String token, Map<String, dynamic> data) async {
    try {
      final b = await _svc.addBook(token, data);
      _books.insert(0, b); notifyListeners(); return true;
    } catch (_) { return false; }
  }

  Future<bool> updateBook(String token, String id, Map<String, dynamic> data) async {
    try {
      final b = await _svc.updateBook(token, id, data);
      final i = _books.indexWhere((x) => x.id == id);
      if (i != -1) _books[i] = b;
      notifyListeners(); return true;
    } catch (_) { return false; }
  }

  Future<bool> deleteBook(String token, String id) async {
    try {
      await _svc.deleteBook(token, id);
      _books.removeWhere((b) => b.id == id);
      notifyListeners(); return true;
    } catch (_) { return false; }
  }
}
