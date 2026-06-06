import 'package:flutter_test/flutter_test.dart';
import 'package:patientcare/main.dart';

void main() {
  testWidgets('PatientCare app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PatientCareApp());

    // Verify that our login screen elements exist.
    expect(find.text('PatientCare'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
