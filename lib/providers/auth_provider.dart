import 'package:flutter/material.dart';
import '../data/models/user_model.dart';
import '../data/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool       _isLoading = false;
  String?    _errorMessage;

  UserModel? get user         => _user;
  bool       get isLoading    => _isLoading;
  String?    get errorMessage => _errorMessage;

  // ── Cek apakah sudah login (dari SharedPreferences) ─────────────────
  Future<bool> checkLoginStatus() async {
    final loggedIn = await AuthService.isLoggedIn();
    if (loggedIn) {
      _user = await AuthService.getSavedUser();
      notifyListeners();
    }
    return loggedIn;
  }

  // ── Login ────────────────────────────────────────────────────────────
  Future<bool> login(String username, String password) async {
    _isLoading    = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await AuthService.login(username, password);
      _user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isLoading    = false;
      notifyListeners();
      return false;
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────
  Future<void> logout() async {
    await AuthService.logout();
    _user = null;
    notifyListeners();
  }
}
