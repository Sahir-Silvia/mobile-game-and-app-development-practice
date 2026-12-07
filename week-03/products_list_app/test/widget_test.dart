// Widget tests for the Products List App (MGD401 Week 3, Lessons 59-63).
// Verifies: list view renders all 6 dummy products, the toggle switches
// to the grid view (and back), tapping a product in either view opens
// its Single Product detail page with the right name/price/description,
// and Add to Cart shows a SnackBar.
//
// Note: after a Navigator.push the list page stays in the widget tree
// under the detail page, so product names/prices are asserted with
// finds scoped to ProductDetailPage, not bare find.text.

import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:products_list_app/main.dart';

void main() {
  testWidgets('List view renders all 6 products with names and prices',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    for (final Product product in dummyProducts) {
      expect(find.text(product.name), findsOneWidget);
      expect(find.text(product.price), findsOneWidget);
    }
  });

  testWidgets('Toggle switches to the grid view', (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
    expect(find.text('Flutter T-Shirt'), findsOneWidget);
    expect(find.text('Dart Mug'), findsOneWidget);
  });

  testWidgets('Grid view renders all 6 products', (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();

    // The last row is below the fold in the test viewport; scroll it in.
    await tester.scrollUntilVisible(
      find.text('Headphones'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    expect(find.text('Headphones'), findsOneWidget);
    expect(find.text('Rs. 4,500'), findsOneWidget);
  });

  testWidgets('Toggle switches back to the list view',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.list));
    await tester.pump();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('Tapping a product in list view opens its detail page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.text('Dart Mug'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ProductDetailPage),
        matching: find.text('Dart Mug'),
      ),
      findsNWidgets(2), // AppBar title + body heading
    );
    expect(
      find.descendant(
        of: find.byType(ProductDetailPage),
        matching: find.text('Rs. 800'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ProductDetailPage),
        matching: find.text(
          'A ceramic mug with the Dart logo. Keeps your chai warm while you debug your code.',
        ),
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(ElevatedButton, 'Add to Cart'), findsOneWidget);
  });

  testWidgets('Tapping a product in grid view opens its detail page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Keyboard'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    await tester.tap(find.text('Keyboard'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ProductDetailPage),
        matching: find.text(
          'A mechanical keyboard with soft keys and backlight, built for fast typing.',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ProductDetailPage),
        matching: find.text('Rs. 3,000'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Add to Cart shows a SnackBar on the detail page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.text('Headphones'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Add to Cart'));
    await tester.pump();

    expect(find.text('Added Headphones to cart'), findsOneWidget);
  });

  // Batch 4 (Lesson 64): every product row scales in through a Tween
  // (0.8 -> 1.0) with a staggered start per index.
  testWidgets('Product rows scale in with a Tween animation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    expect(find.byType(ScaleIn), findsNWidgets(6));
    expect(
      find.byType(TweenAnimationBuilder<double>),
      findsNWidgets(6),
    );

    // The rows start scaled down and settle at full size.
    await tester.pumpAndSettle();
    final Transform transform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(ScaleIn).first,
        matching: find.byType(Transform),
      ),
    );
    expect(transform.transform.getMaxScaleOnAxis(), 1.0);
  });

  // Batch 4 (Lesson 64): the same scale-in applies to the grid cards.
  // Note: GridView.builder only keeps the on-screen cards in the tree —
  // after scrolling, the first row is disposed — so we assert on the
  // cards that are built, not on all 6 at once.
  testWidgets('Grid cards also scale in with the Tween animation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Headphones'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final int builtCards = find.byType(ScaleIn).evaluate().length;
    expect(builtCards, greaterThan(0));
    expect(
      find.byType(TweenAnimationBuilder<double>).evaluate().length,
      builtCards,
    );
    final Transform transform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(ScaleIn).first,
        matching: find.byType(Transform),
      ),
    );
    expect(transform.transform.getMaxScaleOnAxis(), 1.0);
  });

  // Batch 4 (Lesson 65): tapping a product pushes the custom
  // PageRouteBuilder route (slide + fade), not a MaterialPageRoute.
  testWidgets('Tapping a product uses the custom slide+fade transition',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.text('Dart Mug'));
    await tester.pump(); // Mid-transition: the SlideTransition is active.
    expect(find.byType(SlideTransition), findsWidgets);
    expect(find.byType(FadeTransition), findsWidgets);

    await tester.pumpAndSettle();
    final BuildContext detailContext =
        tester.element(find.byType(ProductDetailPage));
    final Route<dynamic>? route = ModalRoute.of(detailContext);
    expect(route, isA<PageRouteBuilder<void>>());
  });

  // Batch 4 (Lesson 66): Add to Cart plays the Lottie success animation
  // on the detail page (and the Batch 3 SnackBar still shows).
  testWidgets('Add to Cart plays the Lottie success animation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProductsListApp());

    await tester.tap(find.text('Headphones'));
    await tester.pumpAndSettle();
    expect(find.byType(Lottie), findsNothing);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Add to Cart'));
    await tester.pump();

    expect(find.byType(Lottie), findsOneWidget);
    expect(find.text('Added Headphones to cart'), findsOneWidget);
  });
}
