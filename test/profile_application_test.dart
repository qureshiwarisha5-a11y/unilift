import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unilift/models/tutor_application.dart';
import 'package:unilift/screens/admin/admin_dashboard_screen.dart';
import 'package:unilift/screens/profile/profile_screen.dart';
import 'package:unilift/screens/tutor/edit_tutor_profile_screen.dart';
import 'package:unilift/screens/tutor/tutor_profile_screen.dart';
import 'package:unilift/utils/dummy_data.dart';
import 'package:unilift/widgets/proof_thumbnail.dart';
import 'package:unilift/widgets/status_badge.dart';

void main() {
  late ApplicationStatus pythonStatus;
  late ApplicationStatus calculusStatus;
  late List<String> originalSubjects;

  setUp(() {
    pythonStatus = dummyApplications[0].status;
    calculusStatus = dummyApplications[1].status;
    originalSubjects = [...savedTutorSubjects];
  });

  tearDown(() {
    dummyApplications[0].status = pythonStatus;
    dummyApplications[1].status = calculusStatus;
    savedTutorSubjects
      ..clear()
      ..addAll(originalSubjects);
    applicationsChanged.value++;
  });

  testWidgets('approved tutor profile shows tutor actions and hides apply', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    expect(find.text('Tutor'), findsOneWidget);
    expect(find.text('Edit tutor profile'), findsOneWidget);
    expect(find.text('My Applications'), findsOneWidget);
    expect(find.text('Become a Tutor'), findsNothing);
    expect(find.text('Admin Dashboard'), findsNothing);
  });

  testWidgets('non-tutor can apply and dashboard is admin-only', (
    tester,
  ) async {
    dummyApplications[0].status = ApplicationStatus.pending;
    applicationsChanged.value++;

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    expect(find.text('Become a Tutor'), findsOneWidget);
    expect(find.text('Tutor'), findsNothing);
    expect(find.text('Edit tutor profile'), findsNothing);
    expect(find.text('Admin Dashboard'), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(home: ProfileScreen(isAdmin: true)),
    );
    expect(find.text('Admin Dashboard'), findsOneWidget);
  });

  testWidgets('application badges use approved and rejected labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              StatusBadge(status: BadgeStatus.approved),
              StatusBadge(status: BadgeStatus.rejected),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);
  });

  testWidgets('proof thumbnail opens a zoomable memory image', (tester) async {
    final proof = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProofThumbnail(bytes: proof, width: 72, height: 72),
        ),
      ),
    );

    await tester.tap(find.byType(ProofThumbnail));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('admin application shows current student semester', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AdminDashboardScreen()));
    await tester.tap(find.text('Approved').first);
    await tester.pumpAndSettle();

    expect(find.text('CS · Sem 4'), findsOneWidget);
    expect(find.text('CS · Sem 3'), findsNothing);
  });

  testWidgets('own tutor profile and editor use the same saved subjects', (
    tester,
  ) async {
    dummyApplications[1].status = ApplicationStatus.approved;
    savedTutorSubjects
      ..clear()
      ..add('Calculus');

    await tester.pumpWidget(
      MaterialApp(
        home: TutorProfileScreen(tutor: dummyTutors.first, isOwnProfile: true),
      ),
    );
    expect(find.text('Calculus'), findsOneWidget);
    expect(find.text('DSA'), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: EditTutorProfileScreen()));
    expect(find.text('Calculus'), findsOneWidget);
    expect(find.text('DSA'), findsNothing);
  });
}
