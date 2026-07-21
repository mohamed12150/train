import 'package:train/models/models.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient;
  
  AuthService(this._apiClient);
  
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String nationalId,
    required String password,
    required String passwordConfirmation,
  }) async {
    final body = {
      'name': name,
      'email': email,
      'phone': phone,
      'national_id': nationalId,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
    
    final response = await _apiClient.post('/register', body);
    
    if (response['token'] != null) {
      _apiClient.setToken(response['token']);
    }
    
    return response;
  }
  
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final body = {
      'email': email,
      'password': password,
    };
    
    final response = await _apiClient.post('/login', body);
    
    if (response['token'] != null) {
      _apiClient.setToken(response['token']);
    }
    
    return response;
  }
  
  Future<User> getCurrentUser() async {
    final response = await _apiClient.get('/me', requiresAuth: true);
    final userData = response['user'] as Map<String, dynamic>;
    return User.fromJson(userData);
  }
  
  Future<void> logout() async {
    try {
      await _apiClient.post('/logout', null, requiresAuth: true);
    } finally {
      _apiClient.clearToken();
    }
  }
  
  bool isAuthenticated() => _apiClient.getToken() != null;
  
  String? getToken() => _apiClient.getToken();
}
