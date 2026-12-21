import 'package:flutter_test/flutter_test.dart';
import 'package:vision_class/screens/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('welcome screen exposes student and teacher access', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Student Login'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Teacher / Admin Portal'),
      200,
    );
    expect(find.text('Teacher / Admin Portal'), findsOneWidget);
  });
}
