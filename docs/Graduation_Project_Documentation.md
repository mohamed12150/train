Faculty of Computer Science
FUTURE UNIVERSITY SUDAN

Khartoum, Sudan

# Rehla: A Mobile Application for Train Ticket Booking

A Graduation project presented to the

FACULTY OF COMPUTER SCIENCE

In partial fulfillment of the Requirements for the degree

Of

BACHELOR OF SCIENCE (HONS) IN COMPUTER SCIENCE

By:

Name: ____________________ Index: ____________________
Name: ____________________ Index: ____________________

Supervisor
____________________

---

## Acknowledgment

First, we want to thank Allah for blessing us with good health, a great mind, and the strength and ability to understand, learn, and complete this project. We are also extremely thankful to our parents for their love, prayers, care, encouragement, and sacrifices in educating and preparing us for our future. We want to thank all the teachers in the university who have helped us reach this level today. They put in a lot of hard work and effort to make us who we are today. We would also like to express our deep and sincere gratitude to our research supervisor for providing us with invaluable guidance throughout this project. Their dynamism, vision, sincerity, and motivation have deeply inspired us. It was a great privilege and honor to work and study under their guidance.

---

## Dedication

We would like to dedicate this project to our parents and family who have been a constant source of inspiration and strength. They have provided us with their unwavering moral, spiritual, and emotional support, even during times when we felt like giving up. We would also like to dedicate this project to all the teachers at Future University who have played a special role in our personal and academic growth. Lastly, we would like to dedicate this project to our friends who have been there for us throughout this journey. We are grateful for their unwavering support. May Allah bless them all.

---

## ABSTRACT

Public transportation, particularly rail travel, is a vital part of the daily commute for a large segment of the population. Manual and semi-manual ticket booking processes at train stations create long queues, double-booking risks, and a poor customer experience. We have developed **Rehla**, a mobile application that digitizes the process of searching for train trips, selecting seats, entering passenger data, and completing bookings and payments, to help travelers and train operators overcome these challenges.

**Introduction:**
Passengers currently rely on physical counters or informal channels to book train tickets, which is time-consuming and error-prone. Our project aims to use mobile technology to streamline the ticket booking experience end-to-end.

**Problems:**
Manual booking makes it difficult for passengers to know real-time seat availability, to reserve a specific seat, and to keep track of their booking history. There is also a lack of a self-service channel for cancelling or reviewing past trips. The current process is not user-friendly, which increases the burden on station staff and passengers alike.

**Objectives:**
Our goal is to develop a mobile application that addresses the shortcomings of the traditional train ticket booking process. We aim to implement trip search by origin, destination, and date; a visual seat-selection interface; a passenger-information workflow that adapts to the number of passengers; secure account management; and a booking history and payment confirmation flow. The application aims to mitigate problems related to seat conflicts, lost booking records, and poor visibility into trip schedules, while enhancing the overall transparency of the booking process for both passengers and train operators.

---

## TABLE OF CONTENTS

1. Introduction .......................................................................................................... 1
   1.1 Background of the Study ............................................................................... 1
   &nbsp;&nbsp;&nbsp;1.1.1 Nature of the project ............................................................................ 1
   &nbsp;&nbsp;&nbsp;1.1.2 Site of the Project ................................................................................ 1
   1.2 Problem Statement ......................................................................................... 2
   &nbsp;&nbsp;&nbsp;1.2.1 General Problem .................................................................................. 2
   &nbsp;&nbsp;&nbsp;1.2.2 Specific Problems ................................................................................ 2
   1.3 Project Objectives .......................................................................................... 2
   &nbsp;&nbsp;&nbsp;1.3.1 General Objective ................................................................................ 2
   &nbsp;&nbsp;&nbsp;1.3.2 Specific Objectives .............................................................................. 3
   1.4 Significance of the Study ............................................................................... 3
   1.5 Scope and Limitation ...................................................................................... 3

2. Review of Related Studies ................................................................................... 4
   2.1 Related Study #1 ............................................................................................ 4
   2.2 Related Study #2 ............................................................................................ 5
   2.3 Related Study #3 ............................................................................................ 6

