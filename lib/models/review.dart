import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String bookingId;
  final String tutorId;
  final String studentId;
  final String studentName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.bookingId,
    required this.tutorId,
    required this.studentId,
    required this.studentName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromMap(String bookingId, Map<String, dynamic> data) => Review(
    bookingId: bookingId,
    tutorId: data['tutorId'] as String,
    studentId: data['studentId'] as String,
    studentName: data['studentName'] as String,
    rating: data['rating'] as int,
    comment: data['comment'] as String? ?? '',
    createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}

Future<void> submitReview({
  required String bookingId,
  required String tutorId,
  required String studentId,
  required String studentName,
  required int rating,
  required String comment,
}) async {
  await FirebaseFirestore.instance.collection('reviews').doc(bookingId).set({
    'bookingId': bookingId,
    'tutorId': tutorId,
    'studentId': studentId,
    'studentName': studentName,
    'rating': rating,
    'comment': comment,
    'createdAt': FieldValue.serverTimestamp(),
  });
}
