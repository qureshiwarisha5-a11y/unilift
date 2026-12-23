import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/booking.dart';
import 'package:unilift/models/review.dart';
import 'package:unilift/widgets/status_badge.dart';

void main() {
  test('completed booking round-trips through its map', () {
    final booking = Booking(
      id: 'booking-1',
      studentName: 'Student',
      tutorName: 'Tutor',
      subject: 'Python',
      dateTime: DateTime(2026),
      status: BookingStatus.completed,
    );

    final parsed = Booking.fromMap(booking.id, booking.toMap());

    expect(parsed.status, BookingStatus.completed);
    expect(parsed.meetLink, '');
  });

  test('review map uses the booking id and stored fields', () {
    final review = Review.fromMap('booking-1', {
      'tutorId': 'tutor-1',
      'studentId': 'student-1',
      'studentName': 'Student',
      'rating': 5,
      'comment': 'Great session',
      'createdAt': Timestamp.fromDate(DateTime(2026)),
    });

    expect(review.bookingId, 'booking-1');
    expect(review.rating, 5);
    expect(review.comment, 'Great session');
  });

  testWidgets('completed status badge is displayed', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StatusBadge(status: BadgeStatus.completed)),
      ),
    );

    expect(find.text('Completed'), findsOneWidget);
  });
}
