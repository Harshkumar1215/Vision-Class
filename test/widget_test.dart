import 'package:flutter_test/flutter_test.dart';
import 'package:vision_class/screens/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('welcome screen exposes the Class 10 get-started action', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.textContaining('कक्षा 10वीं'), findsOneWidget);
  });
}
