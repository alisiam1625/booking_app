import 'package:flutter/material.dart';

enum BookingCategory {
  restaurant('restaurant', 'مطعم', Icons.restaurant, Color(0xFFFF6B6B)),
  hotel('hotel', 'فندق', Icons.hotel, Color(0xFF4ECDC4)),
  salon('salon', 'صالون', Icons.content_cut, Color(0xFFFFD93D)),
  event('event', 'فعالية', Icons.celebration, Color(0xFF95E1D3)),
  appointment('appointment', 'موعد', Icons.event_available, Color(0xFF6C5CE7));

  final String id;
  final String label;
  final IconData icon;
  final Color color;

  const BookingCategory(this.id, this.label, this.icon, this.color);

  static BookingCategory fromId(String id) {
    return BookingCategory.values.firstWhere(
      (c) => c.id == id,
      orElse: () => BookingCategory.appointment,
    );
  }

  static List<BookingCategory> get all => BookingCategory.values;
}