3. Technical Background ......................................................................................... 7
   3.1 Area of Application ........................................................................................ 7
   3.2 Software Methodology ................................................................................... 7
   3.3 System Architecture ....................................................................................... 8
   3.4 Resources Requirement ................................................................................. 9

4. Analysis and Design ........................................................................................... 11
   4.1 UML Design .................................................................................................. 11
   4.2 Database / Data Models .............................................................................. 13

5. Results and Discussions ................................................................................... 15
   5.1 Results and Discussions .............................................................................. 15
   5.2 Testing and Implementation ......................................................................... 16

6. Conclusion and Recommendation ................................................................... 18
   6.1 Conclusion .................................................................................................... 18
   6.2 Recommendation .......................................................................................... 18

7. Bibliography ......................................................................................................... 19

8. Appendices ........................................................................................................... 20
   8.1 User Manual .................................................................................................. 20
   8.2 Program Codes (Selected) .......................................................................... 26

---

# CHAPTER ONE
# INTRODUCTION

## 1.1 Background of the Study

This chapter is all about what the project is (**Nature of the project**), where it will take place (**Site of the project**), the problem we are trying to solve (**Problem statement**), what we hope to achieve (**Project objective**), why it's important (**Significance of the study**), and what we can and can't do with it (**Scope and limitation**).

### 1.1.1 Nature of the project

The proposed project, **Rehla**, aims to provide a solution for train ticket booking through the development of a cross-platform mobile application built with Flutter. The app allows passengers to search for available trips between two stations on a chosen date, view a visual map of train carriages and seats, select the specific seat(s) they want, enter passenger details for each seat, confirm the booking, and complete payment — all from their phone. By moving the booking process onto a mobile app, passengers benefit from a simplified, transparent, and self-service booking experience, while the train operator benefits from reduced queueing at station counters and a digital record of every booking.

### 1.1.2 Site of the project

The application targets intercity train travel, allowing passengers to book trips between the stations served by the train operator's network (e.g., major cities such as Cairo and Alexandria, used as reference stations in the current build). The application communicates with a backend REST API that manages stations, trains, trips, seat inventory, and bookings.

## 1.2 Problem Statement

### 1.2.1 General Problem

Passengers who want to travel by train currently depend on visiting a station counter, or on informal/manual coordination, to check trip availability and book a seat. This makes it difficult to know in advance which seats are still available, to guarantee a specific seat, and to keep a record of past and upcoming trips. Station staff, in turn, spend significant time processing bookings manually, which increases the risk of double-booking and lost records.

### 1.2.2 Specific Problems

1. Difficulty in knowing real-time seat availability for a given trip before arriving at the station.
2. Difficulty selecting and reserving a specific seat in a specific carriage.
3. Difficulty entering and validating passenger information for multiple passengers when booking as a group.
4. Difficulty tracking booking history, payment status, and trip details after a booking is made.
5. Lack of a self-service way to review and manage one's own profile and past bookings.

## 1.3 Project Objectives

### 1.3.1 General Objective

The aim of the project is to design and develop a mobile application, Rehla, exclusively for train ticket booking. The application offers a user-friendly interface to passengers, enabling them to search for trips, view seat maps, and complete a booking and payment in a few steps. The proposed solution streamlines communication between the passenger and the train operator's booking system, improving transparency and customer satisfaction.

### 1.3.2 Specific Objectives

1. To develop a REST API-backed system that stores station, train, trip, and seat information, enabling trip search by origin, destination, and date.
2. To create a mobile application that lets passengers browse available trips, view a carriage/seat map, and select one or more seats before booking.
3. To build a passenger-information workflow that adapts to the number of passengers being booked: a single passenger is offered a shortcut to reuse their own registered account data, while multiple passengers are guided through the process one at a time in a stepped flow.
4. To create account management features (registration, login, profile view, logout) so that passengers can manage their own data and view their booking history.
5. To implement a booking confirmation and payment confirmation flow, and a "My Bookings" section where passengers can review past and upcoming trips.

## 1.4 Significance of the Study

