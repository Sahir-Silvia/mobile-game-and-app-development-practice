// Widget tests for the Login Page App (MGD401 Week 3, Lessons 54-58).
// Verifies: login form layout, empty-submit errors, bad email and short
// password rejected, valid login opens the products ListView, tapping a
// product shows a SnackBar.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:login_page_app/main.dart';

void main() {
  testWidgets('Login page shows email, password and Login button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoginPageApp());

    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });

  testWidgets('Empty submit shows both validation errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoginPageApp());

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(find.text('Products'), findsNothing);
  });

  testWidgets('Bad email and short password are rejected',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoginPageApp());

    await tester.enterText(find.byType(TextFormField).first, 'notanemail');
    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(find.text('Products'), findsNothing);
  });

  testWidgets('Valid login opens the products ListView',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoginPageApp());

    await tester.enterText(
      find.byType(TextFormField).first,
      'ali@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'secret1');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Products'), findsOneWidget);
    expect(find.text('Flutter T-Shirt'), findsOneWidget);
    expect(find.text('Dart Mug'), findsOneWidget);
    expect(find.text('Headphones'), findsOneWidget);
    expect(find.text('Rs. 4,500'), findsOneWidget);
  });

  testWidgets('Tapping a product shows a SnackBar',
      (WidgetTester tester) async {
    await tester.pumpWidget(const LoginPageApp());

    await tester.enterText(
      find.byType(TextFormField).first,
      'ali@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'secret1');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dart Mug'));
    await tester.pump();

    expect(find.text('Selected: Dart Mug'), findsOneWidget);
  });
}
