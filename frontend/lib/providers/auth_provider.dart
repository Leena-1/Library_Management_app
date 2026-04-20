import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _svc = AuthService();

  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user      => _user;
  bool       get isLoading => _loading;
  String?    get error     => _error;
  bool       get isAuth    => _user != null;
  String     get token     => _user?.token ?? '';
  bool       get isAdmin   => _user?.role == 'admin';

  Future<void> init() async {
    _user = await _svc.getSavedUser();
    notifyListeners();
  }

  Future<bool> login(String email, String password, String role) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await _svc.login(email, password, role);
      if (res['token'] != null) {
        _user = UserModel.fromJson(res);
        await _svc.saveUser(_user!);
        _loading = false; notifyListeners(); return true;
      }
      _error = (res['message'] ?? 'Login failed') as String;
    } catch (_) {
      _error = 'Connection error. Is the server running?';
    }
    _loading = false; notifyListeners(); return false;
  }

  Future<bool> register(
      String name, String email, String phone, String password, String role) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await _svc.register(name, email, phone, password, role);
      if (res['token'] != null) {
        _user = UserModel.fromJson(res);
        await _svc.saveUser(_user!);
        _loading = false; notifyListeners(); return true;
      }
      _error = (res['message'] ?? 'Registration failed') as String;
    } catch (_) {
      _error = 'Connection error. Is the server running?';
    }
    _loading = false; notifyListeners(); return false;
  }

  void updateLocalUser(UserModel updated) {
    _user = updated;
    _svc.saveUser(updated);
    notifyListeners();
  }

  Future<void> logout() async {
    await _svc.logout();
    _user = null;
    notifyListeners();
  }
}
