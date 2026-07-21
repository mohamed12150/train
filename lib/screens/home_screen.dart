import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:train/models/models.dart';
import 'package:train/providers/auth_provider.dart';
import 'package:train/providers/bookings_history_provider.dart';
import 'package:train/providers/trip_provider.dart';
import 'package:train/services/service_locator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _PopularRoute {
  final Station origin;
  final Station destination;
  final double price;
  final int durationMinutes;

  _PopularRoute({
    required this.origin,
    required this.destination,
    required this.price,
    required this.durationMinutes,
  });
}

class _HomeScreenState extends State<HomeScreen> {
  Station? _origin;
  Station? _destination;
  DateTime _date = DateTime.now();
  int _passengerCount = 1;
  bool _defaultsApplied = false;
  List<_PopularRoute> _popularRoutes = [];
  bool _loadingPopularRoutes = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tripProvider = context.read<TripProvider>();
      tripProvider.loadStations().then((_) {
        _applyDefaultStations();
        _loadPopularRoutes();
      });
      context.read<BookingsHistoryProvider>().loadBookings();
    });
  }

  Future<void> _loadPopularRoutes() async {
    if (!mounted) return;
    final stations = context.read<TripProvider>().stations;
    if (stations.length < 2) {
      setState(() => _loadingPopularRoutes = false);
      return;
    }

    final pairs = <List<Station>>[
      [stations[0], stations[1]],
      if (stations.length > 2) [stations[0], stations[2]],
    ];

    final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final results = <_PopularRoute>[];

    for (final pair in pairs) {
      try {
        final trips = await serviceLocator.tripService.searchTrips(
          originStationId: pair[0].id,
          destinationStationId: pair[1].id,
          date: date,
        );
        if (trips.isNotEmpty) {
          final cheapest =
              trips.reduce((a, b) => a.price <= b.price ? a : b);
          results.add(_PopularRoute(
            origin: pair[0],
            destination: pair[1],
            price: cheapest.price,
            durationMinutes: cheapest.durationMinutes,
          ));
        }
      } catch (_) {
        // Skip this pair if the search fails; don't show fabricated data.
      }
    }

    if (mounted) {
      setState(() {
        _popularRoutes = results;
        _loadingPopularRoutes = false;
      });
    }
  }

  void _applyDefaultStations() {
    if (_defaultsApplied || !mounted) return;
    final stations = context.read<TripProvider>().stations;
    if (stations.isEmpty) return;
    Station? findByCity(String city) {
      for (final s in stations) {
        if (s.city.contains(city)) return s;
      }
      return null;
    }

    setState(() {
      _origin = findByCity('القاهرة') ?? stations.first;
      _destination = findByCity('الإسكندرية') ??
          (stations.length > 1 ? stations[1] : null);
      _defaultsApplied = true;
    });
  }

  void _swapStations() {
    setState(() {
      final temp = _origin;
      _origin = _destination;
      _destination = temp;
    });
  }

  Future<void> _pickStation({required bool isOrigin}) async {
    final stations = context.read<TripProvider>().stations;
    if (stations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('جاري تحميل المحطات، حاول مرة أخرى')),
      );
      return;
    }
    final selected = await showModalBottomSheet<Station>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isOrigin ? 'اختر محطة المغادرة' : 'اختر محطة الوصول',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: stations.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final station = stations[index];
                    return ListTile(
                      title: Text(
                        station.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(station.city),
                      onTap: () => Navigator.of(context).pop(station),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
    if (selected != null) {
      setState(() {
        if (isOrigin) {
          _origin = selected;
          if (_destination?.id == selected.id) _destination = null;
        } else {
          _destination = selected;
        }
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickPassengerCount() async {
    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        int count = _passengerCount;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('عدد الركاب'),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: count > 1
                        ? () => setDialogState(() => count--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '$count',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: count < 6
                        ? () => setDialogState(() => count++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(count),
                  child: const Text('تم'),
                ),
              ],
            );
          },
        );
      },
    );
    if (result != null) {
      setState(() => _passengerCount = result);
    }
  }

  Future<void> _searchTrips() async {
    if (_origin == null || _destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار محطتي المغادرة والوصول')),
      );
      return;
    }
    if (_origin!.id == _destination!.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار محطتين مختلفتين')),
      );
      return;
    }
    final tripProvider = context.read<TripProvider>();
    tripProvider.setPassengerCount(_passengerCount);
    await tripProvider.searchTrips(
      originStationId: _origin!.id,
      destinationStationId: _destination!.id,
      date: DateFormat('yyyy-MM-dd').format(_date),
    );
    if (mounted) Navigator.of(context).pushNamed('/trip_results');
  }

  Future<void> _searchRoute(Station origin, Station destination) async {
    setState(() {
      _origin = origin;
      _destination = destination;
    });
    final tripProvider = context.read<TripProvider>();
    tripProvider.setPassengerCount(_passengerCount);
    await tripProvider.searchTrips(
      originStationId: origin.id,
      destinationStationId: destination.id,
      date: DateFormat('yyyy-MM-dd').format(_date),
    );
    if (mounted) Navigator.of(context).pushNamed('/trip_results');
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '$mins د';
    if (mins == 0) return '$hours س';
    return '$hours س $mins د';
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.user?.name ?? 'مسافر';
    final initial = userName.isNotEmpty ? userName.characters.first : 'م';
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'صباح الخير'
        : (hour < 18 ? 'مساء الخير' : 'مساء النور');

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await context.read<TripProvider>().loadStations();
            if (!mounted) return;
            await context.read<BookingsHistoryProvider>().loadBookings();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, primary, initial),
                const SizedBox(height: 20),
                Text(
                  greeting,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                ),
                const SizedBox(height: 4),
                const Text(
                  'إلى أين تريد السفر؟',
                  style: TextStyle(
                    color: Color(0xFF1A1D29),
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                _buildSearchCard(context, primary),
                const SizedBox(height: 24),
                _buildPopularDestinations(context, primary),
                const SizedBox(height: 24),
                _buildUpcomingTrip(context, primary),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context, primary),
    );
  }

  Widget _buildHeader(BuildContext context, Color primary, String initial) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'رحلة',
          style: GoogleFonts.arefRuqaa(
            color: const Color(0xFF1A1D29),
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        PopupMenuButton(
          offset: const Offset(0, 50),
          itemBuilder: (context) => [
            PopupMenuItem(
              onTap: () => Navigator.of(context).pushNamed('/my_bookings'),
              child: const Row(
                children: [
                  Icon(Icons.confirmation_number_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('حجوزاتي'),
                ],
              ),
            ),
            PopupMenuItem(
              onTap: () => Navigator.of(context).pushNamed('/profile'),
              child: const Row(
                children: [
                  Icon(Icons.person_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('حسابي'),
                ],
              ),
            ),
            PopupMenuItem(
              onTap: () async {
                final authProvider = context.read<AuthProvider>();
                await authProvider.logout();
                if (context.mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              },
              child: const Row(
                children: [
                  Icon(Icons.logout_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('تسجيل الخروج'),
                ],
              ),
            ),
          ],
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchCard(BuildContext context, Color primary) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _pickStation(isOrigin: true),
                  child: _buildLocationField(
                    label: 'من',
                    value: _origin?.name ?? 'اختر المحطة',
                    sub: _origin?.city ?? '',
                    alignRight: true,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _swapStations,
                child: Container(
                  width: 44,
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0E9E1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.swap_horiz_rounded, color: primary),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => _pickStation(isOrigin: false),
                  child: _buildLocationField(
                    label: 'إلى',
                    value: _destination?.name ?? 'اختر المحطة',
                    sub: _destination?.city ?? '',
                    alignRight: false,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _pickDate,
                  child: _buildInfoTile(
                    icon: Icons.calendar_today_rounded,
                    primary: primary,
                    label: DateFormat('EEEE، d MMMM', 'ar').format(_date),
                  ),
                ),
              ),
              Container(width: 1, height: 30, color: Colors.grey.shade200),
              Expanded(
                child: GestureDetector(
                  onTap: _pickPassengerCount,
                  child: _buildInfoTile(
                    icon: Icons.person_outline_rounded,
                    primary: primary,
                    label: '$_passengerCount راكب',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Consumer<TripProvider>(
            builder: (context, tripProvider, _) {
              return SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: tripProvider.isLoading ? null : _searchTrips,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: tripProvider.isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'ابحث عن القطارات',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationField({
    required String label,
    required String value,
    required String sub,
    required bool alignRight,
  }) {
    final crossAxis =
        alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: crossAxis,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required Color primary,
    required String label,
  }) {
    return Row(
      children: [
        Icon(icon, color: primary, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPopularDestinations(BuildContext context, Color primary) {
    if (_loadingPopularRoutes) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_popularRoutes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'وجهات شائعة',
              style: TextStyle(
                color: Color(0xFF1A1D29),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed('/search_trips'),
              child: Text(
                'عرض الكل',
                style: TextStyle(color: primary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: _popularRoutes.map((route) {
            final isLast = route == _popularRoutes.last;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: isLast ? 0 : 12),
                child: GestureDetector(
                  onTap: () => _searchRoute(route.origin, route.destination),
                  child: _buildDestinationCard(
                    from: route.origin.city,
                    to: route.destination.city,
                    duration: _formatDuration(route.durationMinutes),
                    price: route.price.toStringAsFixed(0),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDestinationCard({
    required String from,
    required String to,
    required String duration,
    required String price,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                from,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(width: 6),
              Icon(Icons.arrow_back_rounded, size: 14, color: Colors.grey.shade400),
              const SizedBox(width: 6),
              Text(
                to,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time_rounded, size: 14, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(
                duration,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'من $price جنيه',
            style: const TextStyle(
              color: Color(0xFFC0453A),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingTrip(BuildContext context, Color primary) {
    return Consumer<BookingsHistoryProvider>(
      builder: (context, bookingsProvider, _) {
        final now = DateTime.now();
        final upcoming = bookingsProvider.confirmedBookings
            .where((b) {
              final departure = DateTime.tryParse(b.trip.departureTime);
              return departure != null && departure.isAfter(now);
            })
            .toList()
          ..sort((a, b) => DateTime.parse(a.trip.departureTime)
              .compareTo(DateTime.parse(b.trip.departureTime)));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'رحلتك القادمة',
              style: TextStyle(
                color: Color(0xFF1A1D29),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (bookingsProvider.isLoading)
              const Center(child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ))
            else if (upcoming.isEmpty)
              _buildNoUpcomingTrip(context, primary)
            else
              GestureDetector(
                onTap: () => Navigator.of(context)
                    .pushNamed('/booking_details', arguments: upcoming.first),
                child: _buildUpcomingCard(upcoming.first, primary),
              ),
          ],
        );
      },
    );
  }

  Widget _buildNoUpcomingTrip(BuildContext context, Color primary) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          Icon(Icons.train_rounded, color: Colors.grey.shade300, size: 36),
          const SizedBox(height: 8),
          Text(
            'لا توجد رحلات قادمة',
            style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/search_trips'),
            child: Text('ابحث عن رحلة', style: TextStyle(color: primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingCard(Booking booking, Color primary) {
    final departure = DateTime.tryParse(booking.trip.departureTime);
    final arrival = DateTime.tryParse(booking.trip.arrivalTime);
    final dateLabel = departure != null
        ? DateFormat('EEEE d MMMM', 'ar').format(departure)
        : '';
    final carriageName = booking.passengers.isNotEmpty
        ? booking.passengers.first.carriageName
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateLabel,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Text(
                  booking.statusLabel,
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    departure != null ? DateFormat('HH:mm').format(departure) : '--:--',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(booking.trip.origin.city, style: const TextStyle(color: Colors.black54)),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(child: Container(height: 1, color: Colors.grey.shade300)),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: primary, shape: BoxShape.circle),
                      ),
                      Expanded(child: Container(height: 1, color: Colors.grey.shade300)),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    arrival != null ? DateFormat('HH:mm').format(arrival) : '--:--',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(booking.trip.destination.city, style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(carriageName ?? '', style: const TextStyle(color: Colors.black54)),
              Row(
                children: [
                  Text(booking.trip.train.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 6),
                  Icon(Icons.train_rounded, color: primary, size: 18),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, Color primary) {
    return BottomNavigationBar(
      currentIndex: 0,
      selectedItemColor: primary,
      unselectedItemColor: Colors.grey.shade400,
      type: BottomNavigationBarType.fixed,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      onTap: (index) {
        switch (index) {
          case 0:
            break;
          case 1:
            Navigator.of(context).pushNamed('/my_bookings');
            break;
          case 2:
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('العروض قريباً')));
            break;
          case 3:
            Navigator.of(context).pushNamed('/profile');
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_rounded),
          label: 'الرئيسية',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.confirmation_number_rounded),
          label: 'رحلاتي',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_offer_rounded),
          label: 'العروض',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'حسابي',
        ),
      ],
    );
  }
}
