import 'package:flutter/material.dart';
import 'package:train/models/models.dart';
import 'package:train/services/service_locator.dart';
import 'package:train/services/api_client.dart';

class BookingProvider extends ChangeNotifier {
  final _bookingService = serviceLocator.bookingService;
  
  Trip? _selectedTrip;
  List<CarriageSection> _carriages = [];
  final Map<int, Seat> _selectedSeats = {}; // seatId -> Seat
  final List<Map<String, dynamic>> _passengers = [];
  Booking? _currentBooking;
  bool _isLoading = false;
  String? _error;
  
  Trip? get selectedTrip => _selectedTrip;
  List<CarriageSection> get carriages => _carriages;
  Map<int, Seat> get selectedSeats => _selectedSeats;
  List<Map<String, dynamic>> get passengers => _passengers;
  Booking? get currentBooking => _currentBooking;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  double get totalPrice {
    if (_selectedSeats.isEmpty) return 0;
    return _passengers.fold(0, (sum, p) => sum + (p['price'] as num));
  }
  
  void setSelectedTrip(Trip trip) {
    _selectedTrip = trip;
    _selectedSeats.clear();
    _passengers.clear();
    notifyListeners();
  }
  
  Future<void> loadCarriageSections(int tripId) async {
    _isLoading = true;
    _error = null;
    _carriages = [];
    notifyListeners();
    
    try {
      _carriages = await serviceLocator.tripService.getTripSeats(tripId);
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void toggleSeatSelection(Seat seat, CarriageSection carriage) {
    if (_selectedSeats.containsKey(seat.id)) {
      _selectedSeats.remove(seat.id);
      _passengers.removeWhere((p) => p['seat_id'] == seat.id);
    } else {
      _selectedSeats[seat.id] = seat;
      _passengers.add({
        'seat_id': seat.id,
        'name': '',
        'national_id': '',
        'phone': '',
        'price': carriage.price,
        'carriage_name': carriage.name,
        'seat_number': seat.seatNumber,
      });
    }
    notifyListeners();
  }
  
  void updatePassenger(int seatId, String name, String nationalId, String phone) {
    final index = _passengers.indexWhere((p) => p['seat_id'] == seatId);
    if (index >= 0) {
      _passengers[index]['name'] = name;
      _passengers[index]['national_id'] = nationalId;
      _passengers[index]['phone'] = phone;
      notifyListeners();
    }
  }
  
  bool areAllPassengersComplete() {
    return _passengers.isNotEmpty &&
        _passengers.every((p) =>
            (p['name'] as String).isNotEmpty &&
            (p['national_id'] as String).isNotEmpty &&
            (p['phone'] as String).isNotEmpty);
  }
  
  Future<bool> payCurrentBooking() async {
    if (_currentBooking == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentBooking = await _bookingService.payBooking(_currentBooking!.id);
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

  Future<bool> createBooking() async {
    if (!areAllPassengersComplete()) {
      _error = 'يرجى ملء بيانات جميع الركاب';
      notifyListeners();
      return false;
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final passengerData = _passengers.map((p) => {
        'seat_id': p['seat_id'],
        'name': p['name'],
        'national_id': p['national_id'],
        'phone': p['phone'],
      }).toList();
      
      _currentBooking = await _bookingService.createBooking(
        tripId: _selectedTrip!.id,
        passengers: passengerData,
      );
      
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
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  void reset() {
    _selectedTrip = null;
    _carriages = [];
    _selectedSeats.clear();
    _passengers.clear();
    _currentBooking = null;
    _error = null;
  }
}
