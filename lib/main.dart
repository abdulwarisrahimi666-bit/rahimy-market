import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const RahimyMarket());
}

class RahimyMarket extends StatelessWidget {
  const RahimyMarket({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'رحيمي انلاين مارکيټينګ',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(),
      ),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String category;
  final int price;
  final String description;
  final String imagePath;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.imagePath,
  });
}

const List<Product> products = [
  Product(
    id: 1,
    name: 'سامسونګ سمارټ فون',
    category: 'موبایل',
    price: 12000,
    description: 'د ورځني استعمال لپاره مناسب او ګړندی سمارټ موبایل.',
    imagePath: 'assets/images/p1.jpg',
  ),
  Product(
    id: 2,
    name: 'ډیل لپټاپ کمپیوټر',
    category: 'کمپیوټر',
    price: 35000,
    description: 'د زده کړې، دفتر او سوداګرۍ لپاره پیاوړی لپټاپ.',
    imagePath: 'assets/images/p3.jpg',
  ),
  Product(
    id: 3,
    name: 'کلاسیک لاس ساعت',
    category: 'ساعتونه',
    price: 550,
    description: 'ښکلی، مقاوم او مناسب لاس ساعت.',
    imagePath: 'assets/images/p5.jpg',
  ),
  Product(
    id: 4,
    name: 'بې‌سیم هیډفون',
    category: 'الکترونیک',
    price: 1200,
    description: 'د لوړ کیفیت غږ او اوږدې بېټرۍ لرونکی هیډفون.',
    imagePath: 'assets/images/p6.jpg',
  ),
  Product(
    id: 5,
    name: 'بې‌سیم کمپیوټر ماوس',
    category: 'کمپیوټر',
    price: 450,
    description: 'د کمپیوټر او لپټاپ لپاره اسانه او نرم ماوس.',
    imagePath: 'assets/images/p4.jpg',
  ),
  Product(
    id: 6,
    name: 'تیز چارجر (Fast Charger)',
    category: 'موبایل',
    price: 350,
    description: 'د موبایل د چټک چارجولو لپاره اصلي چارجر.',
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

  int get cartCount => cart.values.fold(0, (sum, q) => sum + q);

  int get cartTotal {
    int total = 0;
    cart.forEach((id, q) {
      final p = products.firstWhere((item) => item.id == id);
      total += p.price * q;
    });
    return total;
  }

  List<Product> get filteredProducts {
    return products.where((p) {
      final catOk = selectedCategory == 'ټول' || p.category == selectedCategory;
      final searchOk = p.name.toLowerCase().contains(searchText.toLowerCase());
      return catOk && searchOk;
    }).toList();
  }

  void addToCart(Product p) {
    setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.name} ټوکرۍ ته اضافه شو'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void openProduct(Product p) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: ProductPage(product: p, onAdd: () => addToCart(p)),
        ),
      ),
    );
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: CartPage(
            cart: cart,
            onUpdate: (id, q) {
              setState(() {
                if (q <= 0) {
                  cart.remove(id);
                } else {
                  cart[id] = q;
                }
              });
            },
            onCheckout: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Directionality(
                    textDirection: TextDirection.rtl,
                    child: CheckoutPage(
                      cart: cart,
                      total: cartTotal,
                      itemCount: cartCount,
                      onComplete: () => setState(() => cart.clear()),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'رحيمي انلاين مارکيټينګ',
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
        onDestinationSelected: (i) => setState(() => selectedIndex = i),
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
            onChanged: (v) => setState(() => searchText = v),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: selectedCategory == cat,
                  onSelected: (_) => setState(() => selectedCategory = cat),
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
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                    final p = filteredProducts[index];
                    return ProductCard(
                      product: p,
                      onTap: () => openProduct(p),
                      onAdd: () => addToCart(p),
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
      children: categories.skip(1).map((cat) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.category, color: Colors.teal),
            title: Text(cat),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              setState(() {
                selectedCategory = cat;
                selectedIndex = 0;
              });
            },
          ),
        );
      }).toList(),
    );
  }

  Widget buildAbout() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.storefront, size: 80, color: Colors.teal),
        const SizedBox(height: 12),
        const Text(
          'رحيمي انلاين مارکيټينګ',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'د باور وړ انلاین پېرودلو مرکز. خپل د خوښې محصولات وټاکئ او مستقیم یې د واټساپ له لارې فرمایش ورکړئ.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.person, color: Colors.teal),
                title: Text('مسؤل / مالک'),
                subtitle: Text('Abdul Waris Rahimy'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.phone, color: Colors.teal),
                title: const Text('د اړیکې او واټساپ شمېره'),
                subtitle: const Text('0707065851'),
                onTap: () async {
                  final uri = Uri.parse('tel:+93707065851');
                  try {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } catch (_) {}
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email, color: Colors.teal),
                title: const Text('برېښنالیک (Email)'),
                subtitle: const Text('abdulwarisrahimi666@gmail.com'),
                onTap: () async {
                  final uri = Uri.parse('mailto:abdulwarisrahimi666@gmail.com');
                  try {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } catch (_) {}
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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: Colors.white,
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.image, size: 60, color: Colors.teal),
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
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.price} AFN',
                    style: const TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Image.asset(
                  product.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.image, size: 100, color: Colors.teal),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              product.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('کټګوري: ${product.category}'),
            const SizedBox(height: 8),
            Text(
              '${product.price} AFN',
              style: const TextStyle(
                fontSize: 22,
                color: Colors.teal,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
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
      final p = products.firstWhere((item) => item.id == entry.key);
      total += p.price * entry.value;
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
                      final p =
                          products.firstWhere((item) => item.id == entry.key);
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: Image.asset(
                            p.imagePath,
                            width: 45,
                            height: 45,
                            fit: BoxFit.contain,
                          ),
                          title: Text(p.name),
                          subtitle: Text('${p.price} AFN × ${entry.value}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    onUpdate(entry.key, entry.value - 1),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${entry.value}'),
                              IconButton(
                                onPressed: () =>
                                    onUpdate(entry.key, entry.value + 1),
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
        const SnackBar(content: Text('مهرباني وکړئ ټول معلومات ولیکئ')),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('*نوی فرمایش - رحيمي انلاين مارکيټينګ*');
    buffer.writeln('👤 نوم: ${nameController.text.trim()}');
    buffer.writeln('📞 شمېره: ${phoneController.text.trim()}');
    buffer.writeln('📍 پته: ${addressController.text.trim()}');
    buffer.writeln('-------------------------');
    buffer.writeln('*غوښتل شوي محصولات:*');

    widget.cart.forEach((id, qty) {
      final p = products.firstWhere((item) => item.id == id);
      buffer.writeln('- ${p.name} ($qty × ${p.price} AFN)');
    });

    buffer.writeln('-------------------------');
    buffer.writeln('💰 *ټوله بیه: ${widget.total} AFN*');

    final msg = Uri.encodeComponent(buffer.toString());
    final waUrl = Uri.parse('https://wa.me/93707065851?text=$msg');

    try {
      final launched = await launchUrl(
        waUrl,
        mode: LaunchMode.externalApplication,
      );
      if (launched && mounted) {
        Navigator.of(context).pop();
        Navigator.of(context).pop();
        widget.onComplete();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('واټساپ خلاص نشو')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('واټساپ یا براوزر ونه موندل شو')),
        );
      }
    }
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
          FilledButton.icon(
            onPressed: sendWhatsAppOrder,
            icon: const Icon(Icons.send),
            label: const Text('د واټساپ له لارې فرمایش لېږل'),
          ),
        ],
      ),
    );
  }
}
