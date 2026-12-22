// lib/models/tutor_application.dart  (purani file ko is se REPLACE karein)
import 'package:flutter/foundation.dart';
import 'package:unilift/models/booking.dart'
    show currentUserName, currentUserSemester;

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
    required this.subject,
    required this.semester,
    required this.grade,
    this.studentSemester = currentUserSemester,
    this.proofBytes,
    this.studentName = currentUserName,
    this.department = 'CS',
    this.status = ApplicationStatus.pending,
    this.reviewerNote = '',
  });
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

void addApplication(TutorApplication a) {
  dummyApplications.insert(0, a);
  applicationsChanged.value++;
}

/// Admin Dashboard isi ko use karega (Approve / Reject).
void setApplicationStatus(
  TutorApplication a,
  ApplicationStatus s, {
  String note = '',
}) {
  a.status = s;
  a.reviewerNote = note;
  applicationsChanged.value++;
}
