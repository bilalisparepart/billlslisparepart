// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:bilalli_spare_part_manager/app.dart';

void main() {
  testWidgets('App builds test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BilalliApp());

    // Verify that the main screen is displayed.
    // Since we just want to ensure it builds without error for now:
    expect(find.byType(BilalliApp), findsOneWidget);
  });
}
