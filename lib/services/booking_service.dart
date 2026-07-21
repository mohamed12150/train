import 'package:train/models/models.dart';
import 'api_client.dart';

class BookingService {
  final ApiClient _apiClient;
  
  BookingService(this._apiClient);
  
  Future<Booking> createBooking({
    required int tripId,
    required List<Map<String, dynamic>> passengers,
  }) async {
    final body = {
      'trip_id': tripId,
      'passengers': passengers,
    };
    
    final response = await _apiClient.post(
      '/bookings',
      body,
      requiresAuth: true,
    );
    
    return Booking.fromJson(response['data']);
  }
  
  Future<List<Booking>> getMyBookings() async {
    final response = await _apiClient.get('/bookings', requiresAuth: true);
    final data = response['data'] as List;
    return data.map((b) => Booking.fromJson(b)).toList();
  }
  
  Future<Booking> getBookingDetails(int bookingId) async {
    final response = await _apiClient.get(
      '/bookings/$bookingId',
      requiresAuth: true,
    );
    return Booking.fromJson(response['data']);
  }
  
  Future<Booking> payBooking(int bookingId) async {
    final response = await _apiClient.post(
      '/bookings/$bookingId/pay',
      null,
      requiresAuth: true,
    );
    return Booking.fromJson(response['data']);
  }
  
  Future<Booking> cancelBooking(int bookingId) async {
    final response = await _apiClient.post(
      '/bookings/$bookingId/cancel',
      null,
      requiresAuth: true,
    );
    return Booking.fromJson(response['data']);
  }
}
