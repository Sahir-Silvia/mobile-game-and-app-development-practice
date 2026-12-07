// Widget tests for the One Page App (MGD401 Week 3, Lessons 49-53).
// Verifies: home page layout, navigation with data passing, empty-name
// handling, AlertDialog show/close, SnackBar message.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:one_page_app/main.dart';

void main() {
  testWidgets('Home page shows name field and three actions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OnePageApp());

    expect(
      find.text('Type your name, then try the buttons below.'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Open Details Page'), findsOneWidget);
    expect(find.text('Show Alert Dialog'), findsOneWidget);
    expect(find.text('Show SnackBar'), findsOneWidget);
  });

  testWidgets('Navigation passes the typed name to the details page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OnePageApp());

    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.tap(find.text('Open Details Page'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Ali!'), findsOneWidget);
    expect(find.text('Details Page'), findsOneWidget);

    // Go back to the home page.
    await tester.tap(find.text('Go Back'));
    await tester.pumpAndSettle();

    expect(find.text('One Page App'), findsOneWidget);
    expect(find.text('Open Details Page'), findsOneWidget);
  });

  testWidgets('Empty name shows the no-name message on the details page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OnePageApp());

    await tester.tap(find.text('Open Details Page'));
    await tester.pumpAndSettle();

    expect(find.text('No name was sent.'), findsOneWidget);
  });

  testWidgets('Alert dialog shows the typed name and closes on OK',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OnePageApp());

    await tester.enterText(find.byType(TextField), 'Sara');
    await tester.tap(find.text('Show Alert Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Sara!'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Sara!'), findsNothing);
  });

  testWidgets('SnackBar shows a welcome message for the typed name',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OnePageApp());

    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.tap(find.text('Show SnackBar'));
    await tester.pump();

    expect(find.text('Welcome, Ali!'), findsOneWidget);
  });
}
