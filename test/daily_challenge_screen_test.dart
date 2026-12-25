import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/offline_feature_screens.dart';

void main() {
  testWidgets('daily challenge shows goal and highlights the current weekday', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DailyChallengeScreen()));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('दैनिक चुनौती'), findsOneWidget);
    expect(find.text('हर दिन 20 प्रश्न'), findsOneWidget);
    expect(find.text('दैनिक लक्ष्य'), findsOneWidget);
    expect(find.text('20 प्रश्न'), findsOneWidget);
    expect(find.text('साप्ताहिक लक्ष्य'), findsOneWidget);
    expect(find.text('140 प्रश्न'), findsOneWidget);
    expect(
      find.byKey(ValueKey('challenge-day-${DateTime.now().weekday}')),
      findsOneWidget,
    );
    final tracker = tester.getRect(
      find.byKey(const ValueKey('weekly-tracker-scroll')),
    );
    final trackerRow = tester.getRect(
      find.byKey(const ValueKey('weekly-tracker-row')),
    );
    expect(trackerRow.center.dx, closeTo(tracker.center.dx, 0.5));
    expect(find.text('पूर्ण'), findsNothing);
    expect(find.text('साप्ताहिक प्रगति'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('today CTA preserves the subject practice destination', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const DailyChallengeScreen(),
        routes: {
          '/student/subject-sets': (_) =>
              const Scaffold(body: Text('Subject practice destination')),
        },
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    await tester.ensureVisible(find.text('चुनौती शुरू करें'));
    await tester.tap(find.text('चुनौती शुरू करें'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Subject practice destination'), findsOneWidget);
  });
}
