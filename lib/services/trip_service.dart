import 'package:train/models/models.dart';
import 'api_client.dart';

class TripService {
  final ApiClient _apiClient;
  
  TripService(this._apiClient);
  
  Future<List<Station>> getStations() async {
    final response = await _apiClient.get('/stations');
    final data = response['data'] as List;
    return data.map((s) => Station.fromJson(s)).toList();
  }
  
  Future<List<Trip>> searchTrips({
    required int originStationId,
    required int destinationStationId,
    required String date,
  }) async {
    final endpoint = '/trips/search?origin_station_id=$originStationId&destination_station_id=$destinationStationId&date=$date';
    final response = await _apiClient.get(endpoint);
    final data = response['data'] as List;
    return data.map((t) => Trip.fromJson(t)).toList();
  }
  
  Future<Trip> getTripDetails(int tripId) async {
    final response = await _apiClient.get('/trips/$tripId');
    return Trip.fromJson(response['data']);
  }
  
  Future<List<CarriageSection>> getTripSeats(int tripId) async {
    final response = await _apiClient.get('/trips/$tripId/seats');
    final data = response['data'] as List;
    return data.map((c) => CarriageSection.fromJson(c)).toList();
  }
}
