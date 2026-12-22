// lib/models/booking.dart  (purani file ko is se REPLACE karein)
import 'package:flutter/foundation.dart';

enum BookingStatus { pending, accepted, declined }

/// Abhi logged-in user ka naam dummy hai (Profile screen wala naam).
/// Firebase Auth lagane par yahan asli user aayega.
const String currentUserName = 'Ali khan';
const String currentUserSemester = '4';

class Booking {
  final String studentName;
  final String tutorName;
  final String subject;
  final DateTime dateTime;
  final String note;
  BookingStatus status;

  Booking({
    required this.studentName,
    required this.tutorName,
    required this.subject,
    required this.dateTime,
    this.note = '',
    this.status = BookingStatus.pending,
  });
}

/// Bookings screen is ko sun-ti hai, taake list change hote hi refresh ho
/// (IndexedStack mein screen dobara build nahi hoti, is liye zaroori hai).
final ValueNotifier<int> bookingsChanged = ValueNotifier<int>(0);

final List<Booking> dummyBookings = [
  // As Tutor tab ke liye: Ali khan ko aayi hui requests
  Booking(
    studentName: 'Sara Malik',
    tutorName: currentUserName,
    subject: 'Python',
    dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
    note: 'Loops aur functions mein help chahiye',
  ),
  Booking(
    studentName: 'Ahmad khan',
    tutorName: currentUserName,
    subject: 'DSA',
    dateTime: DateTime.now().add(const Duration(days: 2, hours: 1)),
    status: BookingStatus.accepted,
  ),
  // As Student tab ke liye: Ali khan ki bheji hui request
  Booking(
    studentName: currentUserName,
    tutorName: 'Sara Malik',
    subject: 'UI/UX',
    dateTime: DateTime.now().add(const Duration(days: 3)),
    status: BookingStatus.accepted,
  ),
];

void addBooking(Booking b) {
  dummyBookings.insert(0, b);
  bookingsChanged.value++;
}

void setBookingStatus(Booking b, BookingStatus s) {
  b.status = s;
  bookingsChanged.value++;
}