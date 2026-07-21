import 'package:flutter/material.dart';
import 'package:train/models/models.dart';
import 'package:train/services/service_locator.dart';
import 'package:train/services/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final _authService = serviceLocator.authService;
  
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;
  
  User? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String nationalId,
    required String password,
    required String passwordConfirmation,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _authService.register(
        name: name,
        email: email,
        phone: phone,
        nationalId: nationalId,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      
      _user = User.fromJson(response['user']);
      _token = response['token'];
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );
      
      _user = User.fromJson(response['user']);
      _token = response['token'];
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<void> logout() async {
    try {
      await _authService.logout();
    } finally {
      _user = null;
      _token = null;
      _error = null;
      notifyListeners();
    }
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
