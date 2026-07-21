class User {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String nationalId;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.nationalId,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      nationalId: json['national_id'] ?? '',
      role: json['role'] ?? 'user',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'national_id': nationalId,
      'role': role,
    };
  }
}

class Station {
  final int id;
  final String name;
  final String code;
  final String city;

  Station({
    required this.id,
    required this.name,
    required this.code,
    required this.city,
  });

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      city: json['city'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'city': city,
    };
  }
}

class Train {
  final int id;
  final String name;
  final String code;
  final String type; // express, regular

  Train({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
  });

  factory Train.fromJson(Map<String, dynamic> json) {
    return Train(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      type: json['type'] ?? 'regular',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'type': type,
    };
  }
}

class Trip {
  final int id;
  final String departureTime;
  final String arrivalTime;
  final String departureTimeLabel;
  final int durationMinutes;
  final double price;
  final String status; // scheduled, departed, arrived, cancelled
  final Station origin;
  final Station destination;
  final Train train;
  final int availableSeats;

  Trip({
    required this.id,
    required this.departureTime,
    required this.arrivalTime,
    required this.departureTimeLabel,
    required this.durationMinutes,
    required this.price,
    required this.status,
    required this.origin,
    required this.destination,
    required this.train,
    required this.availableSeats,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] ?? 0,
      departureTime: json['departure_time'] ?? '',
      arrivalTime: json['arrival_time'] ?? '',
      departureTimeLabel: json['departure_time_label'] ?? '',
      durationMinutes: json['duration_minutes'] ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'scheduled',
      origin: Station.fromJson(json['origin'] ?? {}),
      destination: Station.fromJson(json['destination'] ?? {}),
      train: Train.fromJson(json['train'] ?? {}),
      availableSeats: json['available_seats'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'departure_time': departureTime,
      'arrival_time': arrivalTime,
      'departure_time_label': departureTimeLabel,
      'duration_minutes': durationMinutes,
      'price': price,
      'status': status,
      'origin': origin.toJson(),
      'destination': destination.toJson(),
      'train': train.toJson(),
      'available_seats': availableSeats,
    };
  }
}

class CarriageSection {
  final int id;
  final String name;
  final String classType; // economy, business, first
  final String classLabel;
  final double price;
  final List<Seat> seats;

  CarriageSection({
    required this.id,
    required this.name,
    required this.classType,
    required this.classLabel,
    required this.price,
    required this.seats,
  });

  factory CarriageSection.fromJson(Map<String, dynamic> json) {
    var seatList = json['seats'] as List? ?? [];
    return CarriageSection(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      classType: json['class'] ?? 'economy',
      classLabel: json['class_label'] ?? 'الدرجة الاقتصادية',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      seats: seatList.map((s) => Seat.fromJson(s)).toList(),
    );
  }
}

class Seat {
  final int id;
  final String seatNumber;
  final bool isBooked;

  Seat({
    required this.id,
    required this.seatNumber,
    required this.isBooked,
  });

  factory Seat.fromJson(Map<String, dynamic> json) {
    return Seat(
      id: json['id'] ?? 0,
      seatNumber: json['seat_number'] ?? '',
      isBooked: json['is_booked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seat_number': seatNumber,
      'is_booked': isBooked,
    };
  }
}

class Ticket {
  final int id;
  final String ticketNumber;
  final String qrToken;
  final String status; // valid, used, cancelled
  final String statusLabel;
  final String? checkedInAt;

  Ticket({
    required this.id,
    required this.ticketNumber,
    required this.qrToken,
    required this.status,
    required this.statusLabel,
    this.checkedInAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] ?? 0,
      ticketNumber: json['ticket_number'] ?? '',
      qrToken: json['qr_token'] ?? '',
      status: json['status'] ?? 'valid',
      statusLabel: json['status_label'] ?? 'صالحة',
      checkedInAt: json['checked_in_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_number': ticketNumber,
      'qr_token': qrToken,
      'status': status,
      'status_label': statusLabel,
      'checked_in_at': checkedInAt,
    };
  }
}

class Passenger {
  final int id;
  final int seatId;
  final String name;
  final String nationalId;
  final String phone;
  final double price;
  final Ticket? ticket;
  final String? seatNumber;
  final String? carriageName;

  Passenger({
    required this.id,
    required this.seatId,
    required this.name,
    required this.nationalId,
    required this.phone,
    required this.price,
    this.ticket,
    this.seatNumber,
    this.carriageName,
  });

  factory Passenger.fromJson(Map<String, dynamic> json) {
    return Passenger(
      id: json['id'] ?? 0,
      seatId: json['seat_id'] ?? 0,
      name: json['name'] ?? '',
      nationalId: json['national_id'] ?? '',
      phone: json['phone'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      ticket: json['ticket'] != null ? Ticket.fromJson(json['ticket']) : null,
      seatNumber: json['seat_number'],
      carriageName: json['carriage_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seat_id': seatId,
      'name': name,
      'national_id': nationalId,
      'phone': phone,
      'price': price,
      if (ticket != null) 'ticket': ticket!.toJson(),
      if (seatNumber != null) 'seat_number': seatNumber,
      if (carriageName != null) 'carriage_name': carriageName,
    };
  }
}

class Payment {
  final double amount;
  final String method;
  final String status; // pending, paid, refunded, failed
  final String statusLabel;
  final String? transactionId;
  final String? paidAt;

  Payment({
    required this.amount,
    required this.method,
    required this.status,
    required this.statusLabel,
    this.transactionId,
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: json['method'] ?? 'dummy',
      status: json['status'] ?? 'pending',
      statusLabel: json['status_label'] ?? 'قيد الانتظار',
      transactionId: json['transaction_id'],
      paidAt: json['paid_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'method': method,
      'status': status,
      'status_label': statusLabel,
      'transaction_id': transactionId,
      'paid_at': paidAt,
    };
  }
}

class Booking {
  final int id;
  final String reference;
  final String status; // pending, confirmed, cancelled
  final String statusLabel;
  final double totalAmount;
  final String createdAt;
  final String? cancelledAt;
  final Trip trip;
  final List<Passenger> passengers;
  final Payment payment;

  Booking({
    required this.id,
    required this.reference,
    required this.status,
    required this.statusLabel,
    required this.totalAmount,
    required this.createdAt,
    this.cancelledAt,
    required this.trip,
    required this.passengers,
    required this.payment,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    var passengerList = json['passengers'] as List? ?? [];
    return Booking(
      id: json['id'] ?? 0,
      reference: json['reference'] ?? '',
      status: json['status'] ?? 'pending',
      statusLabel: json['status_label'] ?? 'قيد الانتظار',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] ?? '',
      cancelledAt: json['cancelled_at'],
      trip: Trip.fromJson(json['trip'] ?? {}),
      passengers: passengerList.map((p) => Passenger.fromJson(p)).toList(),
      payment: Payment.fromJson(json['payment'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference': reference,
      'status': status,
      'status_label': statusLabel,
      'total_amount': totalAmount,
      'created_at': createdAt,
      'cancelled_at': cancelledAt,
      'trip': trip.toJson(),
      'passengers': passengers.map((p) => p.toJson()).toList(),
      'payment': payment.toJson(),
    };
  }
}
