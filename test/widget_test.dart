import 'package:flutter_test/flutter_test.dart';
import 'package:traceit/main.dart';
import 'package:traceit/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SPITLostFoundApp());

    // Verify that our app shows the expected text.
    expect(find.text('Login'), findsWidgets);
  });
}
