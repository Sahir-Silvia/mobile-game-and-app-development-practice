import 'package:flutter_test/flutter_test.dart';
import 'package:rest_api_app/main.dart';
import 'package:rest_api_app/models/product.dart';
import 'package:rest_api_app/services/product_api.dart';

const sampleJson =
    '[{"id":1,"title":"Backpack","price":109.95,"image":"a.jpg"},'
    '{"id":2,"title":"T-Shirt","price":22.3,"image":"b.jpg"}]';

void main() {
  test('Product model fromJson/toJson round-trip (L76/L78)', () {
    final p = Product.fromJson(
        {'id': 3, 'title': 'Jacket', 'price': 55, 'thumbnail': 'c.jpg'});
    expect(p.price, 55.0);
    expect(p.toJson()['title'], 'Jacket');
  });

  test('parseProductList decodes a JSON array (L76/L78)', () {
    final list = parseProductList(sampleJson);
    expect(list.length, 2);
    expect(list.first.title, 'Backpack');
    expect(list.last.thumbnail, 'b.jpg');
  });

  test('parseProductList rejects non-array JSON', () {
    expect(() => parseProductList('{"id":1}'), throwsFormatException);
  });

  test('ProductApi fetches via injected fetcher (L75/L77)', () async {
    Uri? seen;
    final api = ProductApi(fetcher: (uri) async {
      seen = uri;
      return sampleJson;
    });
    final products = await api.fetchProducts();
    expect(seen.toString(), contains('fakestoreapi.com/products'));
    expect(products.length, 2);
  });

  testWidgets('shows fetched products in a list (L77)', (tester) async {
    final api = ProductApi(fetcher: (_) async => sampleJson);
    await tester.pumpWidget(RestApiApp(api: api));
    await tester.pumpAndSettle();
    expect(find.text('Products from REST API'), findsOneWidget);
    expect(find.text('Backpack'), findsOneWidget);
    expect(find.text('T-Shirt'), findsOneWidget);
    expect(find.text('\$109.95'), findsOneWidget);
  });

  testWidgets('captured images list grows (L74)', (tester) async {
    final api = ProductApi(fetcher: (_) async => sampleJson);
    await tester.pumpWidget(RestApiApp(api: api));
    await tester.pumpAndSettle();
    expect(find.text('No camera images yet.'), findsOneWidget);
    await tester.tap(find.text('Add captured image'));
    await tester.pump();
    await tester.tap(find.text('Add captured image'));
    await tester.pump();
    expect(find.text('Captured images (2)'), findsOneWidget);
    expect(find.text('IMG_001.jpg'), findsOneWidget);
    expect(find.text('IMG_002.jpg'), findsOneWidget);
  });

  testWidgets('server error is shown, not a crash (L77)', (tester) async {
    final api = ProductApi(
        fetcher: (_) async => throw Exception('Server error: HTTP 500'));
    await tester.pumpWidget(RestApiApp(api: api));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load products'), findsOneWidget);
  });
}
