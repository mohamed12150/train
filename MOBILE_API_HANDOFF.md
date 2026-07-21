# Mobile API Handoff

هذا الملف للمبرمج المسؤول عن تطبيق Flutter، وفيه ملخص سريع لقاعدة البيانات وواجهات الـ API الجاهزة داخل الـ backend.

## معلومات عامة

- Base URL المحلي غالباً:
  - `http://192.168.8.118:8080/api`
- المصادقة المستخدمة:
  - `Laravel Sanctum`
- بعد `login` أو `register` يتم إرجاع `token`
- كل الطلبات المحمية تحتاج Header:

```http
Authorization: Bearer YOUR_TOKEN
Accept: application/json
Content-Type: application/json
```

## ملخص قاعدة البيانات

## 1. users

يمثل المستخدمين والعملاء والإدارة.

أهم الحقول:

- `id`
- `name`
- `email`
- `phone`
- `national_id`
- `role` = `admin | user`
- `password`

العلاقات:

- المستخدم لديه عدة `bookings`

## 2. stations

يمثل المحطات.

أهم الحقول:

- `id`
- `name`
- `code`
- `city`
- `is_active`

## 3. trains

يمثل القطارات.

أهم الحقول:

- `id`
- `name`
- `code`
- `type` = `express | regular`
- `is_active`

العلاقات:

- القطار لديه عدة `carriages`
- القطار لديه عدة `trips`

## 4. carriages

يمثل عربات القطار.

أهم الحقول:

- `id`
- `train_id`
- `name`
- `class` = `economy | business | first`
- `price_multiplier`
- `is_active`

العلاقات:

- العربة تتبع `train`
- العربة لديها عدة `seats`

## 5. seats

يمثل المقاعد داخل العربة.

أهم الحقول:

- `id`
- `carriage_id`
- `seat_number`
- `is_active`

العلاقات:

- المقعد يتبع `carriage`

## 6. routes

يمثل مسار بين محطتين.

أهم الحقول:

- `id`
- `origin_station_id`
- `destination_station_id`
- `distance_km`
- `duration_minutes`
- `base_price`
- `is_active`

العلاقات:

- المسار يتبع `originStation`
- المسار يتبع `destinationStation`
- المسار لديه عدة `trips`

## 7. trips

يمثل الرحلات الفعلية في تاريخ ووقت معين.

أهم الحقول:

- `id`
- `route_id`
- `train_id`
- `departure_time`
- `arrival_time`
- `price`
- `status` = `scheduled | departed | arrived | cancelled`

العلاقات:

- الرحلة تتبع `route`
- الرحلة تتبع `train`
- الرحلة لديها عدة `bookings`

## 8. bookings

يمثل الحجز الرئيسي للمستخدم.

أهم الحقول:

- `id`
- `user_id`
- `trip_id`
- `reference`
- `status` = `pending | confirmed | cancelled`
- `total_amount`
- `cancelled_at`

العلاقات:

- الحجز يتبع `user`
- الحجز يتبع `trip`
- الحجز لديه عدة `passengers`
- الحجز لديه `payment`
- الحجز لديه عدة `tickets`

## 9. passengers

يمثل الراكب داخل الحجز.

أهم الحقول:

- `id`
- `booking_id`
- `seat_id`
- `name`
- `national_id`
- `phone`
- `price`

العلاقات:

- الراكب يتبع `booking`
- الراكب يتبع `seat`
- الراكب لديه `ticket`

## 10. payments

يمثل الدفع المرتبط بالحجز.

أهم الحقول:

- `id`
- `booking_id`
- `amount`
- `method`
- `status` = `pending | paid | refunded | failed`
- `transaction_id`
- `paid_at`

العلاقات:

- الدفع يتبع `booking`

## 11. tickets

يمثل التذكرة الإلكترونية.

أهم الحقول:

- `id`
- `booking_id`
- `passenger_id`
- `ticket_number`
- `qr_token`
- `status` = `valid | used | cancelled`
- `checked_in_at`

العلاقات:

- التذكرة تتبع `booking`
- التذكرة تتبع `passenger`

## تسلسل العمل داخل النظام

التدفق الحالي للموبايل:

1. المستخدم يسجل أو يعمل `login`
2. يجيب المحطات من `GET /stations`
3. يبحث عن الرحلات من `GET /trips/search`
4. يعرض تفاصيل رحلة أو المقاعد
5. ينشئ حجز من `POST /bookings`
6. ينفذ دفع تجريبي من `POST /bookings/{booking}/pay`
7. يستلم الحجز مؤكداً ومعه التذاكر
8. يقدر يعرض حجوزاته السابقة من `GET /bookings`
9. يقدر يلغي الحجز من `POST /bookings/{booking}/cancel`

