import 'package:flutter_test/flutter_test.dart';
import 'package:peblo_app/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const PebloApp());

    // Verify Peblo header is visible
    expect(find.text('Peblo'), findsOneWidget);

    // Verify "Read Me a Story" button exists
    expect(find.text('Read Me a Story'), findsOneWidget);
  });
}
