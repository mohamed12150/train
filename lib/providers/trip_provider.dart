import 'package:flutter/material.dart';
import 'package:train/models/models.dart';
import 'package:train/services/service_locator.dart';
import 'package:train/services/api_client.dart';

class TripProvider extends ChangeNotifier {
  final _tripService = serviceLocator.tripService;
  
  List<Station> _stations = [];
  List<Trip> _searchResults = [];
  List<CarriageSection> _tripSeats = [];
  bool _isLoading = false;
  String? _error;
  int _passengerCount = 1;

  List<Station> get stations => _stations;
  List<Trip> get searchResults => _searchResults;
  List<CarriageSection> get tripSeats => _tripSeats;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get passengerCount => _passengerCount;

  void setPassengerCount(int count) {
    _passengerCount = count;
    notifyListeners();
  }
  
  Future<void> loadStations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _stations = await _tripService.getStations();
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
  
  Future<void> searchTrips({
    required int originStationId,
    required int destinationStationId,
    required String date,
  }) async {
    _isLoading = true;
    _error = null;
    _searchResults = [];
    notifyListeners();
    
    try {
      _searchResults = await _tripService.searchTrips(
        originStationId: originStationId,
        destinationStationId: destinationStationId,
        date: date,
      );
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
  
  Future<void> loadTripSeats(int tripId) async {
    _isLoading = true;
    _error = null;
    _tripSeats = [];
    notifyListeners();
    
    try {
      _tripSeats = await _tripService.getTripSeats(tripId);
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
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
