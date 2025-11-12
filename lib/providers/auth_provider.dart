import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    final user = await _authService.login(username, password);
    _user = user;
    _isLoading = false;
    notifyListeners();
    return user != null;
  }

  Future<bool> signUp(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    final user = await _authService.signUp(username, password);
    _user = user;
    _isLoading = false;
    notifyListeners();
    return user != null;
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> tryAutoLogin() async {
    final userId = await _authService.getCurrentUserId();
    if (userId != null) {
      // Could implement user retrieval here if needed
      _user = User(id: userId, username: '', password: '');
    }
    notifyListeners();
  }
}




