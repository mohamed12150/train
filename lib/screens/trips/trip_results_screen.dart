import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:train/models/models.dart';
import 'package:train/providers/trip_provider.dart';
import 'package:intl/intl.dart';

enum _SortMode { soonest, cheapest, fastest }

class TripResultsScreen extends StatefulWidget {
  const TripResultsScreen({super.key});

  @override
  State<TripResultsScreen> createState() => _TripResultsScreenState();
}

class _TripResultsScreenState extends State<TripResultsScreen> {
  _SortMode _sortMode = _SortMode.fastest;

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '$hours س ${mins.toString().padLeft(2, '0')} د';
  }

  List<Trip> _sortedTrips(List<Trip> trips) {
    final sorted = [...trips];
    switch (_sortMode) {
      case _SortMode.soonest:
        sorted.sort((a, b) => DateTime.parse(a.departureTime)
            .compareTo(DateTime.parse(b.departureTime)));
        break;
      case _SortMode.cheapest:
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case _SortMode.fastest:
        sorted.sort(
            (a, b) => a.durationMinutes.compareTo(b.durationMinutes));
        break;
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      appBar: AppBar(
        title: const Text(
          'الرحلات المتاحة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: Consumer<TripProvider>(
        builder: (context, tripProvider, _) {
          if (tripProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (tripProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 64, color: Colors.red.shade400),
                  const SizedBox(height: 16),
                  Text(
                    tripProvider.error ?? 'حدث خطأ',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('العودة للبحث'),
                  ),
                ],
              ),
            );
          }

          if (tripProvider.searchResults.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off_rounded,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('لا توجد رحلات متاحة', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('العودة للبحث'),
                  ),
                ],
              ),
            );
          }

          final allTrips = tripProvider.searchResults;
          final first = allTrips.first;
          final fastestId = allTrips
              .reduce((a, b) => a.durationMinutes <= b.durationMinutes ? a : b)
              .id;
          final trips = _sortedTrips(allTrips);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _buildRouteCard(first),
              const SizedBox(height: 16),
              _buildFilterChips(primary),
              const SizedBox(height: 16),
              Text(
                '${trips.length} رحلات متاحة',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
              ),
              const SizedBox(height: 12),
              ...trips.map(
                (trip) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildTripCard(
                    context,
                    trip,
                    isFastest: trip.id == fastestId,
                    primary: primary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRouteCard(Trip first) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBEAE1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                first.origin.city,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFFC0453A)),
              const SizedBox(width: 10),
              Text(
                first.destination.city,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${DateFormat('EEEE d MMMM', 'ar').format(DateTime.parse(first.departureTime))}  •  1 راكب',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(Color primary) {
    Widget chip(String label, _SortMode mode) {
      final selected = _sortMode == mode;
      return GestureDetector(
        onTap: () => setState(() => _sortMode = mode),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? primary : Colors.grey.shade300,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? primary : Colors.black87,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        chip('الأسرع', _SortMode.fastest),
        const SizedBox(width: 10),
        chip('الأرخص', _SortMode.cheapest),
        const SizedBox(width: 10),
        chip('الأقرب', _SortMode.soonest),
      ],
    );
  }

  Widget _buildTripCard(
    BuildContext context,
    Trip trip, {
    required bool isFastest,
    required Color primary,
  }) {
    final lowSeats = trip.availableSeats > 0 && trip.availableSeats <= 3;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isFastest || lowSeats) ...[
              _buildBadge(isFastest, lowSeats, trip.availableSeats),
              const SizedBox(height: 10),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat('HH:mm')
                            .format(DateTime.parse(trip.departureTime)),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                      Text(
                        trip.origin.city,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Text(
                        _formatDuration(trip.durationMinutes),
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey.shade400,
                                    width: 1,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${trip.train.name} ${trip.train.code}',
                        style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('HH:mm')
                            .format(DateTime.parse(trip.arrivalTime)),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                      Text(
                        trip.destination.city,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${trip.price.toStringAsFixed(0)} جنيه',
                  style: const TextStyle(
                    color: Color(0xFFC0453A),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0E9E1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    trip.train.type == 'express' ? 'قطار سريع' : 'قطار عادي',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed('/seat_selection', arguments: trip);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'اختيار',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(bool isFastest, bool lowSeats, int seats) {
    if (isFastest) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Text(
          'أسرع رحلة',
          style: TextStyle(
            color: Colors.green.shade700,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Text(
        'آخر $seats مقاعد',
        style: TextStyle(
          color: Colors.orange.shade800,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
