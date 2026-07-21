import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:train/providers/booking_provider.dart';
import 'package:intl/intl.dart';

const double _serviceFee = 5;

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({super.key});

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool _isPaying = false;
  int _selectedMethod = 0;

  void _handlePayment() async {
    final bookingProvider = context.read<BookingProvider>();

    setState(() {
      _isPaying = true;
    });

    final created = await bookingProvider.createBooking();
    final success = created && await bookingProvider.payCurrentBooking();

    if (mounted) {
      if (success) {
        Navigator.of(context).pushReplacementNamed(
          '/payment_confirmation',
          arguments: bookingProvider.currentBooking,
        );
      } else {
        setState(() {
          _isPaying = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(bookingProvider.error ?? 'حدث خطأ')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      appBar: AppBar(
        title: const Text(
          'الدفع',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Consumer<BookingProvider>(
          builder: (context, bookingProvider, _) {
            if (bookingProvider.selectedTrip == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final trip = bookingProvider.selectedTrip!;
            final subtotal = bookingProvider.totalPrice;
            final grandTotal = subtotal + _serviceFee;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSummaryCard(trip, bookingProvider, primary),
                        const SizedBox(height: 24),
                        const Text(
                          'طريقة الدفع',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildPaymentMethod(
                          index: 0,
                          icon: Icons.credit_card_rounded,
                          iconColor: const Color(0xFF1A3E8C),
                          title: 'بطاقة ائتمان',
                          subtitle: '**** 4582',
                        ),
                        const SizedBox(height: 12),
                        _buildPaymentMethod(
                          index: 1,
                          icon: Icons.account_balance_wallet_rounded,
                          iconColor: Colors.black87,
                          title: 'محفظة إلكترونية',
                          subtitle: 'كاش',
                        ),
                        const SizedBox(height: 16),
                        _buildOrderSummary(subtotal, grandTotal),
                        if (bookingProvider.error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_rounded,
                                      color: Colors.red.shade700, size: 24),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      bookingProvider.error ?? '',
                                      style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                _buildBottomBar(primary, grandTotal),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    dynamic trip,
    BookingProvider bookingProvider,
    Color primary,
  ) {
    final departure = DateTime.parse(trip.departureTime);
    final arrival = DateTime.parse(trip.arrivalTime);
    final passengers = bookingProvider.passengers;
    final seatLabel = passengers.length == 1
        ? 'المقعد ${passengers.first['seat_number']}'
        : 'عدد المقاعد: ${passengers.length}';
    final classLabel = passengers.isNotEmpty
        ? (passengers.first['carriage_name'] as String? ?? '')
        : '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'ملخص الحجز',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
          _summaryRow(
            left: '${trip.train.name} ${trip.train.code}',
            right: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    trip.origin.city,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_back_rounded, size: 14, color: Color(0xFFC0453A)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    trip.destination.city,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _summaryRow(
            left:
                '${DateFormat('HH:mm').format(departure)} - ${DateFormat('HH:mm').format(arrival)}',
            right: Text(
              DateFormat('EEEE d MMMM', 'ar').format(departure),
              style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
            ),
          ),
          const SizedBox(height: 12),
          _summaryRow(
            left: classLabel,
            right: Text(
              seatLabel,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
            ),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${bookingProvider.totalPrice.toStringAsFixed(0)} جنيه',
                style: const TextStyle(
                  color: Color(0xFFC0453A),
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const Text(
                'الإجمالي',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow({required String left, required Widget right}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            left,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(child: right),
      ],
    );
  }

  Widget _buildPaymentMethod({
    required int index,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String? subtitle,
  }) {
    final selected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFFC0453A) : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: selected ? const Color(0xFFC0453A) : Colors.grey.shade400,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(icon, color: iconColor, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(double subtotal, double grandTotal) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _summaryRow(
            left: '${subtotal.toStringAsFixed(0)} جنيه',
            right: Text('سعر التذكرة', style: TextStyle(color: Colors.grey.shade700)),
          ),
          const SizedBox(height: 10),
          _summaryRow(
            left: '${_serviceFee.toStringAsFixed(0)} جنيه',
            right: Text('رسوم الخدمة', style: TextStyle(color: Colors.grey.shade700)),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${grandTotal.toStringAsFixed(0)} جنيه',
                style: const TextStyle(
                  color: Color(0xFFC0453A),
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const Text(
                'الإجمالي',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(Color primary, double grandTotal) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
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
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _isPaying ? null : _handlePayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isPaying
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'إتمام الدفع  •  ${grandTotal.toStringAsFixed(0)} جنيه',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
