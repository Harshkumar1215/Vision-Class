import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/navigation/student_navigation_shell.dart';
import 'package:vision_class/screens/settings_screen.dart';

void main() {
  testWidgets(
    'Settings tab places banners and native ad below its settings card',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
            initialIndex: 3,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final applicationSettings = find.text('Application Settings');
      final bannerTop = find.byKey(const ValueKey('settings-banner-top'));
      final nativeAd = find.byKey(const ValueKey('settings-native-ad'));
      final bannerBottom = find.byKey(const ValueKey('settings-banner-bottom'));
      expect(applicationSettings, findsOneWidget);
      expect(bannerTop, findsOneWidget);
      expect(nativeAd, findsOneWidget);
      expect(bannerBottom, findsOneWidget);
      expect(
        tester.getTopLeft(bannerTop).dy,
        greaterThan(tester.getBottomLeft(applicationSettings).dy),
      );
      expect(
        tester.getTopLeft(nativeAd).dy,
        greaterThan(tester.getTopLeft(bannerTop).dy),
      );
      expect(
        tester.getTopLeft(bannerBottom).dy,
        greaterThan(tester.getTopLeft(nativeAd).dy),
      );
    },
  );

  testWidgets('Application Settings page does not contain these ads', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsScreen()),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('settings-banner-top')), findsNothing);
    expect(find.byKey(const ValueKey('settings-native-ad')), findsNothing);
    expect(find.byKey(const ValueKey('settings-banner-bottom')), findsNothing);
  });
}
