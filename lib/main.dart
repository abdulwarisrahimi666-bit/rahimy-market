import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const RahimyMarket());
}

const Color kNavy = Color(0xFF0F172A);
const Color kOrange = Color(0xFFF97316);
const Color kBg = Color(0xFFF8FAFC);

class RahimyMarket extends StatelessWidget {
  const RahimyMarket({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rahimy Online Marketing',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kOrange,
          primary: kOrange,
          secondary: kNavy,
        ),
        scaffoldBackgroundColor: kBg,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String category;
  final int price;
  final String badge;
  final String description;
  final String imagePath;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.badge,
    required this.description,
    required this.imagePath,
  });
}

const List<Product> products = [
  Product(
    id: 1,
    name: 'Samsung Galaxy A15',
    category: 'Mobiles',
    price: 12000,
    badge: 'Best Seller',
    description: 'Fast and reliable smartphone with 128GB storage and bright display for everyday use.',
    imagePath: 'assets/images/p1.jpg',
  ),
  Product(
    id: 2,
    name: 'Dell Latitude Laptop',
    category: 'Computers',
    price: 35000,
    badge: 'Top Rated',
    description: 'High-performance business and study laptop with Intel Core processor and SSD.',
    imagePath: 'assets/images/p3.jpg',
  ),
  Product(
    id: 3,
    name: 'Casio Classic Watch',
    category: 'Watches',
    price: 550,
    badge: 'Popular',
    description: 'Durable stainless steel digital wristwatch with water resistance and LED light.',
    imagePath: 'assets/images/p5.jpg',
  ),
  Product(
    id: 4,
    name: 'Wireless Over-Ear Headphones',
    category: 'Electronics',
    price: 1200,
    badge: 'New Arrival',
    description: 'Deep bass stereo sound wireless headphones with long-lasting battery life.',
    imagePath: 'assets/images/p6.jpg',
  ),
  Product(
    id: 5,
    name: 'Wireless Optical Mouse',
    category: 'Computers',
    price: 450,
    badge: 'Value Deal',
    description: 'Ergonomic, smooth-tracking wireless mouse compatible with all laptops and PCs.',
    imagePath: 'assets/images/p4.jpg',
  ),
  Product(
    id: 6,
    name: '25W Fast Wall Charger',
    category: 'Mobiles',
    price: 350,
    badge: 'Essential',
    description: 'High-speed safe charging adapter with USB cable for Android and iOS devices.',
    imagePath: 'assets/images/p2.jpg',
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String selectedCategory = 'All';
  String searchText = '';

  final Map<int, int> cart = {};

  final List<String> categories = [
    'All',
    'Mobiles',
    'Computers',
    'Watches',
    'Electronics',
  ];

  int get cartCount => cart.values.fold(0, (sum, qty) => sum + qty);

  int get cartTotal {
    int total = 0;
    cart.forEach((id, qty) {
      final product = products.firstWhere((p) => p.id == id);
      total += product.price * qty;
    });
    return total;
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final catMatch =
          selectedCategory == 'All' || product.category == selectedCategory;
      final searchMatch =
          product.name.toLowerCase().contains(searchText.toLowerCase()) ||
              product.category.toLowerCase().contains(searchText.toLowerCase());
      return catMatch && searchMatch;
    }).toList();
  }

  void addToCart(Product product) {
    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: kNavy,
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void updateQuantity(int id, int newQty) {
    setState(() {
      if (newQty <= 0) {
        cart.remove(id);
      } else {
        cart[id] = newQty;
      }
    });
  }

  void openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductPage(
          product: product,
          onAdd: () => addToCart(product),
        ),
      ),
    );
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          cart: cart,
          onUpdate: updateQuantity,
          onCheckout: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutPage(
                  cart: cart,
                  total: cartTotal,
                  itemCount: cartCount,
                  onComplete: () {
                    setState(() {
                      cart.clear();
                    });
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.shopping_bag, color: kOrange),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Rahimy Online Marketing',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: openCart,
            icon: Badge(
              backgroundColor: kOrange,
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: selectedIndex == 0
          ? buildHome()
          : selectedIndex == 1
              ? buildCategories()
              : buildAbout(),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: kOrange.withValues(alpha: 0.18),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: kOrange),
            label: 'Shop',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded, color: kOrange),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: kOrange),
            label: 'Contact',
          ),
        ],
      ),
    );
  }

  Widget buildHome() {
    return Column(
      children: [
        Container(
          color: kNavy,
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 16),
          child: TextField(
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search products...',
              hintStyle: const TextStyle(color: Colors.white60),
              prefixIcon: const Icon(Icons.search, color: kOrange),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) {
              setState(() {
                searchText = value;
              });
            },
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(
                    category,
                    style: TextStyle(
                      color: isSelected ? Colors.white : kNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: kOrange,
                  backgroundColor: Colors.white,
                  onSelected: (_) {
                    setState(() {
                      selectedCategory = category;
                    });
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Featured Products',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: kNavy,
                ),
              ),
              Text(
                '${filteredProducts.length} items',
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(child: Text('No products found'))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.68,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return ProductCard(
                      product: product,
                      onTap: () => openProduct(product),
                      onAdd: () => addToCart(product),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget buildCategories() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Browse by Category',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: kNavy,
          ),
        ),
        const SizedBox(height: 12),
        ...categories.skip(1).map((category) {
          return Card(
            elevation: 1,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: kOrange.withValues(alpha: 0.15),
                child: const Icon(Icons.category_rounded, color: kOrange),
              ),
              title: Text(
                category,
                style: const TextStyle(fontWeight: FontWeight.bold, color: kNavy),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: kNavy),
              onTap: () {
                setState(() {
                  selectedCategory = category;
                  selectedIndex = 0;
                });
              },
            ),
          );
        }),
      ],
    );
  }

  Widget buildAbout() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                'assets/images/logo.png',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.storefront, size: 80, color: kOrange),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Rahimy Online Marketing',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: kNavy,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your trusted online shopping store. Browse quality electronics and accessories and order directly via WhatsApp.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, height: 1.4),
        ),
        const SizedBox(height: 22),
        Card(
          color: Colors.white,
          elevation: 1,
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.person, color: kOrange),
                title: Text('Owner / Manager'),
                subtitle: Text('Abdul Waris Rahimy'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.phone, color: kOrange),
                title: const Text('Phone & WhatsApp'),
                subtitle: const Text('+93 707 065 851'),
                trailing: const Icon(Icons.call, color: Colors.green),
                onTap: () async {
                  final uri = Uri.parse('tel:+93707065851');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email, color: kOrange),
                title: const Text('Email Address'),
                subtitle: const Text('abdulwarisrahimi666@gmail.com'),
                trailing: const Icon(Icons.send, color: kNavy),
                onTap: () async {
                  final uri = Uri.parse('mailto:abdulwarisrahimi666@gmail.com');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(
                        product.imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.image, size: 60, color: kOrange),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: kNavy,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: kNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.price} AFN',
                    style: const TextStyle(
                      color: kOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: kNavy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: onAdd,
                      child: const Text(
                        'Add to Cart',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductPage extends StatelessWidget {
  final Product product;
  final VoidCallback onAdd;

  const ProductPage({
    super.key,
    required this.product,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: const Text('Product Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image, size: 100, color: kOrange),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: kOrange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    product.category,
                    style: const TextStyle(
                      color: kOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${product.price} AFN',
                  style: const TextStyle(
                    fontSize: 24,
                    color: kNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: kNavy,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product.description,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: kOrange),
                onPressed: () {
                  onAdd();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.shopping_cart),
                label: const Text(
                  'Add to Shopping Cart',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartPage extends StatefulWidget {
  final Map<int, int> cart;
  final Function(int, int) onUpdate;
  final VoidCallback onCheckout;

  const CartPage({
    super.key,
    required this.cart,
    required this.onUpdate,
    required this.onCheckout,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int get total {
    int sum = 0;
    for (final entry in widget.cart.entries) {
      final product = products.firstWhere((p) => p.id == entry.key);
      sum += product.price * entry.value;
    }
    return sum;
  }

  int get totalItems => widget.cart.values.fold(0, (s, q) => s + q);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: const Text('Shopping Cart'),
      ),
      body: widget.cart.isEmpty
          ? const Center(
              child: Text(
                'Your shopping cart is empty',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(10),
                    children: widget.cart.entries.map((entry) {
                      final product =
                          products.firstWhere((p) => p.id == entry.key);

                      return Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Image.asset(
                            product.imagePath,
                            width: 48,
                            height: 48,
                            fit: BoxFit.contain,
                          ),
                          title: Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${product.price} AFN x ${entry.value} = ${product.price * entry.value} AFN',
                            style: const TextStyle(color: kOrange),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    widget.onUpdate(entry.key, entry.value - 1);
                                  });
                                },
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: kNavy,
                                ),
                              ),
                              Text(
                                '${entry.value}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    widget.onUpdate(entry.key, entry.value + 1);
                                  });
                                },
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: kOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 8),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total ($totalItems items):',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black54,
                              ),
                            ),
                            Text(
                              '$total AFN',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: kNavy,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: kOrange,
                            ),
                            onPressed: widget.onCheckout,
                            child: const Text(
                              'Proceed to Checkout',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  final Map<int, int> cart;
  final int total;
  final int itemCount;
  final VoidCallback onComplete;

  const CheckoutPage({
    super.key,
    required this.cart,
    required this.total,
    required this.itemCount,
    required this.onComplete,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> sendWhatsAppOrder() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all delivery details'),
        ),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('*New Order - Rahimy Online Marketing*');
    buffer.writeln('Name: ${nameController.text.trim()}');
    buffer.writeln('Phone: ${phoneController.text.trim()}');
    buffer.writeln('Address: ${addressController.text.trim()}');
    buffer.writeln('-------------------------');
    buffer.writeln('*Ordered Items:*');

    widget.cart.forEach((id, qty) {
      final product = products.firstWhere((p) => p.id == id);
      buffer.writeln('- ${product.name} ($qty x ${product.price} AFN)');
    });

    buffer.writeln('-------------------------');
    buffer.writeln('*Total Amount: ${widget.total} AFN*');

    final message = Uri.encodeComponent(buffer.toString());
    final whatsappUrl = Uri.parse('https://wa.me/93707065851?text=$message');

    try {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      if (mounted) {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
        widget.onComplete();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp. Please ensure WhatsApp is installed.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kNavy,
        foregroundColor: Colors.white,
        title: const Text('Checkout Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person, color: kNavy),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              prefixIcon: Icon(Icons.phone, color: kNavy),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: addressController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Delivery Address',
              prefixIcon: Icon(Icons.location_on, color: kNavy),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 22),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Total Items: ${widget.itemCount}',
                    style: const TextStyle(fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Payable: ${widget.total} AFN',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kNavy,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.green),
              onPressed: sendWhatsAppOrder,
              icon: const Icon(Icons.send),
              label: const Text(
                'Order via WhatsApp',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
