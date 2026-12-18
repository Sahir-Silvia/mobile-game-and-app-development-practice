// MGD401 — Week 4, Lessons 74-78.
// L74: Case study — get the images list from camera (captured-images list).
// L75: What is REST API? (GET endpoint in ProductApi)
// L76: What is JSON? (jsonDecode in parseProductList)
// L77: Fetch data from the server (http.get, status check, FutureBuilder)
// L78: Model class (Product.fromJson / toJson)
import 'package:material_ui/material_ui.dart';

import 'models/product.dart';
import 'services/product_api.dart';

void main() => runApp(const RestApiApp());

class RestApiApp extends StatelessWidget {
  const RestApiApp({super.key, this.api});

  final ProductApi? api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'REST API Products',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: ProductsPage(api: api ?? ProductApi()),
    );
  }
}

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.api});

  final ProductApi api;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late Future<List<Product>> _products;
  final List<String> _capturedImages = [];

  @override
  void initState() {
    super.initState();
    _products = widget.api.fetchProducts();
  }

  void _refresh() {
    setState(() => _products = widget.api.fetchProducts());
  }

  void _addCapturedImage() {
    setState(() {
      final n = _capturedImages.length + 1;
      _capturedImages.add('IMG_${n.toString().padLeft(3, '0')}.jpg');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products from REST API'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Fetch again',
            onPressed: _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCapturedImage,
        icon: const Icon(Icons.camera_alt),
        label: const Text('Add captured image'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Captured images (${_capturedImages.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_capturedImages.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('No camera images yet.'),
            )
          else
            SizedBox(
              height: 56,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _capturedImages.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Chip(
                    avatar: const Icon(Icons.image, size: 18),
                    label: Text(_capturedImages[i]),
                  ),
                ),
              ),
            ),
          const Divider(),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _products,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load products: ${snapshot.error}'),
                  );
                }
                final products = snapshot.data ?? [];
                if (products.isEmpty) {
                  return const Center(child: Text('No products found.'));
                }
                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i];
                    return ListTile(
                      leading: const Icon(Icons.shopping_bag),
                      title: Text(p.title),
                      subtitle: Text('Product #${p.id}'),
                      trailing: Text('\$${p.price.toStringAsFixed(2)}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
