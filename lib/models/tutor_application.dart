import 'package:cloud_firestore/cloud_firestore.dart';
// lib/models/tutor_application.dart  (purani file ko is se REPLACE karein)
import 'package:flutter/foundation.dart';
import 'package:unilift/models/booking.dart'
    show
        currentUserDepartment,
        currentUserId,
        currentUserName,
        currentUserSemester;

enum ApplicationStatus { pending, approved, rejected }

/// Jin subjects ke liye apply kiya ja sakta hai (dropdown ke liye).
const List<String> applicationSubjects = [
  'Python',
  'DSA',
  'SDA',
  'WEB',
  'SRE',
  'UI/UX',
  'OOP',
  'Calculus',
];

class TutorApplication {
  final String id;
  final String userId;
  final String studentName;
  final String department;
  final String subject;
  final String semester;
  final String studentSemester;
  final String grade;

  /// Result ka screenshot (admin isi se grade verify karega).
  /// Dummy seed applications mein null hai; naye applications mein hamesha hoga.
  final Uint8List? proofBytes;

  ApplicationStatus status;
  String reviewerNote;

  TutorApplication({
    this.id = '',
    String? userId,
    required this.subject,
    required this.semester,
    required this.grade,
    String? studentSemester,
    this.proofBytes,
    String? studentName,
    String? department,
    this.status = ApplicationStatus.pending,
    this.reviewerNote = '',
  }) : userId = userId ?? currentUserId,
       studentSemester = studentSemester ?? currentUserSemester,
       studentName = studentName ?? currentUserName,
       department = department ?? currentUserDepartment;
}

/// Screens ko refresh karne ke liye.
final ValueNotifier<int> applicationsChanged = ValueNotifier<int>(0);

/// Abhi dummy data. Firestore (tutorApplications collection) aane par
/// is list ki jagah stream aayegi, aur proof Firebase Storage mein jayega.
final List<TutorApplication> dummyApplications = [
  TutorApplication(
    subject: 'Python',
    semester: '3',
    grade: 'A',
    status: ApplicationStatus.approved,
  ),
  TutorApplication(
    subject: 'Calculus',
    semester: '2',
    grade: 'A',
    status: ApplicationStatus.rejected,
    reviewerNote: 'Result screenshot unclear',
  ),
];

bool canApplyForSubject(String subject) => !dummyApplications.any(
  (a) =>
      a.userId == currentUserId &&
      a.subject == subject &&
      (a.status == ApplicationStatus.pending ||
          a.status == ApplicationStatus.approved),
);

Future<void> addApplication(TutorApplication a) async {
  await FirebaseFirestore.instance.collection('tutorApplications').add({
    'userId': a.userId,
    'studentName': a.studentName,
    'department': a.department,
    'studentSemester': a.studentSemester,
    'subject': a.subject,
    'semester': a.semester,
    'grade': a.grade,
    'proof': Blob(a.proofBytes!),
    'status': ApplicationStatus.pending.name,
    'reviewerNote': '',
    'createdAt': FieldValue.serverTimestamp(),
  });
}

/// Admin Approve / Reject. Approve par tutor profile bhi ban jati hai.
Future<void> setApplicationStatus(
  TutorApplication a,
  ApplicationStatus s, {
  String note = '',
}) async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();
  batch.update(db.collection('tutorApplications').doc(a.id), {
    'status': s.name,
    'reviewerNote': note,
  });
  if (s == ApplicationStatus.approved) {
    batch.set(db.collection('tutorProfiles').doc(a.userId), {
      'name': a.studentName,
      'department': a.department,
      'semester': int.tryParse(a.studentSemester) ?? 1,
      'approvedSubjects': FieldValue.arrayUnion([a.subject]),
      'subjects': FieldValue.arrayUnion([a.subject]),
    }, SetOptions(merge: true));
  }
  await batch.commit();
}
