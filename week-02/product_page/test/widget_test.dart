// Widget test for the Responsive Product Page
// (MGD401 Week 2, Lessons 42-44).
// Verifies the page builds with its title, price and Buy Now button,
// and that the quantity buttons update the count.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:product_page/main.dart';

void main() {
  testWidgets('Product page shows title, price and buy button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductPageApp());

    expect(find.text('Flutter Smartphone X1'), findsOneWidget);
    expect(find.text('Rs. 85,000'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);

    // Tap + to increase quantity from 1 to 2.
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pump();
    expect(find.text('2'), findsWidgets);
  });
}
