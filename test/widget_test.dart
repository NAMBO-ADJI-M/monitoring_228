// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:monitoring_228/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const Monitoring228App());

    // Verify that the app title is present.
    expect(find.text('Monitoring 228'), findsOneWidget);

    // Verify that the navigation tabs are present.
    expect(find.text('Indexation'), findsOneWidget);
    expect(find.text('Médias'), findsOneWidget);
    expect(find.text('Tendances'), findsOneWidget);
    expect(find.text('Rapports'), findsOneWidget);
  });
}
