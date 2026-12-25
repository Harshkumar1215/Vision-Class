import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/all_subjects_screen.dart';

void main() {
  testWidgets('all subjects lists Hindi and Sanskrit grammar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hindi Grammar'), findsOneWidget);
    expect(find.text('Sanskrit Grammar'), findsOneWidget);
    expect(find.text('Grammar topics & practice sets'), findsNWidgets(2));
  });
}
