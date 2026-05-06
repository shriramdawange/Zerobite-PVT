import 'package:flutter_test/flutter_test.dart';
import 'package:zerobite/main.dart';

void main() {
  testWidgets('ZeroBite app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ZeroBiteApp());

    // Advance animations
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Verify the app builds successfully. We added a splash screen so we test for that.
    expect(find.text('ZeroBite'), findsWidgets);
  });
}
