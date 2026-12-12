import 'package:flutter_test/flutter_test.dart';

import 'package:unilift/main.dart';

void main() {
  testWidgets('UniLiftApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const UniLiftApp());

    expect(find.text('Hello UniLift'), findsOneWidget);
  });
}
