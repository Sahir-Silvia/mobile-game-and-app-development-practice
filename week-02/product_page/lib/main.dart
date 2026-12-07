// MGD401 — Week 2, Lessons 42-44: Responsive Product Page (case study)
// Practices: Scaffold, AppBar, Drawer, BottomNavigationBar,
// Row & Column layout, Container, Padding, SizedBox,
// responsive UI with LayoutBuilder (wide = side-by-side, narrow = stacked).
// Place in product_page/lib/main.dart

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProductPageApp());
}

class ProductPageApp extends StatelessWidget {
  const ProductPageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Page',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const ProductPage(),
    );
  }
}

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _selectedIndex = 0;
  int _quantity = 1;

  static const List<String> _tabs = <String>['Home', 'Cart', 'Profile'];

  void _onTabTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Store'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: const <Widget>[
          Icon(Icons.search),
          SizedBox(width: 16),
          Icon(Icons.shopping_cart),
          SizedBox(width: 16),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: const <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepOrange),
              child: Text(
                'Flutter Store',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(leading: Icon(Icons.home), title: Text('Home')),
            ListTile(
              leading: Icon(Icons.category),
              title: Text('Categories'),
            ),
            ListTile(
              leading: Icon(Icons.favorite),
              title: Text('Favourites'),
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
            ),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth > 600;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: _productImage()),
                      const SizedBox(width: 24),
                      Expanded(child: _productDetails()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _productImage(),
                      const SizedBox(height: 16),
                      _productDetails(),
                    ],
                  ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Added to cart')),
          );
        },
        child: const Icon(Icons.add_shopping_cart),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // Product image area (placeholder box with an icon — no asset needed).
  Widget _productImage() {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Icon(Icons.phone_android, size: 120, color: Colors.deepOrange),
      ),
    );
  }

  // Product details: title, price row, description, quantity + buy button.
  Widget _productDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Flutter Smartphone X1',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: const <Widget>[
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star_half, color: Colors.amber),
            SizedBox(width: 8),
            Text('4.5 (120 reviews)'),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Rs. 85,000',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.deepOrange,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'A fast, reliable smartphone with a bright display, long battery '
          'life and a smooth Flutter-powered experience. Perfect for everyday '
          'use, study and entertainment.',
          style: TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            const Text('Quantity:', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 12),
            IconButton(
              onPressed: () {
                setState(() {
                  if (_quantity > 1) _quantity--;
                });
              },
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$_quantity', style: const TextStyle(fontSize: 18)),
            IconButton(
              onPressed: () {
                setState(() {
                  _quantity++;
                });
              },
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Buying $_quantity x Smartphone X1')),
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Buy Now', style: TextStyle(fontSize: 18)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Selected tab: ${_tabs[_selectedIndex]}',
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
