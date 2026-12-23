import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/booking.dart';
import 'package:unilift/models/tutor.dart';
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/utils/dummy_data.dart';
import 'package:unilift/utils/favourites_store.dart';

bool currentUserIsAdmin = false;
final ValueNotifier<int> profileChanged = ValueNotifier<int>(0);

/// Write fail ho to SnackBar dikhata hai. Kamyabi par true.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } on FirebaseException catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('Something went wrong (${e.code})')),
    );
    return false;
  }
}

/// Login ke baad saari live streams yahan se chalti hain.
class Session {
  static final List<StreamSubscription<Object?>> _subs = [];
  static StreamSubscription<Object?>? _apps;

  static void start() {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    stop();

    currentUserId = user.uid;
    currentUserName = user.displayName ?? '';
    currentUserSemester = '';
    currentUserDepartment = '';
    dummyTutors.clear();
    dummyBookings.clear();
    dummyApplications.clear();
    savedTutorSubjects.clear();
    FavouritesStore.load(user.uid);

    final db = FirebaseFirestore.instance;
    _listenApplications(false);

    _subs.add(db.collection('users').doc(user.uid).snapshots().listen((doc) {
      final d = doc.data();
      if (d == null) return;
      currentUserName = d['name'] as String? ?? '';
      currentUserSemester = d['semester'] as String? ?? '';
      currentUserDepartment = d['department'] as String? ?? '';
      final admin = d['isAdmin'] == true;
      if (admin != currentUserIsAdmin) {
        currentUserIsAdmin = admin;
        _listenApplications(admin);
      }
      profileChanged.value++;
    }, onError: _log));

    _subs.add(db.collection('tutorProfiles').snapshots().listen((snap) {
      dummyTutors.clear();
      savedTutorSubjects.clear();
      for (final doc in snap.docs) {
        final d = doc.data();
        final subjects = List<String>.from(d['subjects'] as List? ?? []);
        if (doc.id == currentUserId) savedTutorSubjects.addAll(subjects);
        if (subjects.isEmpty) continue;
        dummyTutors.add(Tutor(
          id: doc.id,
          name: d['name'] as String? ?? 'Tutor',
          subjects: subjects,
          department: d['department'] as String? ?? '',
          semester: (d['semester'] as num?)?.toInt() ?? 1,
          rate: (d['rate'] as num?)?.toInt() ?? 0,
          bio: d['bio'] as String? ?? '',
          availability: d['availability'] as String? ?? '',
        ));
      }
      tutorsChanged.value++;
    }, onError: _log));

    // Meri bheji hui aur mujhe aayi hui bookings
    final mine = <String, List<Booking>>{};
    for (final field in ['studentId', 'tutorId']) {
      _subs.add(db
          .collection('bookings')
          .where(field, isEqualTo: user.uid)
          .snapshots()
          .listen((snap) {
        mine[field] = snap.docs.map(_booking).toList();
        dummyBookings
          ..clear()
          ..addAll(mine.values.expand((list) => list))
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
        bookingsChanged.value++;
      }, onError: _log));
    }
  }

  static void stop() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _apps?.cancel();
    _apps = null;
    currentUserIsAdmin = false;
  }

  // Admin ko sab applications, baqi users ko sirf apni.
  static void _listenApplications(bool admin) {
    _apps?.cancel();
    final all = FirebaseFirestore.instance.collection('tutorApplications');
    final query = admin ? all : all.where('userId', isEqualTo: currentUserId);
    _apps = query.snapshots().listen((snap) {
      final docs = snap.docs.toList()
        ..sort((a, b) => _created(b.data()).compareTo(_created(a.data())));
      dummyApplications
        ..clear()
        ..addAll(docs.map(_application));
      applicationsChanged.value++;
    }, onError: _log);
  }

  static DateTime _created(Map<String, dynamic> d) =>
      (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

  static TutorApplication _application(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return TutorApplication(
      id: doc.id,
      userId: d['userId'] as String,
      studentName: d['studentName'] as String,
      department: d['department'] as String,
      studentSemester: d['studentSemester'] as String,
      subject: d['subject'] as String,
      semester: d['semester'] as String,
      grade: d['grade'] as String,
      proofBytes: (d['proof'] as Blob?)?.bytes,
      status: ApplicationStatus.values.byName(d['status'] as String),
      reviewerNote: d['reviewerNote'] as String? ?? '',
    );
  }

  static Booking _booking(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    return Booking(
      id: doc.id,
      studentId: d['studentId'] as String,
      tutorId: d['tutorId'] as String,
      studentName: d['studentName'] as String,
      tutorName: d['tutorName'] as String,
      subject: d['subject'] as String,
      dateTime: (d['dateTime'] as Timestamp).toDate(),
      note: d['note'] as String? ?? '',
      meetLink: d['meetLink'] as String? ?? '',
      status: BookingStatus.values.byName(d['status'] as String),
    );
  }

  static void _log(Object error) => debugPrint('Firestore: $error');
}
