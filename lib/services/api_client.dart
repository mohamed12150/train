import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiClient {
  static const String baseUrl = 'http://192.168.1.2:8080/api';
  
  String? _token;
  
  ApiClient({String? token}) : _token = token;
  
  void setToken(String token) {
    _token = token;
  }
  
  void clearToken() {
    _token = null;
  }
  
  String? getToken() => _token;
  
  Map<String, String> _getHeaders({bool requiresAuth = false}) {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    
    if (requiresAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    
    return headers;
  }
  
  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool requiresAuth = false,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final response = await http.get(
        url,
        headers: _getHeaders(requiresAuth: requiresAuth),
      );
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }
  
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic>? body, {
    bool requiresAuth = false,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final response = await http.post(
        url,
        headers: _getHeaders(requiresAuth: requiresAuth),
        body: body != null ? jsonEncode(body) : null,
      );
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }
  
  Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final decodedBody = jsonDecode(response.body) as Map<String, dynamic>;
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decodedBody;
      } else if (response.statusCode == 401) {
        throw ApiException('Unauthorized: Invalid credentials');
      } else if (response.statusCode == 403) {
        throw ApiException('Forbidden: Access denied');
      } else if (response.statusCode == 404) {
        throw ApiException('Not found');
      } else if (response.statusCode == 422) {
        final errors = decodedBody['errors'] as Map<String, dynamic>?;
        final errorMessages = errors?.values.expand((e) => (e as List)).join(', ') ?? 'Validation error';
        throw ApiException('Validation error: $errorMessages');
      } else {
        final message = decodedBody['message'] as String? ?? 'An error occurred';
        throw ApiException(message);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to parse response: $e');
    }
  }
}

class ApiException implements Exception {
  final String message;
  
  ApiException(this.message);
  
  @override
  String toString() => message;
}
