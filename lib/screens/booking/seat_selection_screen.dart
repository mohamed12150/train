import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:train/models/models.dart';
import 'package:train/providers/booking_provider.dart';
import 'package:train/providers/trip_provider.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Trip trip;

  const SeatSelectionScreen({
    super.key,
    required this.trip,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatInfo {
  final int row;
  final String col;
  _SeatInfo(this.row, this.col);
}

_SeatInfo? _parseSeat(String seatNumber) {
  final match = RegExp(r'^(\d+)\s*([A-Za-z]+)$').firstMatch(seatNumber.trim());
  if (match == null) return null;
  return _SeatInfo(int.parse(match.group(1)!), match.group(2)!.toUpperCase());
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  int _selectedCarriageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingProvider = context.read<BookingProvider>();
      bookingProvider.setSelectedTrip(widget.trip);
      bookingProvider.loadCarriageSections(widget.trip.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final maxPassengers = context.watch<TripProvider>().passengerCount;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      appBar: AppBar(
        title: const Text(
          'اختيار المقعد',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: Consumer<BookingProvider>(
        builder: (context, bookingProvider, _) {
          if (bookingProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (bookingProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(bookingProvider.error!),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('رجوع'),
                  ),
                ],
              ),
            );
          }

          if (bookingProvider.carriages.isEmpty) {
            return const Center(child: Text('لا توجد عربات متاحة لهذه الرحلة'));
          }

          final carriageIndex = _selectedCarriageIndex
              .clamp(0, bookingProvider.carriages.length - 1);
          final carriage = bookingProvider.carriages[carriageIndex];

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTripInfoCard(),
                      const SizedBox(height: 8),
                      Text(
                        'اختر $maxPassengers ${maxPassengers == 1 ? 'مقعد' : 'مقاعد'}'
                        ' (${bookingProvider.selectedSeats.length}/$maxPassengers)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      _buildCarriageTabs(bookingProvider, primary),
                      const SizedBox(height: 16),
                      _buildLegend(primary),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'اتجاه القطار',
                            style: TextStyle(color: Colors.black87, fontSize: 13),
                          ),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_back_rounded,
                              size: 16, color: Colors.grey.shade700),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: _buildSeatGrid(
                          carriage,
                          bookingProvider,
                          primary,
                          maxPassengers,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (bookingProvider.selectedSeats.isNotEmpty)
                _buildBottomBar(context, bookingProvider, primary),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTripInfoCard() {
    final trip = widget.trip;
    final departure = DateTime.tryParse(trip.departureTime);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                trip.origin.city,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Icon(Icons.arrow_back_rounded, size: 16, color: Color(0xFFC0453A)),
              Text(
                trip.destination.city,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                '•  ${trip.train.name} ${trip.train.code}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            departure != null
                ? '${DateFormat('HH:mm').format(departure)}  •  ${DateFormat('EEEE d MMMM', 'ar').format(departure)}'
                : '',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildCarriageTabs(BookingProvider bookingProvider, Color primary) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(bookingProvider.carriages.length, (index) {
          final selected = index == _selectedCarriageIndex;
          return Padding(
            padding: const EdgeInsets.only(left: 10),
            child: GestureDetector(
              onTap: () => setState(() => _selectedCarriageIndex = index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? primary : const Color(0xFFF0E9E1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  'عربة ${index + 1}',
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLegend(Color primary) {
    Widget item(Color bgColor, Color borderColor, String label) {
      return Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 8),
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: bgColor,
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        item(primary, primary, 'مقعدك'),
        item(Colors.grey.shade300, Colors.grey.shade400, 'محجوز'),
        item(Colors.white, Colors.grey.shade300, 'متاح'),
      ],
    );
  }

  Widget _buildSeatGrid(
    CarriageSection carriage,
    BookingProvider bookingProvider,
    Color primary,
    int maxPassengers,
  ) {
    // Map "rowNumber+colLetter" -> Seat
    final Map<int, Map<String, Seat>> grid = {};
    final Set<String> columns = {};
    int maxRow = 0;
    bool parsedOk = true;

    for (final seat in carriage.seats) {
      final info = _parseSeat(seat.seatNumber);
      if (info == null) {
        parsedOk = false;
        break;
      }
      grid.putIfAbsent(info.row, () => {})[info.col] = seat;
      columns.add(info.col);
      if (info.row > maxRow) maxRow = info.row;
    }

    if (!parsedOk || columns.isEmpty) {
      // Fallback: simple wrap grid if seat numbers don't match the row+letter pattern
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: carriage.seats
            .map((seat) =>
                _buildSeatBox(seat, bookingProvider, primary, maxPassengers))
            .toList(),
      );
    }

    final sortedCols = columns.toList()..sort((a, b) => b.compareTo(a));
    final half = (sortedCols.length / 2).ceil();
    final leftCols = sortedCols.sublist(0, half);
    final rightCols = sortedCols.sublist(half);

    Widget windowMark(bool visible) {
      return SizedBox(
        width: 14,
        height: 44,
        child: visible
            ? Center(
                child: Container(
                  width: 6,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              )
            : null,
      );
    }

    return Column(
      children: [
        // Column headers
        Row(
          children: [
            windowMark(false),
            ...leftCols.map(
              (c) => Expanded(
                child: Center(
                  child: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(width: 28),
            ...rightCols.map(
              (c) => Expanded(
                child: Center(
                  child: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            windowMark(false),
            const SizedBox(width: 30),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(maxRow, (i) {
          final rowNumber = i + 1;
          final rowSeats = grid[rowNumber] ?? {};
          final showWindow = rowNumber % 2 == 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                windowMark(showWindow),
                ...leftCols.map((c) => Expanded(
                      child: _buildSeatCell(rowSeats[c], bookingProvider, carriage,
                          primary, maxPassengers),
                    )),
                const SizedBox(width: 28),
                ...rightCols.map((c) => Expanded(
                      child: _buildSeatCell(rowSeats[c], bookingProvider, carriage,
                          primary, maxPassengers),
                    )),
                windowMark(showWindow),
                SizedBox(
                  width: 30,
                  child: Center(
                    child: Text(
                      '$rowNumber',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSeatCell(
    Seat? seat,
    BookingProvider bookingProvider,
    CarriageSection carriage,
    Color primary,
    int maxPassengers,
  ) {
    if (seat == null) {
      return const SizedBox(height: 44);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: _buildSeatBox(seat, bookingProvider, primary, maxPassengers,
          carriage: carriage),
    );
  }

  Widget _buildSeatBox(
    Seat seat,
    BookingProvider bookingProvider,
    Color primary,
    int maxPassengers, {
    CarriageSection? carriage,
  }) {
    final isSelected = bookingProvider.selectedSeats.containsKey(seat.id);
    final isBooked = seat.isBooked;
    final limitReached =
        !isSelected && bookingProvider.selectedSeats.length >= maxPassengers;

    return GestureDetector(
      onTap: isBooked || carriage == null
          ? null
          : () {
              if (limitReached) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'اخترت بالفعل $maxPassengers ${maxPassengers == 1 ? 'مقعد' : 'مقاعد'}. يمكنك إلغاء مقعد أولاً لتغييره.',
                    ),
                  ),
                );
                return;
              }
              bookingProvider.toggleSeatSelection(seat, carriage);
            },
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: isBooked
              ? Colors.grey.shade300
              : isSelected
                  ? primary
                  : Colors.white,
          border: Border.all(
            color: isBooked
                ? Colors.grey.shade400
                : isSelected
                    ? primary
                    : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: isSelected
            ? const Center(
                child: Icon(Icons.check_rounded, color: Colors.white, size: 20),
              )
            : null,
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context, BookingProvider bookingProvider, Color primary) {
    final selectedList = bookingProvider.selectedSeats.values.toList();
    final single = selectedList.length == 1 ? selectedList.first : null;
    final singleInfo = single != null ? _parseSeat(single.seatNumber) : null;
    bool isWindowSeat = false;
    if (single != null && singleInfo != null) {
      for (final carriage in bookingProvider.carriages) {
        if (carriage.seats.any((s) => s.id == single.id)) {
          final cols = carriage.seats
              .map((s) => _parseSeat(s.seatNumber)?.col)
              .whereType<String>()
              .toSet()
              .toList()
            ..sort();
          if (cols.isNotEmpty) {
            isWindowSeat =
                singleInfo.col == cols.first || singleInfo.col == cols.last;
          }
          break;
        }
      }
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (single != null) ...[
              Text(
                'المقعد ${single.seatNumber}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              const SizedBox(height: 6),
              Text(
                '${isWindowSeat ? 'نافذة' : 'ممر'}  •  اتجاه السير',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 10),
              Text(
                '${bookingProvider.totalPrice.toStringAsFixed(0)} جنيه',
                style: const TextStyle(
                  color: Color(0xFFC0453A),
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
            ] else ...[
              Text(
                'المقاعد المختارة: ${selectedList.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(
                '${bookingProvider.totalPrice.toStringAsFixed(0)} جنيه',
                style: const TextStyle(
                  color: Color(0xFFC0453A),
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/passenger_form',
                    arguments: bookingProvider,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  single != null ? 'تأكيد المقعد' : 'التالي',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