To the train operator, the project aims to reduce the operational burden of manual bookings at station counters, provide a digital record of every booking, and reduce the incidence of seat conflicts.

To the passenger, the project provides a self-service mobile experience to search, compare, and book train trips without needing to visit a station in advance, and to keep track of upcoming and past trips in one place.

To the researchers, it provides an opportunity to apply mobile application development skills — state management, REST API integration, and UX design for multi-step forms — to a real-world booking domain.

To future researchers, the project can serve as a reference for those exploring similar booking or reservation systems (e.g., bus, flight, or event ticketing), covering trip search, seat selection, and multi-passenger data collection patterns.

## 1.5 Scope and Limitation

The project focuses on the passenger-facing mobile booking experience: searching trips, selecting seats, entering passenger data, confirming bookings, and viewing booking history. The app's functionality is limited to ticket booking and payment confirmation, and does not extend to areas such as train scheduling/dispatch management, staff/admin back-office tools, or loyalty/rewards programs. Payment processing in the current build is limited to a payment confirmation step against the backend API, without integrating a third-party payment gateway.

---

# CHAPTER TWO
# REVIEW OF RELATED STUDIES

## 2.1 Related Study #1

**2.1.1 Title of reviewed study:** Bus Ticket Reservation and Seat Management Mobile Application

**2.1.2 Proponents:** (Reference student names not applicable — reviewed as a general reference system)

**2.1.3 Program and Year:** Bachelor of Science (Honors) in Information Technology

**2.1.4 Abstract:** The system focuses on allowing passengers to search for available bus trips, view seat availability on a bus map, and reserve a seat before travel. It generates a digital ticket and stores the booking history for each user.

**2.1.5 Synthesis (Similarities and Differences)**

*Similarities:* Both systems allow the user to search for a trip between an origin and destination, visually select an available seat, and confirm a booking that is stored for later reference.

*Differences:* The old system focuses on a single vehicle type (bus) with a simple row/seat layout, while Rehla models trips composed of multiple train carriages, each with its own seat map, and supports collecting passenger information per seat rather than a single booking-wide passenger record.

## 2.2 Related Study #2

**2.2.1 Title of reviewed study:** Online Flight Booking and Passenger Management System

**2.2.2 Program and Year:** Bachelor of Science (Honors) in Information Technology

**2.2.3 Abstract:** The system allows users to search flights by origin, destination, and date, select a fare class, and enter passenger details for each traveler before completing payment. It supports multiple passengers per booking.

**2.2.4 Synthesis (Similarities and Differences)**

*Similarities:* Both systems support multi-passenger bookings, collecting a name, identifying document number, and contact information for each traveler, and both conclude with a payment/confirmation step.

*Differences:* The reviewed system requires passengers to fill in every traveler's form regardless of count, whereas Rehla differentiates the experience by passenger count — offering a "use my registered data" shortcut when there is a single passenger, and a step-by-step per-passenger flow (rather than one long stacked form) when there is more than one passenger, to reduce the perceived complexity of the form.

## 2.3 Related Study #3

**2.3.1 Title of reviewed study:** Event Ticketing Mobile Application with Seat Selection

**2.3.2 Program and Year:** Bachelor of Science (Honors) in Information Technology

**2.3.3 Abstract:** The system provides a visual venue map from which users can select one or more seats for an event, and complete checkout with attendee details and payment.

**2.3.4 Synthesis (Similarities and Differences)**

*Similarities:* Both systems provide a graphical seat map to select seats interactively rather than by seat number entry, and both track a booking status (e.g., confirmed/paid) after checkout.

*Differences:* The reviewed system is built for one-off events with a flat venue map, while Rehla is designed around recurring scheduled trips (searchable by date) and a carriage-based seat structure specific to trains, along with a dedicated booking-history and booking-details screen for reviewing past travel.

---

# CHAPTER THREE
# TECHNICAL BACKGROUND

## 3.1 Area of Application

**Mobile Application**

The project idea is to develop a mobile application that facilitates and helps passengers search, book, and manage train trips effectively and efficiently, from a single phone screen.

**Backend/Web Service**

