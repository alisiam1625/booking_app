import 'category.dart';

class Booking {
  final String id;
  final String title;
  final BookingCategory category;
  final String customerName;
  final String phone;
  final DateTime date;
  final String time; // "HH:mm"
  final int numberOfPeople;
  final double price;
  final String notes;
  final BookingStatus status;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.title,
    required this.category,
    required this.customerName,
    required this.phone,
    required this.date,
    required this.time,
    this.numberOfPeople = 1,
    this.price = 0,
    this.notes = '',
    this.status = BookingStatus.pending,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category.id,
      'customerName': customerName,
      'phone': phone,
      'date': date.toIso8601String(),
      'time': time,
      'numberOfPeople': numberOfPeople,
      'price': price,
      'notes': notes,
      'status': status.id,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as String,
      title: map['title'] as String,
      category: BookingCategory.fromId(map['category'] as String),
      customerName: map['customerName'] as String,
      phone: map['phone'] as String,
      date: DateTime.parse(map['date'] as String),
      time: map['time'] as String,
      numberOfPeople: map['numberOfPeople'] as int? ?? 1,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      notes: map['notes'] as String? ?? '',
      status: BookingStatus.fromId(map['status'] as String? ?? 'pending'),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Booking copyWith({
    String? id,
    String? title,
    BookingCategory? category,
    String? customerName,
    String? phone,
    DateTime? date,
    String? time,
    int? numberOfPeople,
    double? price,
    String? notes,
    BookingStatus? status,
    DateTime? createdAt,
  }) {
    return Booking(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      date: date ?? this.date,
      time: time ?? this.time,
      numberOfPeople: numberOfPeople ?? this.numberOfPeople,
      price: price ?? this.price,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum BookingStatus {
  pending('pending', 'قيد الانتظار'),
  confirmed('confirmed', 'مؤكد'),
  cancelled('cancelled', 'ملغى'),
  completed('completed', 'مكتمل');

  final String id;
  final String label;
  const BookingStatus(this.id, this.label);

  static BookingStatus fromId(String id) {
    return BookingStatus.values.firstWhere(
      (s) => s.id == id,
      orElse: () => BookingStatus.pending,
    );
  }
}
