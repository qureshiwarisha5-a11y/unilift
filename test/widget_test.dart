import 'package:flutter_test/flutter_test.dart';

import 'package:unilift/main.dart';

void main() {
  testWidgets('Splash opens Login', (WidgetTester tester) async {
    await tester.pumpWidget(const UniLiftApp());
    expect(find.text('Learn from your classmates'), findsOneWidget);

    // splash ka 3.2 second ka timer aur fade transition
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Welcome back'), findsOneWidget);
  });
}