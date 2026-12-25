import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/screens/splash_screen.dart';

void main() {
  testWidgets('splash opens Home after 500 milliseconds', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: const SplashScreen(),
        routes: {
          '/home': (_) => const Scaffold(body: Text('Home Ready')),
        },
      ),
    );

    await tester.pump(const Duration(milliseconds: 499));
    expect(find.text('Vision Class'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Home Ready'), findsOneWidget);
  });
}
