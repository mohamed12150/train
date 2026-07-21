import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.8.118:8080/api';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Map<String, String> _headers(String? token) {
    return {
      'Authorization': 'Bearer ${token ?? ''}',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: _headers(null),
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers(null),
      body: jsonEncode({'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  Future<List<Station>> getStations() async {
    final response = await http.get(Uri.parse('$baseUrl/stations'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.map((s) => Station.fromJson(s)).toList();
    }
    return [];
  }

  Future<List<Trip>> searchTrips(int originId, int destinationId, String date) async {
    final response = await http.get(
      Uri.parse('$baseUrl/trips/search?origin_station_id=$originId&destination_station_id=$destinationId&date=$date'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.map((t) => Trip.fromJson(t)).toList();
    }
    return [];
  }

  Future<List<CarriageSection>> getTripSeats(int tripId) async {
    final response = await http.get(Uri.parse('$baseUrl/trips/$tripId/seats'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.map((c) => CarriageSection.fromJson(c)).toList();
    }
    return [];
  }

  Future<Booking?> createBooking(int tripId, List<Map<String, dynamic>> passengers) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/bookings'),
      headers: _headers(token),
      body: jsonEncode({
        'trip_id': tripId,
        'passengers': passengers,
      }),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Booking.fromJson(jsonDecode(response.body)['data']);
    }
    return null;
  }

  Future<Booking?> payBooking(int bookingId) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/bookings/$bookingId/pay'),
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      return Booking.fromJson(jsonDecode(response.body)['data']);
    }
    return null;
  }

  Future<List<Booking>> getMyBookings() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/bookings'),
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.map((b) => Booking.fromJson(b)).toList();
    }
    return [];
  }

  Future<Booking?> getBookingDetails(int bookingId) async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/bookings/$bookingId'),
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      return Booking.fromJson(jsonDecode(response.body)['data']);
    }
    return null;
  }

  Future<bool> cancelBooking(int bookingId) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/bookings/$bookingId/cancel'),
      headers: _headers(token),
    );
    return response.statusCode == 200;
  }

  Future<User?> getCurrentUser() async {
    final token = await _getToken();
    if (token == null) return null;
    final response = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: _headers(token),
    );
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body)['user']);
    }
    return null;
  }
}
