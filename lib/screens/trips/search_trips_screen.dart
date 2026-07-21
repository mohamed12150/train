import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:train/models/models.dart';
import 'package:train/providers/trip_provider.dart';
import 'package:intl/intl.dart';

class SearchTripsScreen extends StatefulWidget {
  const SearchTripsScreen({super.key});

  @override
  State<SearchTripsScreen> createState() => _SearchTripsScreenState();
}

class _SearchTripsScreenState extends State<SearchTripsScreen> {
  Station? _selectedOrigin;
  Station? _selectedDestination;
  DateTime? _selectedDate;
  int _passengerCount = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TripProvider>().loadStations();
    });
  }

  void _swapStations() {
    setState(() {
      final temp = _selectedOrigin;
      _selectedOrigin = _selectedDestination;
      _selectedDestination = temp;
    });
  }

  void _handleSearch() {
    if (_selectedOrigin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار محطة المغادرة')),
      );
      return;
    }
    if (_selectedDestination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار محطة الوصول')),
      );
      return;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار التاريخ')),
      );
      return;
    }

    final tripProvider = context.read<TripProvider>();
    tripProvider.setPassengerCount(_passengerCount);
    tripProvider.searchTrips(
      originStationId: _selectedOrigin!.id,
      destinationStationId: _selectedDestination!.id,
      date: DateFormat('yyyy-MM-dd').format(_selectedDate!),
    ).then((_) {
      if (mounted) Navigator.of(context).pushNamed('/trip_results');
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, primary),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildSearchCard(context, primary),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -12),
                child: _buildFeaturesBar(),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, primary),
    );
  }

  Widget _buildHeader(BuildContext context, Color primary) {
    return ClipRect(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 76),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primary, primary.withOpacity(0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -16,
              bottom: -18,
              child: Opacity(
                opacity: 0.5,
                child: Image.asset(
                  'assets/train.jpeg',
                  width: 160,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.menu_rounded, color: Colors.white),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'AR',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'EN',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'احجز رحلتك بالقطار',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Book Your Train Journey',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'سريع · سهل · مريح',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
              Text(
                'Fast. Easy. Comfortable.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 12,
                ),
              ),
            ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard(BuildContext context, Color primary) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.centerLeft,
            children: [
              Column(
                children: [
                  Consumer<TripProvider>(
                    builder: (context, tripProvider, _) {
                      return _buildStationField(
                        icon: Icons.radio_button_checked,
                        iconColor: primary,
                        label: 'From · من',
                        value: _selectedOrigin,
                        items: tripProvider.stations,
                        hint: 'اختر محطة المغادرة',
                        onChanged: (station) {
                          setState(() {
                            _selectedOrigin = station;
                            if (_selectedDestination?.id == station?.id) {
                              _selectedDestination = null;
                            }
                          });
                        },
                      );
                    },
                  ),
                  const Divider(height: 1),
                  Consumer<TripProvider>(
                    builder: (context, tripProvider, _) {
                      return _buildStationField(
                        icon: Icons.location_on_rounded,
                        iconColor: Colors.blue,
                        label: 'To · إلى',
                        value: _selectedDestination,
                        items: tripProvider.stations
                            .where((s) => s.id != _selectedOrigin?.id)
                            .toList(),
                        hint: 'اختر محطة الوصول',
                        onChanged: (station) {
                          setState(() {
                            _selectedDestination = station;
                          });
                        },
                      );
                    },
                  ),
                ],
              ),
              Positioned(
                right: 4,
                child: GestureDetector(
                  onTap: _swapStations,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Icon(Icons.swap_vert_rounded, color: primary, size: 20),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDatePicker(primary),
          const SizedBox(height: 12),
          _buildPassengerStepper(primary),
          const SizedBox(height: 20),
          Consumer<TripProvider>(
            builder: (context, tripProvider, _) {
              return SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: tripProvider.isLoading ? null : _handleSearch,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    backgroundColor: primary,
                    elevation: 0,
                  ),
                  child: tripProvider.isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text(
                                'ابحث عن القطارات',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.search_rounded, color: Colors.white, size: 20),
                            ],
                          ),
                        ),
                ),
              );
            },
          ),
          if (context.watch<TripProvider>().error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_rounded, color: Colors.red.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.watch<TripProvider>().error ?? '',
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStationField({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Station? value,
    required List<Station> items,
    required String hint,
    required Function(Station?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButtonFormField<Station>(
                initialValue: value,
                isExpanded: true,
                items: items
                    .map((station) => DropdownMenuItem(
                          value: station,
                          child: Text(
                            station.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ))
                    .toList(),
                onChanged: onChanged,
                decoration: InputDecoration(
                  labelText: label,
                  labelStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                  hintText: hint,
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(Color primary) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 30)),
        );
        if (picked != null) {
          setState(() {
            _selectedDate = picked;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0E9E1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.calendar_month_rounded, color: primary, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date · التاريخ',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  Text(
                    _selectedDate != null
                        ? DateFormat('EEE, d MMM yyyy').format(_selectedDate!)
                        : 'اختر التاريخ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _selectedDate != null
                          ? Colors.black
                          : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildPassengerStepper(Color primary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0E9E1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.groups_rounded, color: primary, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Passengers · الركاب',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                Text(
                  '$_passengerCount بالغ · Adult',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          _stepperButton(
            icon: Icons.remove_rounded,
            onTap: _passengerCount > 1
                ? () => setState(() => _passengerCount--)
                : null,
          ),
          const SizedBox(width: 8),
          _stepperButton(
            icon: Icons.add_rounded,
            onTap: _passengerCount < 6
                ? () => setState(() => _passengerCount++)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _stepperButton({required IconData icon, VoidCallback? onTap}) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: enabled ? Colors.grey.shade300 : Colors.grey.shade200,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? Colors.black87 : Colors.grey.shade400,
        ),
      ),
    );
  }

  Widget _buildFeaturesBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: const [
            _FeatureIcon(
              icon: Icons.verified_user,
              label: 'آمن وموثوق',
              labelEn: 'Safe & Secure',
            ),
            _VerticalDivider(),
            _FeatureIcon(
              icon: Icons.access_time_filled_rounded,
              label: 'في الوقت المحدد',
              labelEn: 'On Time',
            ),
            _VerticalDivider(),
            _FeatureIcon(
              icon: Icons.event_seat_rounded,
              label: 'مريح',
              labelEn: 'Comfortable',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, Color primary) {
    return BottomNavigationBar(
      currentIndex: 0,
      selectedItemColor: primary,
      unselectedItemColor: Colors.grey.shade400,
      type: BottomNavigationBarType.fixed,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      onTap: (index) {
        switch (index) {
          case 0:
            break;
          case 1:
            Navigator.of(context).pushNamed('/my_bookings');
            break;
          case 2:
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('العروض قريباً')),
            );
            break;
          case 3:
            Navigator.of(context).pop();
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.search_rounded),
          label: 'Search · بحث',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.confirmation_number_rounded),
          label: 'My Trips · رحلاتي',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_offer_rounded),
          label: 'Offers · العروض',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Account · حسابي',
        ),
      ],
    );
  }
}

class _FeatureIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final String labelEn;

  const _FeatureIcon({
    required this.icon,
    required this.label,
    required this.labelEn,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor, size: 22),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
        Text(
          labelEn,
          style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: Colors.grey.shade200);
  }
}