A backend REST API service is used to store and serve station, train, trip, seat, and booking data. The API is hosted on a server and accessed by the mobile application over HTTP, using token-based authentication so that requests can be made securely from any device with an internet connection.

## 3.2 Software Methodology

**Agile Methodology**

Agile methodology is a software development approach that emphasizes the importance of iteration, collaboration, and flexibility. It involves continuous testing and revising throughout the application's development cycle, with a focus on delivering working features early and often. Screens for search, seat selection, passenger data entry, booking confirmation, payment, and booking history were built and refined iteratively, with UI/UX adjustments (such as the stepped passenger-entry flow for multiple passengers) made in response to review and testing.

## 3.3 System Architecture

The application follows a client-server architecture:

- **Client (Flutter mobile app):** Organized using the Provider state-management pattern. The `providers/` layer (`AuthProvider`, `TripProvider`, `BookingProvider`, `BookingsHistoryProvider`) holds application state and exposes it to the UI via `ChangeNotifier`. The `screens/` layer contains the UI, organized by feature area (`auth`, `booking`, `bookings`, `trips`, `profile`). The `services/` layer (`ApiClient`, `AuthService`, `TripService`, `BookingService`) is responsible for all HTTP communication with the backend.
- **Backend (REST API):** Exposes endpoints for authentication (`/login`, `/register`, `/me`, `/logout`), stations and trip search, seat maps, and booking/payment operations. Responses are returned as JSON and mapped into the app's data models (`models/models.dart`).
- **Communication:** The mobile client communicates with the backend over HTTP using a bearer token obtained at login, attached to every authenticated request.

## 3.4 Resources Requirement

### 3.4.1 Resources Requirement for Development

**3.4.1.1 Hardware**

**Table 3.1 Hardware requirement for development**

FOR PC:

| Hardware | Specification |
|---|---|
| Processor | Intel Core i5 or higher |
| RAM | 8GB or higher |
| Hard disk | 256GB or higher |

FOR MOBILE PHONE:

| Hardware | Specification |
|---|---|
| Processor | 1.3GHz or higher |
| RAM | 2GB or higher |
| Internal storage | 16GB or higher |

**3.4.1.2 Software**

**Table 3.2 Software requirement for development**

FOR PC:

| Software | Specification |
|---|---|
| Operating system | Windows 11 |
| IDE | Visual Studio Code |
| Framework | Flutter (Dart SDK ^3.9.2) |
| State management | Provider (^6.1.5) |
| HTTP client | http package (^1.6.0) |
| Backend | REST API (JSON over HTTP) |

FOR MOBILE PHONE:

| Software | Specification |
|---|---|
| Operating system | Android 8.0+ / iOS 13+ |

### 3.4.2 Resources Requirement for Deployment

The application is deployed as a compiled Flutter mobile build (APK for Android / IPA for iOS), while the backend REST API is deployed on a server reachable over the internet, so that the mobile app can search trips, book seats, and manage bookings from any location with network connectivity.

---

# CHAPTER FOUR
# ANALYSIS AND DESIGN

## 4.1 UML Design

### 4.1.1 Use Case Diagram

The main actor of the system is the **Passenger (registered user)**. Key use cases include:

- Register / Login / Logout
- Search Trips (by origin station, destination station, date, passenger count)
- View Trip Results
- Select Seat(s) on Carriage Map
- Enter Passenger Data (single-passenger "use my data" shortcut, or stepped multi-passenger flow)
- Confirm Booking
- Confirm Payment
- View My Bookings / Booking Details
- View and Manage Profile

*(Figure 4.1 — Use Case Diagram: Passenger actor connected to the use cases listed above, all contained within the "Rehla" system boundary.)*

### 4.1.2 Activity Diagram

**4.1.2.1 Booking Activity (Passenger)**

Login → Home (search form: origin, destination, date, passenger count) → Trip Results → Select Trip → Seat Selection (select N seats matching passenger count) → Passenger Form:
- If passenger count = 1 → show "use my registered data" option → fill/confirm data → Continue
- If passenger count > 1 → stepped form, one passenger at a time, with a progress indicator → Continue on each step → last step submits

→ Booking Confirmation → Payment Confirmation → Booking appears in "My Bookings".

