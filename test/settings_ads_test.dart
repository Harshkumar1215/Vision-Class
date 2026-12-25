import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/navigation/student_navigation_shell.dart';
import 'package:vision_class/screens/settings_screen.dart';

void main() {
  testWidgets(
    'Settings tab places banners and native ad below its settings card',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'offline_uid': 'settings-ads-test',
      });
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: const StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
            initialIndex: 3,
          ),
          routes: {'/settings': (_) => const SettingsScreen()},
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

      await tester.tap(applicationSettings);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('application-settings-banner-top')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('application-settings-native-ad')),
        findsOneWidget,
      );
      final bottomAd = find.byKey(
        const ValueKey('application-settings-banner-bottom'),
      );
      await tester.scrollUntilVisible(bottomAd, 400);
      expect(bottomAd, findsOneWidget);
      expect(bannerTop, findsNothing);
      expect(nativeAd, findsNothing);
      expect(bannerBottom, findsNothing);
    },
  );

  testWidgets('Application Settings page has two banners and one native ad', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'offline_uid': 'application-settings-ads-test',
    });
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pump();

    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('application-settings-banner-top')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('application-settings-native-ad')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('application-settings-banner-bottom')),
      findsOneWidget,
    );
    expect(find.text('Sound Effects'), findsNothing);
    expect(find.text('Haptic Vibration'), findsOneWidget);
  });
}