## ملاحظات مهمة للمبرمج

- الحجز أولاً ينشأ بحالة `pending`
- بعد الدفع يصبح `confirmed`
- التذاكر لا تُنشأ إلا بعد الدفع
- `qr_token` موجود داخل التذكرة بعد الدفع
- المقعد يجب أن يكون تابعاً لنفس قطار الرحلة
- لا يمكن حجز مقعد محجوز مسبقاً
- لا يمكن إلغاء الحجز قبل أقل من 3 ساعات من موعد الانطلاق

## الـ API الجاهزة

## 1. Register

`POST /register`

Body:

```json
{
  "name": "Ahmed",
  "email": "ahmed@test.com",
  "phone": "01111111111",
  "national_id": "29001011234567",
  "password": "password",
  "password_confirmation": "password"
}
```

Response:

```json
{
  "user": {
    "id": 1,
    "name": "Ahmed",
    "email": "ahmed@test.com",
    "phone": "01111111111",
    "national_id": "29001011234567",
    "role": "user"
  },
  "token": "..."
}
```

## 2. Login

`POST /login`

Body:

```json
{
  "email": "user@trip.test",
  "password": "password"
}
```

Response:

```json
{
  "user": {
    "id": 2,
    "name": "أحمد السعيد",
    "email": "user@trip.test",
    "phone": "01111111111",
    "national_id": "29001011234567",
    "role": "user"
  },
  "token": "..."
}
```

## 3. Current User

`GET /me`

Auth required: `Yes`

Response:

```json
{
  "user": {
    "id": 2,
    "name": "أحمد السعيد",
    "email": "user@trip.test",
    "phone": "01111111111",
    "national_id": "29001011234567",
    "role": "user"
  }
}
```

## 4. Logout

`POST /logout`

Auth required: `Yes`

Response:

```json
{
  "message": "تم تسجيل الخروج بنجاح."
}
```

## 5. Stations List

`GET /stations`

Response:

```json
{
  "data": [
    {
      "id": 1,
      "name": "محطة مصر (القاهرة)",
      "code": "CAI",
      "city": "القاهرة"
    }
  ]
}
```

## 6. Search Trips

`GET /trips/search?origin_station_id=1&destination_station_id=2&date=2026-07-15`

Response مختصر:

```json
{
  "data": [
    {
      "id": 1,
      "departure_time": "2026-07-15T08:00:00+00:00",
      "arrival_time": "2026-07-15T10:30:00+00:00",
      "departure_time_label": "الأربعاء 15 يوليو 2026 - 08:00 AM",
      "duration_minutes": 150,
      "price": 90,
      "status": "scheduled",
      "origin": {
        "id": 1,
        "name": "محطة مصر (القاهرة)",
        "code": "CAI",
        "city": "القاهرة"
      },
      "destination": {
        "id": 2,
        "name": "محطة الإسكندرية",
        "code": "ALX",
        "city": "الإسكندرية"
      },
      "train": {
        "id": 1,
        "name": "قطار VIP المكيّف",
        "code": "TR-901",
        "type": "express"
      },
      "available_seats": 60
    }
  ]
}
```

## 7. Trip Details

`GET /trips/{trip}`

مثال:

`GET /trips/1`

يرجع تفاصيل الرحلة بنفس البنية تقريباً.

## 8. Trip Seats

`GET /trips/{trip}/seats`

مثال:

`GET /trips/1/seats`

Response:

```json
{
  "data": [
    {
      "id": 1,
      "name": "عربة 1 - أولى",
      "class": "first",
      "class_label": "الدرجة الأولى",
      "price": 135,
      "seats": [
        {
          "id": 1,
          "seat_number": "1A",
          "is_booked": false
        }
      ]
    }
  ]
}
```

## 9. Create Booking

`POST /bookings`

Auth required: `Yes`

Body:

```json
{
  "trip_id": 1,
  "passengers": [
    {
      "seat_id": 1,
      "name": "Ahmed Ali",
      "national_id": "29001011234567",
      "phone": "01111111111"
    },
    {
      "seat_id": 2,
      "name": "Sara Mohamed",
      "national_id": "29801011234567",
      "phone": "01222222222"
    }
  ]
}
```