**4.1.2.2 Account Activity**

Login/Register → Home → (Profile icon) → Profile Screen (view name, email, phone, national ID) → Logout (confirmation dialog) → Login Screen.

## 4.2 Database / Data Models

The application does not embed a local database; all persistent data is owned by the backend REST API and consumed by the Flutter app through typed Dart model classes (`lib/models/models.dart`). The key entities are:

**User**
| Field | Type |
|---|---|
| id | int |
| name | String |
| email | String |
| phone | String |
| nationalId | String |
| role | String |

**Station**
| Field | Type |
|---|---|
| id | int |
| name | String |
| city | String |

**Trip**
| Field | Type |
|---|---|
| id | int |
| origin | Station |
| destination | Station |
| train | Train |
| departureTime | String |
| arrivalTime | String |
| durationMinutes | int |
| price | double |

**CarriageSection / Seat**
Represents a train carriage and its seat layout, used to render the seat-selection screen and to track which seats are already booked for a given trip.

**Booking / Passenger**
| Field | Type |
|---|---|
| id | int |
| trip | Trip |
| passengers | List\<Passenger\> |
| status | String |
| statusLabel | String |

Each `Passenger` record stores the seat reference (seat id, seat number, carriage name), the passenger's name, national ID, and phone number, entered during the passenger-form step of booking.

The client communicates with the backend via `ApiClient`, which attaches the authenticated user's bearer token to every request and exposes typed methods used by `AuthService`, `TripService`, and `BookingService` to fetch and submit this data.

---

# CHAPTER FIVE
# RESULTS AND DISCUSSIONS

## 5.1 Results and Discussions

**1. Trip Search and Discovery**
- *Result:* Passengers can search for trips by selecting an origin and destination station and a travel date, and immediately see a list of matching trips with price and duration.
- *Discussion:* Pre-selecting sensible default stations and showing "popular destinations" on the home screen reduced the number of steps needed to start a search.

**2. Seat Selection**
- *Result:* The seat-selection screen displays carriages and individual seats, allowing the passenger to pick the exact seat(s) they want, matching the passenger count chosen during search.
- *Discussion:* A visual seat map was found to be clearer than a plain seat-number entry field, reducing booking errors.

**3. Adaptive Passenger Data Entry**
- *Result:* For a single passenger, the app offers a one-tap "use your registered data" action that fills the name, national ID, and phone fields from the logged-in account. For multiple passengers, the form was changed from a single scrollable list of stacked forms into a stepped flow — one passenger per screen, with a step indicator and "next passenger" navigation.
- *Discussion:* Splitting multi-passenger entry into discrete steps made the process feel shorter and reduced the chance of leaving a field empty on a passenger further down a long stacked form.

**4. Booking and Payment Confirmation**
- *Result:* After passenger data is validated, the booking is created and the user is guided through a payment confirmation screen before the trip appears in "My Bookings."
- *Discussion:* Splitting booking creation from payment confirmation made it possible to show the user a clear summary before finalizing payment.

**5. Booking History and Profile Management**
- *Result:* The "My Bookings" screen lists past and upcoming trips with status, and a dedicated Profile screen shows the account's registered information with a logout option.
- *Discussion:* Centralizing this information in one place removed the need for the user to remember booking details manually.

## 5.2 Testing and Implementation

**Testing:**
Software testing is an essential process that involves examining the artifacts and behavior of a software product to ensure it meets the desired quality standards. This process typically involves validation and verification, aimed at identifying any defects, bugs, or errors that may affect the software's functionality or performance.

**Alpha Testing:** Performed internally during development, after each feature (search, seat selection, passenger form, booking, payment, history, profile) was implemented, to confirm it behaved as expected before being considered feature-complete.

**Beta Testing:** Conducted with real or representative users navigating the full booking journey — from searching a trip to seeing it appear in their booking history — to confirm the flow was understandable and free of blocking issues.

### 5.2.1 Alpha and Beta Test Results

**5.2.1.1 Alpha Test Result**
Each screen was tested after its implementation using Flutter's static analysis (`flutter analyze`) and manual interaction on an emulator/device, confirming that navigation between the search, results, seat-selection, passenger-form, confirmation, and payment screens worked without runtime errors.

