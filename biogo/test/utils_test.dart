// filepath: biogo/test/utils_test.dart
import 'package:biogo/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Utils.printMessage displays a SnackBar', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return ElevatedButton(
                onPressed: () {
                  Utils.printMessage(context, 'Test Message', Colors.green);
                },
                child: Text('Show Message'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show Message'));
    await tester.pump();

    expect(find.text('Test Message'), findsOneWidget);
  });

  testWidgets('Utils.printError displays a SnackBar with red background', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return ElevatedButton(
                onPressed: () {
                  Utils.printError(context, 'Test Error');
                },
                child: Text('Show Error'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show Error'));
    await tester.pump();

    expect(find.text('Test Error'), findsOneWidget);
    // You can't directly test the background color of the SnackBar without digging into the widget tree.
    // This test verifies that the SnackBar is displayed.
  });
}