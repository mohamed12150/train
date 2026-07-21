import 'api_client.dart';
import 'auth_service.dart';
import 'trip_service.dart';
import 'booking_service.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  
  late ApiClient _apiClient;
  late AuthService _authService;
  late TripService _tripService;
  late BookingService _bookingService;
  
  ServiceLocator._internal();
  
  factory ServiceLocator() {
    return _instance;
  }
  
  void setup() {
    _apiClient = ApiClient();
    _authService = AuthService(_apiClient);
    _tripService = TripService(_apiClient);
    _bookingService = BookingService(_apiClient);
  }
  
  ApiClient get apiClient => _apiClient;
  AuthService get authService => _authService;
  TripService get tripService => _tripService;
  BookingService get bookingService => _bookingService;
}

// Global accessor
final serviceLocator = ServiceLocator();