**5.2.1.2 Beta Test Result**
Users reported that the trip search and seat selection were intuitive, and that the stepped multi-passenger form was easier to complete than a single long form. The "use my registered data" option for single-passenger bookings was well received as a time-saving shortcut.

### 5.2.2 Acceptability Result

**5.2.2.1 Acceptability Test**
The booking flow — search, select seats, enter passenger data, confirm, pay, and review in booking history — was found to be complete and usable end-to-end, indicating the application is ready for further field testing with real train operator data.

---

# CHAPTER SIX
# CONCLUSION AND RECOMMENDATION

## 6.1 Conclusion

- **Effective Features:** The app provides an end-to-end train booking journey — trip search, seat selection, adaptive passenger data entry, booking confirmation, payment confirmation, and booking history — addressing the core needs of a passenger booking a train ticket.
- **User Satisfaction:** The adaptive passenger-entry experience (single-passenger shortcut vs. stepped multi-passenger flow) was highlighted as a key usability improvement over a single, one-size-fits-all form.
- **Readiness for Further Development:** The core booking journey is functional against a REST API backend, providing a solid foundation for further testing and real-world train operator integration.

## 6.2 Recommendation

- **Continuous Improvement:** Establish a feedback loop with real passengers to keep refining the booking flow as usage grows.
- **Payment Gateway Integration:** Integrate a real payment gateway (e.g., card or mobile wallet) instead of the current payment-confirmation step, to support end-to-end online payment.
- **Notifications:** Add push notifications for booking confirmation, upcoming trip reminders, and schedule changes.
- **Admin/Operator Tooling:** Extend the system with a companion interface for train operators to manage trips, seat inventory, and view booking reports.

---

# CHAPTER SEVEN
# BIBLIOGRAPHY

- https://flutter.dev
- https://dart.dev
- https://pub.dev/packages/provider
- https://pub.dev/packages/http
- https://pub.dev/packages/shared_preferences
- https://pub.dev/packages/intl
- https://pub.dev/packages/google_fonts
- https://pub.dev/packages/qr_flutter
- https://stackoverflow.com
- https://github.com

---

# CHAPTER EIGHT
# APPENDICES

## 8.1 User Manual

### Login and Registration

On first launch, the app shows a **Login** screen. Passengers who do not yet have an account can navigate to the **Register** screen and provide their name, email, phone number, national ID, and password to create an account. Once authenticated, the app stores a session token so the passenger does not need to log in again on every launch.

### Home Screen

After logging in, the passenger lands on the **Home** screen, which shows:
- A greeting and the passenger's name.
- A search card to choose the origin and destination stations, the travel date, and the number of passengers.
- A "Popular Destinations" section with quick-search suggestions.
- An "Upcoming Trip" card showing the passenger's next confirmed booking, if any.
- A bottom navigation bar with **Home**, **My Trips**, **Offers**, and **My Account** tabs.

### Searching for Trips

The passenger selects an origin station and a destination station (tapping either opens a station picker), chooses a travel date, and sets the number of passengers, then taps **"ابحث عن القطارات" (Search for Trains)**. The app navigates to the **Trip Results** screen, listing matching trips with departure/arrival times, duration, and price.

### Seat Selection

Selecting a trip opens the **Seat Selection** screen, which displays the train's carriages and their seats. The passenger taps on available seats until the number of selected seats matches the passenger count chosen during search, then proceeds to the passenger form.

### Passenger Data Entry

- **Single passenger:** The passenger form shows one card with a **"استخدم بياناتك المسجلة" (Use your registered data)** button that automatically fills the name, national ID, and phone fields from the logged-in account; the passenger can still edit any field before continuing.
- **Multiple passengers:** The screen switches to a stepped flow — one passenger's form per screen, with a progress indicator ("الراكب 1 من 2", etc.) at the top. The passenger fills in the current traveler's details and taps **"الراكب التالي" (Next Passenger)** to move on, or **"رجوع" (Back)** to revisit the previous passenger. On the last passenger, the button becomes **"التالي" (Next)** and proceeds to booking confirmation.

