
import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../../data/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;

  UserModel? get user => _user;

  bool get isLoggedIn => _user != null;

  bool get isTailor => _user?.role == 'tailor';

  bool _isCheckingAuth = true;

  bool get isCheckingAuth => _isCheckingAuth;

  // Login pengguna.
  Future<String?> login(String email, String password) async {
    try {
      final res = await _api.post('/login', {
        'email': email,
        'password': password,
      });

      final data = jsonDecode(res.body);

      if (res.statusCode == 200) {
        await _api.saveToken(data['token'].toString());

        _user = UserModel.fromJson(data['user']);

        notifyListeners();
        return null;
      }

      return data['message']?.toString() ?? 'Login gagal';
    } catch (e) {
      return 'Tidak dapat terhubung ke server';
    }
  }

  // Registrasi pengguna.
  Future<String?> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final res = await _api.post('/register', {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });

      final data = jsonDecode(res.body);

      if (res.statusCode == 201) {
        await _api.saveToken(data['token'].toString());

        _user = UserModel.fromJson(data['user']);

        notifyListeners();
        return null;
      }

      return data['message']?.toString() ?? 'Registrasi gagal';
    } catch (e) {
      return 'Tidak dapat terhubung ke server';
    }
  }

  // Logout pengguna.
  Future<void> logout() async {
    try {
      await _api.post('/logout', {});
    } finally {
      await _api.clearToken();
      _user = null;
      notifyListeners();
    }
  }

  // Memeriksa token saat aplikasi dibuka.
  Future<void> tryAutoLogin() async {
    _isCheckingAuth = true;
    notifyListeners();

    try {
      final token = await _api.getToken();

      if (token == null || token.isEmpty) {
        _user = null;
        return;
      }

      final res = await _api.get('/me');

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        _user = UserModel.fromJson(data);
      } else {
        await _api.clearToken();
        _user = null;
      }
    } catch (e) {
      _user = null;
      await _api.clearToken();
    } finally {
      _isCheckingAuth = false;
      notifyListeners();
    }
  }
}
