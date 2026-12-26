import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/design_system/theme_controller.dart';
import 'package:vision_class/screens/splash_screen.dart';
import 'package:vision_class/services/local_learning_store.dart';

void main() {
  testWidgets('light splash plays the branding animation and fades to Home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    addTearDown(
      () => VisionThemeController.instance.applyPreferences(
        LocalLearningStore.defaultSettings,
      ),
    );
    await tester.pumpWidget(
      const MaterialApp(
        themeMode: ThemeMode.dark,
        home: SplashScreen(nextScreen: Scaffold(body: Text('Home Ready'))),
      ),
    );
    tester.binding.platformDispatcher.onReportTimings?.call([]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2799));

    expect(find.text('VISION CLASS'), findsOneWidget);
    expect(find.text('Learn • Grow • Succeed'), findsOneWidget);
    expect(find.text('Home Ready'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Home Ready'), findsOneWidget);
  });

  testWidgets('saved Reduced Motion displays static branding before Home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.vision_class_offline':
          '{"theme":"dark","reducedMotion":true,"vibration":false}',
    });
    final controller = VisionThemeController.instance;
    addTearDown(
      () => controller.applyPreferences(LocalLearningStore.defaultSettings),
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(nextScreen: Scaffold(body: Text('Home Ready'))),
      ),
    );

    tester.binding.platformDispatcher.onReportTimings?.call([]);
    await tester.pump();
    await tester.pump();
    expect(find.text('VISION CLASS'), findsOneWidget);
    expect(find.text('Home Ready'), findsNothing);
    expect(
      tester
          .widget<FadeTransition>(find.byType(FadeTransition).first)
          .opacity
          .value,
      1,
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('Home Ready'), findsOneWidget);
    expect(controller.value, ThemeMode.dark);
    expect(controller.reducedMotion.value, isTrue);
    expect(controller.vibrationEnabled, isFalse);
  });
}
