import 'package:flutter_test/flutter_test.dart';
import 'package:crop_guard_ai/app.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CropGuardApp());

    // Verify that our splash screen text is found.
    expect(find.text('CropGuard AI'), findsOneWidget);
  });
}
