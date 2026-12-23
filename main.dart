
import 'package:flutter/material.dart';

void main() {
  runApp(const RahimyMarket());
}

class RahimyMarket extends StatelessWidget {
  const RahimyMarket({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rahimy Market',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
        ),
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
  final String description;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.icon,
  });
}

const List<Product> products = [
  Product(
    id: 1,
    name: 'موبایل ټیلیفون',
    category: 'موبایل',
    price: 12000,
    description: 'د ورځني استعمال لپاره مناسب موبایل.',
    icon: Icons.phone_android,
  ),
  Product(
    id: 2,
    name: 'لپټاپ کمپیوټر',
    category: 'کمپیوټر',
    price: 35000,
    description: 'د زده کړې او دفتر لپاره کمپیوټر.',
    icon: Icons.laptop,
  ),
  Product(
    id: 3,
    name: 'لاس ساعت',
    category: 'ساعتونه',
    price: 550,
    description: 'ښکلی او مناسب لاس ساعت.',
    icon: Icons.watch,
  ),
  Product(
    id: 4,
    name: 'هیډفون',
    category: 'الکترونیک',
    price: 1200,
    description: 'د موسیقۍ او زنګونو لپاره هیډفون.',
    icon: Icons.headphones,
  ),
  Product(
    id: 5,
    name: 'کمپیوټر ماوس',
    category: 'کمپیوټر',
    price: 450,
    description: 'د کمپیوټر لپاره مناسب ماوس.',
    icon: Icons.mouse,
  ),
  Product(
    id: 6,
    name: 'موبایل چارجر',
    category: 'موبایل',
    price: 350,
    description: 'د موبایل لپاره چارجر.',
    icon: Icons.battery_charging_full,
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String selectedCategory = 'ټول';
  String searchText = '';

  final Map<int, int> cart = {};

  final List<String> categories = [
    'ټول',
    'موبایل',
    'کمپیوټر',
    'ساعتونه',
    'الکترونیک',
  ];

  int get cartCount {
    return cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  int get cartTotal {
    int total = 0;
    cart.forEach((id, quantity) {
      final product = products.firstWhere((p) => p.id == id);
      total += product.price * quantity;
    });
    return total;
  }

  List<Product> get filteredProducts {
    return products.where((product) {
      final categoryMatch = selectedCategory == 'ټول' ||
          product.category == selectedCategory;

      final searchMatch = product.name
          .toLowerCase()
          .contains(searchText.toLowerCase());

      return categoryMatch && searchMatch;
    }).toList();
  }

  void addToCart(Product product) {
    setState(() {
      cart[product.id] = (cart[product.id] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} ټوکرۍ ته اضافه شو'),
        duration: const Duration(seconds: 1),
      ),
    );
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
          onUpdate: (id, quantity) {
            setState(() {
              if (quantity <= 0) {
                cart.remove(id);
              } else {
                cart[id] = quantity;
              }
            });
          },
          onCheckout: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutPage(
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
        title: const Text(
          'Rahimy Market',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: openCart,
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: selectedIndex == 0
          ? buildHome()
          : selectedIndex == 1
              ? buildCategories()
              : buildAbout(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'کور',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            label: 'کټګورۍ',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            label: 'زموږ په اړه',
          ),
        ],
      ),
    );
  }

  Widget buildHome() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'محصول ولټوئ...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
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
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ChoiceChip(
                  label: Text(category),
                  selected: selectedCategory == category,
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
        const Padding(
          padding: EdgeInsets.all(14),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'زموږ محصولات',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(child: Text('محصول ونه موندل شو'))
              : GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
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
      padding: const EdgeInsets.all(15),
      children: categories.skip(1).map((category) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.category),
            title: Text(category),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              setState(() {
                selectedCategory = category;
                selectedIndex = 0;
              });
            },
          ),
        );
      }).toList(),
    );
  }

  Widget buildAbout() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront, size: 75, color: Colors.teal),
            SizedBox(height: 15),
            Text(
              'Rahimy Market',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'رحیمي مارکیټ د انلاین پېرودلو لپاره یو ازمایښتي اپلیکیشن دی.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: Colors.teal.withValues(alpha: 0.08),
                child: Icon(
                  product.icon,
                  size: 65,
                  color: Colors.teal,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text('${product.price} AFN'),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onAdd,
                      child: const Text('ټوکرۍ ته اضافه'),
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
      appBar: AppBar(title: const Text('د محصول معلومات')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  product.icon,
                  size: 120,
                  color: Colors.teal,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text('کټګوري: ${product.category}'),
            const SizedBox(height: 10),
            Text(
              '${product.price} AFN',
              style: const TextStyle(
                fontSize: 22,
                color: Colors.teal,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Text(product.description),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                onAdd();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.shopping_cart),
              label: const Text('ټوکرۍ ته اضافه کول'),
            ),
          ],
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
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
  Widget build(BuildContext context) {
    int total = 0;

    for (final entry in cart.entries) {
      final product = products.firstWhere((p) => p.id == entry.key);
      total += product.price * entry.value;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('د پېرودلو ټوکرۍ')),
      body: cart.isEmpty
          ? const Center(child: Text('ټوکرۍ تشه ده'))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    children: cart.entries.map((entry) {
                      final product =
                          products.firstWhere((p) => p.id == entry.key);

                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: Icon(
                            product.icon,
                            color: Colors.teal,
                            size: 35,
                          ),
                          title: Text(product.name),
                          subtitle: Text(
                            '${product.price} AFN × ${entry.value}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  onUpdate(entry.key, entry.value - 1);
                                },
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${entry.value}'),
                              IconButton(
                                onPressed: () {
                                  onUpdate(entry.key, entry.value + 1);
                                },
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'ټوله بیه: $total AFN',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: onCheckout,
                          child: const Text('فرمایش ثبتول'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  final int total;
  final int itemCount;
  final VoidCallback onComplete;

  const CheckoutPage({
    super.key,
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

  void submitOrder() {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('مهرباني وکړئ ټول معلومات ولیکئ'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('ازمایښتي فرمایش ثبت شو'),
          content: const Text(
            'دا یوازې د نمونې ثبت دی. پیسې نه دي اخیستل شوي او فرمایش سرور ته نه دی لېږل شوی.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
                widget.onComplete();
              },
              child: const Text('سمه ده'),
            ),
          ],
        ),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('د فرمایش معلومات')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'بشپړ نوم',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'د اړیکې شمېره',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: addressController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'د کور پته',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 25),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Text('د محصولاتو شمېر: ${widget.itemCount}'),
                  const SizedBox(height: 8),
                  Text(
                    'ټوله بیه: ${widget.total} AFN',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: submitOrder,
            child: const Text('فرمایش تاییدول'),
          ),
        ],
      ),
    );
  }
}
