import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/student_home_page.dart';

void main() {
  testWidgets('home quote advances after ten seconds', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StudentHomePage()));

    expect(find.textContaining('उठो, जागो'), findsOneWidget);
    await tester.pump(const Duration(seconds: 9));
    expect(find.textContaining('उठो, जागो'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('शिक्षा सबसे शक्तिशाली'), findsOneWidget);
  });
}
