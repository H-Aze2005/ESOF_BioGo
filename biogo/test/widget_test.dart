import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:biogo/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const MaterialApp(
        home: MyApp(),
      ),
    );

    // Verify that MyApp is present.
    expect(find.byType(MyApp), findsOneWidget);
  });
}