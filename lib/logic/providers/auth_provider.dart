import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/api/api_client.dart';
import '../../data/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final _storage = const FlutterSecureStorage();

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  bool _isInitialized = false;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _token != null;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    _token = await _storage.read(key: 'token');
    final userStr = await _storage.read(key: 'user');
    if (userStr != null) {
      _user = UserModel.fromJson(jsonDecode(userStr));
    }
    _isInitialized = true;
    notifyListeners();

    if (_token != null) {
      // Try to refresh user data from /users/me
      await validateToken();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.post('/users/login', data: {
        'email': email,
        'senha': password,
      });

      if (response.data['sucesso'] == true) {
        _token = response.data['token'];
        _user = UserModel.fromJson(response.data['dados']);

        await _storage.write(key: 'token', value: _token);
        await _storage.write(key: 'user', value: jsonEncode(_user!.toJson()));

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Login error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(Map<String, dynamic> formData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.post('/users/register', data: formData);
      if (response.data['sucesso'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Register error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> googleLogin(String credential) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.post('/users/google-login', data: {'token': credential});
      if (response.data['sucesso'] == true) {
        _token = response.data['token'];
        _user = UserModel.fromJson(response.data['dados']);

        await _storage.write(key: 'token', value: _token);
        await _storage.write(key: 'user', value: jsonEncode(_user!.toJson()));

        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print('Google Login error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'user');
    notifyListeners();
  }

  Future<void> validateToken() async {
    try {
      final response = await _apiClient.get('/users/me');
      if (response.data['sucesso'] == true) {
        _user = UserModel.fromJson(response.data['dados']);
        await _storage.write(key: 'user', value: jsonEncode(_user!.toJson()));
        notifyListeners();
      } else {
        await logout();
      }
    } catch (e) {
      // If network error, we keep the offline state but might want to handle it
    }
  }
}
