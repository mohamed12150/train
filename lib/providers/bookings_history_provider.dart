import 'package:flutter/material.dart';
import 'package:train/models/models.dart';
import 'package:train/services/service_locator.dart';
import 'package:train/services/api_client.dart';

class BookingsHistoryProvider extends ChangeNotifier {
  final _bookingService = serviceLocator.bookingService;
  
  List<Booking> _bookings = [];
  Booking? _selectedBooking;
  bool _isLoading = false;
  String? _error;
  
  List<Booking> get bookings => _bookings;
  Booking? get selectedBooking => _selectedBooking;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  List<Booking> get confirmedBookings =>
      _bookings.where((b) => b.status == 'confirmed').toList();
  
  List<Booking> get pendingBookings =>
      _bookings.where((b) => b.status == 'pending').toList();
  
  List<Booking> get cancelledBookings =>
      _bookings.where((b) => b.status == 'cancelled').toList();
  
  Future<void> loadBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _bookings = await _bookingService.getMyBookings();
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
  
  Future<void> loadBookingDetails(int bookingId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _selectedBooking = await _bookingService.getBookingDetails(bookingId);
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
  
  Future<bool> cancelBooking(int bookingId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _bookingService.cancelBooking(bookingId);
      // Update local list
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index >= 0) {
        await loadBookings(); // Refresh the list
      }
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
}
