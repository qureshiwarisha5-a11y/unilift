import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum BookingStatus { pending, accepted, declined, completed }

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

  Map<String, dynamic> toMap() => {
    'studentId': studentId,
    'tutorId': tutorId,
    'studentName': studentName,
    'tutorName': tutorName,
    'subject': subject,
    'dateTime': Timestamp.fromDate(dateTime),
    'note': note,
    'meetLink': meetLink,
    'status': status.name,
  };

  factory Booking.fromMap(String id, Map<String, dynamic> data) => Booking(
    id: id,
    studentId: data['studentId'] as String,
    tutorId: data['tutorId'] as String,
    studentName: data['studentName'] as String,
    tutorName: data['tutorName'] as String,
    subject: data['subject'] as String,
    dateTime: (data['dateTime'] as Timestamp).toDate(),
    note: data['note'] as String? ?? '',
    meetLink: data['meetLink'] as String? ?? '',
    status: BookingStatus.values.byName(data['status'] as String),
  );
}

final ValueNotifier<int> bookingsChanged = ValueNotifier<int>(0);

/// Firestore ki live stream is list ko bharti hai.
final List<Booking> dummyBookings = [];

Future<void> addBooking(Booking b) async {
  final data = b.toMap()
    ..remove('meetLink')
    ..['createdAt'] = FieldValue.serverTimestamp();
  await FirebaseFirestore.instance.collection('bookings').add(data);
}

Future<void> setBookingStatus(Booking b, BookingStatus s) async {
  await FirebaseFirestore.instance.collection('bookings').doc(b.id).update({
    'status': s.name,
  });
}

Future<void> setMeetLink(Booking b, String link) async {
  await FirebaseFirestore.instance.collection('bookings').doc(b.id).update({
    'meetLink': link,
  });
}
