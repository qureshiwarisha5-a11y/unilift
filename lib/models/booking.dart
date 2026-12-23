import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum BookingStatus { pending, accepted, declined }

/// Logged-in user. Session.start() in values ko Firestore se bharta hai.
/// Neeche wali default values sirf tests ke liye hain.
String currentUserId = '';
String currentUserName = 'Ali khan';
String currentUserSemester = '4';
String currentUserDepartment = 'CS';

class Booking {
  final String id;
  final String studentId;
  final String tutorId;
  final String studentName;
  final String tutorName;
  final String subject;
  final DateTime dateTime;
  final String note;
  final String meetLink;
  BookingStatus status;

  Booking({
    this.id = '',
    this.studentId = '',
    this.tutorId = '',
    required this.studentName,
    required this.tutorName,
    required this.subject,
    required this.dateTime,
    this.note = '',
    this.meetLink = '',
    this.status = BookingStatus.pending,
  });
}

final ValueNotifier<int> bookingsChanged = ValueNotifier<int>(0);

/// Firestore ki live stream is list ko bharti hai.
final List<Booking> dummyBookings = [];

Future<void> addBooking(Booking b) async {
  await FirebaseFirestore.instance.collection('bookings').add({
    'studentId': b.studentId,
    'tutorId': b.tutorId,
    'studentName': b.studentName,
    'tutorName': b.tutorName,
    'subject': b.subject,
    'dateTime': Timestamp.fromDate(b.dateTime),
    'note': b.note,
    'status': BookingStatus.pending.name,
    'createdAt': FieldValue.serverTimestamp(),
  });
}

Future<void> setBookingStatus(Booking b, BookingStatus s) async {
  await FirebaseFirestore.instance
      .collection('bookings')
      .doc(b.id)
      .update({'status': s.name});
}

Future<void> setMeetLink(Booking b, String link) async {
  await FirebaseFirestore.instance
      .collection('bookings')
      .doc(b.id)
      .update({'meetLink': link});
}
