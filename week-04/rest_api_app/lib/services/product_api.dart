// MGD401 Week 4 — Lesson 75 (REST API) + Lesson 77 (Fetch data from server).
import 'package:http/http.dart' as http;

import '../models/product.dart';

typedef BodyFetcher = Future<String> Function(Uri uri);

class ProductApi {
  ProductApi({BodyFetcher? fetcher, Uri? endpoint})
      : _fetcher = fetcher ?? _realFetch,
        endpoint = endpoint ??
            Uri.parse('https://fakestoreapi.com/products?limit=5');

  final BodyFetcher _fetcher;

  /// REST endpoint (GET) returning a JSON array of products.
  final Uri endpoint;

  static Future<String> _realFetch(Uri uri) async {
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Server error: HTTP ${response.statusCode}');
    }
    return response.body;
  }

  /// GET the endpoint, decode JSON, return model objects.
  /// The fetcher is injectable so tests never touch the network.
  Future<List<Product>> fetchProducts() async {
    final body = await _fetcher(endpoint);
    return parseProductList(body);
  }
}
