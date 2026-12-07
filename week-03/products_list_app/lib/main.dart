// MGD401 — Week 3, Lessons 59-68: Products List App case study.
// Batch 3 (L59-63): ListView.builder, dummy products data, Single
// Product UI design, GridView, navigation to a single product page.
// Batch 4 (L64-68): Tween & Scale animation, Page Transitions, Lottie
// animation, Products List App case study Parts 1-2.

import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

// Lesson 60: dummy product data — a model + a static list, like the
// dummy products data the lesson uses for the products list app.
class Product {
  const Product({
    required this.name,
    required this.price,
    required this.description,
    required this.icon,
  });

  final String name;
  final String price;
  final String description;
  final IconData icon;
}

const List<Product> dummyProducts = <Product>[
  Product(
    name: 'Flutter T-Shirt',
    price: 'Rs. 1,500',
    description: 'A soft cotton T-shirt with the Flutter logo, '
        'perfect for developers who build beautiful apps.',
    icon: Icons.checkroom,
  ),
  Product(
    name: 'Dart Mug',
    price: 'Rs. 800',
    description: 'A ceramic mug with the Dart logo. Keeps your chai '
        'warm while you debug your code.',
    icon: Icons.coffee,
  ),
  Product(
    name: 'Laptop Stand',
    price: 'Rs. 2,500',
    description: 'An adjustable aluminium stand that lifts your laptop '
        'to eye level for comfortable coding.',
    icon: Icons.laptop_mac,
  ),
  Product(
    name: 'Wireless Mouse',
    price: 'Rs. 1,200',
    description: 'A quiet wireless mouse with a long battery life, '
        'made for long Flutter sessions.',
    icon: Icons.mouse,
  ),
  Product(
    name: 'Keyboard',
    price: 'Rs. 3,000',
    description: 'A mechanical keyboard with soft keys and backlight, '
        'built for fast typing.',
    icon: Icons.keyboard,
  ),
  Product(
    name: 'Headphones',
    price: 'Rs. 4,500',
    description: 'Noise-cancelling headphones so you can focus on your '
        'lessons without any disturbance.',
    icon: Icons.headphones,
  ),
];

void main() {
  runApp(const ProductsListApp());
}

class ProductsListApp extends StatelessWidget {
  const ProductsListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Products List App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const ProductsPage(),
    );
  }
}

// Lesson 64: Tween & Scale animation — each product card scales in from
// 0.8 to its full size with an ease-out-back curve when it first
// appears. The stagger per index (index * 60 ms) is built into the
// animation itself: the TweenAnimationBuilder runs for 350 ms plus the
// item's delay, and an Interval curve holds the scale at 0.8 until the
// delay has passed, so the list cascades in without any timers.
class ScaleIn extends StatelessWidget {
  const ScaleIn({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Duration delay = Duration(milliseconds: index * 60);
    final Duration total = const Duration(milliseconds: 350) + delay;
    final double start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.8, end: 1.0),
      duration: total,
      curve: Interval(start, 1.0, curve: Curves.easeOutBack),
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: child,
    );
  }
}

// Lesson 65: Page Transitions — a custom route that slides the detail
// page in from the right while fading it in, instead of the default
// MaterialPageRoute transition. Built with PageRouteBuilder so the
// transition is fully under our control (300 ms, ease-out).
Route<void> productDetailRoute(Product product) {
  return PageRouteBuilder<void>(
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) =>
        ProductDetailPage(product: product),
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final Animation<Offset> slide = Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
      final Animation<double> fade = Tween<double>(begin: 0.0, end: 1.0)
          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
      return SlideTransition(
        position: slide,
        child: FadeTransition(opacity: fade, child: child),
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

// Lessons 59 + 62: one screen that shows the same dummy products
// either as a ListView.builder or as a GridView, switched with the
// toggle button in the AppBar.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  bool _isGridView = false;

  // Lesson 63: tapping a product navigates to its single product page,
  // passing the tapped product along — now with the custom slide+fade
  // transition from Lesson 65.
  void _openProduct(Product product) {
    Navigator.of(context).push(productDetailRoute(product));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: <Widget>[
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            tooltip: _isGridView ? 'Show as list' : 'Show as grid',
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
        ],
      ),
      body: _isGridView ? _buildGridView() : _buildListView(),
    );
  }

  // Lesson 59: ListView.builder builds each row only when it is shown.
  // Lesson 64: every row scales in when it appears.
  Widget _buildListView() {
    return ListView.builder(
      itemCount: dummyProducts.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = dummyProducts[index];
        return ScaleIn(
          index: index,
          child: ListTile(
            leading: CircleAvatar(
              child: Icon(product.icon, size: 20),
            ),
            title: Text(product.name),
            subtitle: Text(product.price),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _openProduct(product),
          ),
        );
      },
    );
  }

  // Lesson 62: GridView shows the same products in a 2-column grid.
  // Lesson 64: every card scales in when it appears.
  Widget _buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: dummyProducts.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = dummyProducts[index];
        return ScaleIn(
          index: index,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openProduct(product),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 28,
                      child: Icon(product.icon, size: 28),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(product.price),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Lesson 61: the Single Product UI — name, price and description of
// the product that was passed in by the navigation (Lesson 63).
// Lesson 66: after Add to Cart, a Lottie thumbs-up animation plays
// above the button as a visual success confirmation (alongside the
// SnackBar from Batch 3).
class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({required this.product, super.key});

  final Product product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool _addedToCart = false;

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            CircleAvatar(
              radius: 56,
              child: Icon(product.icon, size: 56),
            ),
            const SizedBox(height: 24),
            Text(
              product.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              product.price,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              product.description,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Lesson 66: the Lottie animation only appears after the
            // user adds the product to the cart.
            if (_addedToCart)
              SizedBox(
                height: 120,
                child: Lottie.asset(
                  'assets/success.json',
                  repeat: false,
                ),
              ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _addedToCart = true;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Added ${product.name} to cart')),
                );
              },
              icon: const Icon(Icons.shopping_cart),
              label: const Text('Add to Cart'),
            ),
          ],
        ),
      ),
    );
  }
}
