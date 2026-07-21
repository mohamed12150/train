import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:train/services/service_locator.dart';
import 'package:train/providers/auth_provider.dart';
import 'package:train/providers/trip_provider.dart';
import 'package:train/providers/booking_provider.dart';
import 'package:train/providers/bookings_history_provider.dart';
import 'package:train/screens/auth/login_screen.dart';
import 'package:train/screens/auth/register_screen.dart';
import 'package:train/screens/home_screen.dart';
import 'package:train/screens/trips/search_trips_screen.dart';
import 'package:train/screens/trips/trip_results_screen.dart';
import 'package:train/screens/booking/seat_selection_screen.dart';
import 'package:train/screens/booking/passenger_form_screen.dart';
import 'package:train/screens/booking/booking_confirmation_screen.dart';
import 'package:train/screens/booking/payment_confirmation_screen.dart';
import 'package:train/screens/bookings/my_bookings_screen.dart';
import 'package:train/screens/bookings/booking_details_screen.dart';
import 'package:train/screens/profile/profile_screen.dart';
import 'package:train/models/models.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  serviceLocator.setup();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TripProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => BookingsHistoryProvider()),
      ],
      child: MaterialApp(
        title: 'رحلة',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
        home: const AuthGate(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/login':
              return MaterialPageRoute(builder: (_) => const LoginScreen());
            case '/register':
              return MaterialPageRoute(builder: (_) => const RegisterScreen());
            case '/home':
              return MaterialPageRoute(builder: (_) => const HomeScreen());
            case '/search_trips':
              return MaterialPageRoute(
                builder: (_) => const SearchTripsScreen(),
              );
            case '/trip_results':
              return MaterialPageRoute(
                builder: (_) => const TripResultsScreen(),
              );
            case '/seat_selection':
              final trip = settings.arguments as Trip;
              return MaterialPageRoute(
                builder: (_) => SeatSelectionScreen(trip: trip),
              );
            case '/passenger_form':
              return MaterialPageRoute(
                builder: (_) => const PassengerFormScreen(),
              );
            case '/booking_confirmation':
              return MaterialPageRoute(
                builder: (_) => const BookingConfirmationScreen(),
              );
            case '/payment_confirmation':
              final booking = settings.arguments as Booking;
              return MaterialPageRoute(
                builder: (_) => PaymentConfirmationScreen(booking: booking),
              );
            case '/my_bookings':
              return MaterialPageRoute(
                builder: (_) => const MyBookingsScreen(),
              );
            case '/booking_details':
              final booking = settings.arguments as Booking;
              return MaterialPageRoute(
                builder: (_) => BookingDetailsScreen(booking: booking),
              );
            case '/profile':
              return MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              );
            default:
              return MaterialPageRoute(builder: (_) => const HomeScreen());
          }
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    const seedColor = Color(0xFFC0453A);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    ).copyWith(primary: seedColor);
    final textTheme = GoogleFonts.cairoTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFFAF9F7),
      textTheme: textTheme.apply(
        bodyColor: const Color(0xFF1A1D29),
        displayColor: const Color(0xFF1A1D29),
      ),
      fontFamily: GoogleFonts.cairo().fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFFAF9F7),
        foregroundColor: const Color(0xFF1A1D29),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF1A1D29),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1A1D29)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seedColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: seedColor,
          side: BorderSide(color: seedColor.withValues(alpha: 0.4)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF0E9E1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: seedColor,
        unselectedItemColor: Colors.grey.shade400,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isAuthenticated) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}