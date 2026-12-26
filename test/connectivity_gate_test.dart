import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/connectivity/internet_connectivity_manager.dart';
import 'package:vision_class/connectivity/mandatory_connectivity_gate.dart';

void main() {
  testWidgets('offline popup blocks the app and retry restores access', (
    tester,
  ) async {
    var online = false;
    var taps = 0;
    final manager = InternetConnectivityManager(probe: () async => online);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            MandatoryConnectivityGate(manager: manager, child: child!),
        home: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => taps++,
              child: const Text('Practice'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Internet Connection Required'), findsOneWidget);
    expect(find.text('Practice').hitTestable(), findsNothing);

    online = true;
    await tester.ensureVisible(find.text('Retry Connection'));
    await tester.tap(find.text('Retry Connection'));
    await tester.pumpAndSettle();
    expect(find.text('Internet Connection Required'), findsNothing);
    await tester.tap(find.text('Practice'));
    expect(taps, 1);

    online = false;
    await tester.pump(const Duration(seconds: 12));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Internet Connection Required'), findsOneWidget);

    online = true;
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    expect(find.text('Internet Connection Required'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    manager.dispose();
  });
}
