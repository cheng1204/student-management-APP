// Smoke test for the student management home screen.
import 'package:flutter_test/flutter_test.dart';
import 'package:student_management_app/main.dart';

void main() {
  testWidgets('student list shows starter records', (tester) async {
    await tester.pumpWidget(const StudentManagementApp());

    expect(find.text('Ahmad'), findsOneWidget);
    expect(find.text('Siti'), findsOneWidget);
    expect(find.text('Daniel'), findsOneWidget);
  });
}