Response:

```json
{
  "data": {
    "id": 1,
    "reference": "BK260714ABC12",
    "status": "pending",
    "status_label": "قيد الانتظار",
    "total_amount": 270,
    "created_at": "2026-07-14T10:00:00+00:00",
    "cancelled_at": null,
    "trip": {},
    "passengers": [],
    "payment": {
      "amount": 270,
      "method": "dummy",
      "status": "pending",
      "status_label": "قيد الانتظار",
      "transaction_id": null,
      "paid_at": null
    }
  }
}
```

## 10. My Bookings

`GET /bookings`

Auth required: `Yes`

يرجع كل حجوزات المستخدم الحالي.

## 11. Booking Details

`GET /bookings/{booking}`

Auth required: `Yes`

يرجع تفاصيل الحجز مع:

- بيانات الرحلة
- بيانات الركاب
- بيانات المقاعد
- التذاكر إن وجدت
- حالة الدفع

## 12. Pay Booking

`POST /bookings/{booking}/pay`

Auth required: `Yes`

هذا دفع تجريبي.

Response:

```json
{
  "message": "تم الدفع وتأكيد الحجز بنجاح.",
  "data": {
    "id": 1,
    "reference": "BK260714ABC12",
    "status": "confirmed",
    "status_label": "مؤكد",
    "total_amount": 270,
    "trip": {},
    "passengers": [
      {
        "id": 1,
        "name": "Ahmed Ali",
        "ticket": {
          "id": 1,
          "ticket_number": "TKT-BK260714ABC12-1",
          "qr_token": "random_token_here",
          "status": "valid",
          "status_label": "صالحة",
          "checked_in_at": null
        }
      }
    ],
    "payment": {
      "amount": 270,
      "method": "dummy",
      "status": "paid",
      "status_label": "مدفوع",
      "transaction_id": "TXN-XXXXXXXXXXXX",
      "paid_at": "2026-07-14T10:05:00+00:00"
    }
  }
}
```

## 13. Cancel Booking

`POST /bookings/{booking}/cancel`

Auth required: `Yes`

ملاحظات:

- لا يمكن إلغاء الحجز إذا بقي أقل من 3 ساعات على الانطلاق
- إذا كان الدفع تم، يتم تحويل حالة الدفع إلى `refunded`
- التذاكر تتحول إلى `cancelled`

Response:

```json
{
  "message": "تم إلغاء الحجز بنجاح.",
  "data": {
    "id": 1,
    "reference": "BK260714ABC12",
    "status": "cancelled",
    "status_label": "ملغي"
  }
}
```

## أكواد الحالات المستخدمة

## booking.status

- `pending`
- `confirmed`
- `cancelled`

## payment.status

- `pending`
- `paid`
- `refunded`
- `failed`

## ticket.status

- `valid`
- `used`
- `cancelled`

## trip.status

- `scheduled`
- `departed`
- `arrived`
- `cancelled`

## train.type

- `express`
- `regular`

## carriage.class

- `economy`
- `business`
- `first`

## بيانات تجريبية

من الـ seeder الحالي:

- Admin:
  - `admin@trip.test`
  - `password`
- User:
  - `user@trip.test`
  - `password`

## ملفات مهمة للمبرمج

- [routes/api.php](/Users/ahmedelsaeed/Desktop/trip%20app/backend/routes/api.php)
- [app/Http/Controllers/Api/AuthController.php](/Users/ahmedelsaeed/Desktop/trip%20app/backend/app/Http/Controllers/Api/AuthController.php)
- [app/Http/Controllers/Api/TripController.php](/Users/ahmedelsaeed/Desktop/trip%20app/backend/app/Http/Controllers/Api/TripController.php)
- [app/Http/Controllers/Api/BookingController.php](/Users/ahmedelsaeed/Desktop/trip%20app/backend/app/Http/Controllers/Api/BookingController.php)
- [app/Services/BookingService.php](/Users/ahmedelsaeed/Desktop/trip%20app/backend/app/Services/BookingService.php)
- [database/seeders/DatabaseSeeder.php](/Users/ahmedelsaeed/Desktop/trip%20app/backend/database/seeders/DatabaseSeeder.php)

## ملاحظة أخيرة

الباك اند الحالي كافٍ جداً لربط تطبيق Flutter لمشروع التخرج.
إذا احتاج مبرمج التطبيق، يمكنه البدء مباشرة بهذه الـ APIs بدون انتظار أي تغيير إضافي.
