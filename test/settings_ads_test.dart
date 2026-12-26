import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/design_system/theme_controller.dart';
import 'package:vision_class/navigation/student_navigation_shell.dart';
import 'package:vision_class/screens/settings_screen.dart';
import 'package:vision_class/services/local_learning_store.dart';

void main() {
  testWidgets('settings apply and save without a cached account', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'selected_class': 10});
    await tester.binding.setSurfaceSize(const Size(900, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final controller = VisionThemeController.instance;
    addTearDown(
      () => controller.applyPreferences(LocalLearningStore.defaultSettings),
    );
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('System Default'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark Theme').last);
    await tester.pumpAndSettle();
    expect(controller.value, ThemeMode.dark);

    await tester.ensureVisible(find.text('Haptic Vibration'));
    await tester.tap(find.text('Haptic Vibration'));
    await tester.ensureVisible(find.text('Reduced Motion'));
    await tester.tap(find.text('Reduced Motion'));
    await tester.pumpAndSettle();

    expect(controller.vibrationEnabled, isFalse);
    expect(controller.reducedMotion.value, isTrue);
    final settings = await LocalLearningStore().loadSettings();
    expect(settings['theme'], 'dark');
    expect(settings['vibration'], isFalse);
    expect(settings['reducedMotion'], isTrue);

    await tester.ensureVisible(find.text('Clear Bookmarks'));
    await tester.tap(find.text('Clear Bookmarks'));
    await tester.pumpAndSettle();
    expect(find.text('Clear bookmarks?'), findsOneWidget);
  });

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
