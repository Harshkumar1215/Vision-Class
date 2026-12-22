import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vision_class/design_system/vision_feedback.dart';

void main() {
  testWidgets('rapid repeated taps show one message and no queued copies', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showVisionMessage(
                context,
                const SnackBar(
                  content: Text('No new notifications.'),
                  duration: Duration(seconds: 1),
                ),
              ),
              child: const Text('Notifications'),
            ),
          ),
        ),
      ),
    );
    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(find.text('Notifications'));
    }
    await tester.pumpAndSettle();
    expect(find.text('No new notifications.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('No new notifications.'), findsNothing);
  });
}