### Booking and Payment Confirmation

After all passenger data is validated, the app shows a **Booking Confirmation** screen summarizing the trip and passengers, followed by a **Payment Confirmation** screen to finalize the booking.

### My Bookings

The **My Trips** tab (or the "حجوزاتي" menu item) opens the **My Bookings** screen, listing the passenger's past and upcoming bookings with their status. Tapping a booking opens **Booking Details** with the full trip and passenger information.

### Profile / My Account

The **My Account** tab (or "حسابي" menu item) opens the **Profile** screen, showing the passenger's name, email, phone number, and national ID, along with a **Logout** button that asks for confirmation before signing the passenger out and returning to the Login screen.

## 8.2 Program Codes (Selected)

The following excerpts illustrate key parts of the implementation. The full source is organized under `lib/`:

- `lib/main.dart` — app entry point, `MaterialApp` route table, and theme definition.
- `lib/providers/` — `AuthProvider`, `TripProvider`, `BookingProvider`, `BookingsHistoryProvider` (state management via `ChangeNotifier`).
- `lib/services/` — `ApiClient`, `AuthService`, `TripService`, `BookingService` (REST API integration).
- `lib/models/models.dart` — data models (`User`, `Station`, `Trip`, `Booking`, `Passenger`, etc.).
- `lib/screens/` — feature screens: `auth/`, `trips/`, `booking/`, `bookings/`, `profile/`, and `home_screen.dart`.

**Adaptive passenger-entry logic** (`lib/screens/booking/passenger_form_screen.dart`):

```dart
final isMultiple = bookingProvider.passengers.length > 1;
return Column(
  children: [
    _buildHeader(context, primary),
    if (isMultiple) _buildStepIndicator(bookingProvider, primary),
    Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            if (isMultiple)
              _buildCurrentStepForm(context, bookingProvider, primary)
            else
              ..._buildPassengerForms(context, bookingProvider, primary),
          ],
        ),
      ),
    ),
    isMultiple
        ? _buildSteppedBottomBar(context, bookingProvider, primary)
        : _buildBottomBar(context, bookingProvider, primary),
  ],
);
```

**"Use my registered data" shortcut:**

```dart
void _useMyData(int seatId) {
  final user = context.read<AuthProvider>().user;
  if (user == null) return;
  setState(() {
    _nameControllers[seatId]!.text = user.name;
    _nationalIdControllers[seatId]!.text = user.nationalId;
    _phoneControllers[seatId]!.text = user.phone;
  });
}
```

**Route table** (`lib/main.dart`):

```dart
onGenerateRoute: (settings) {
  switch (settings.name) {
    case '/login': return MaterialPageRoute(builder: (_) => const LoginScreen());
    case '/register': return MaterialPageRoute(builder: (_) => const RegisterScreen());
    case '/home': return MaterialPageRoute(builder: (_) => const HomeScreen());
    case '/search_trips': return MaterialPageRoute(builder: (_) => const SearchTripsScreen());
    case '/trip_results': return MaterialPageRoute(builder: (_) => const TripResultsScreen());
    case '/seat_selection':
      final trip = settings.arguments as Trip;
      return MaterialPageRoute(builder: (_) => SeatSelectionScreen(trip: trip));
    case '/passenger_form': return MaterialPageRoute(builder: (_) => const PassengerFormScreen());
    case '/booking_confirmation': return MaterialPageRoute(builder: (_) => const BookingConfirmationScreen());
    case '/payment_confirmation':
      final booking = settings.arguments as Booking;
      return MaterialPageRoute(builder: (_) => PaymentConfirmationScreen(booking: booking));
    case '/my_bookings': return MaterialPageRoute(builder: (_) => const MyBookingsScreen());
    case '/booking_details':
      final booking = settings.arguments as Booking;
      return MaterialPageRoute(builder: (_) => BookingDetailsScreen(booking: booking));
    case '/profile': return MaterialPageRoute(builder: (_) => const ProfileScreen());
    default: return MaterialPageRoute(builder: (_) => const HomeScreen());
  }
}
```
