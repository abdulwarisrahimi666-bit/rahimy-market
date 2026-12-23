
import 'package:flutter/material.dart';

void main() {
  runApp(const RahimyMarketApp());
}

const brand = Color(0xFFFF9900);
const ink = Color(0xFF172337);

class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final int price;
  final IconData icon;

  const Product(
    this.id,
    this.name,
    this.category,
    this.price,
    this.icon,
    this.description,
  );
}

const products = <Product>[
  Product('p1', 'Samsung Galaxy A55', 'موبایلونه', 24500,
      Icons.phone_android, 'د سامسنګ منځنۍ کچې سمارټ فون.'),
  Product('p2', 'iPhone 13', 'موبایلونه', 38500,
      Icons.phone_iphone, 'د ایپل سمارټ فون.'),
  Product('p3', 'Wireless Headphones', 'لوازم', 1800,
      Icons.headphones, 'بې‌سیم هیډفون.'),
  Product('p4', 'Laptop', 'کمپیوټرونه', 42000,
      Icons.laptop_mac, 'لپټاپ.'),
  Product('p5', 'Smart Watch', 'لوازم', 3200,
      Icons.watch, 'هوښیار ساعت.'),
  Product('p6', 'Power Bank', 'لوازم', 1400,
      Icons.battery_charging_full, 'پاوربانک.'),
];

class RahimyMarketApp extends StatefulWidget {
  const RahimyMarketApp({super.key});

  @override
  State<RahimyMarketApp> createState() => _RahimyMarketAppState();
}

class _RahimyMarketAppState extends State<RahimyMarketApp> {
  final Map<String, int> cart = {};
  String query = '';
  String category = 'ټول';
  int tab = 0;

  int get cartCount =>
      cart.values.fold(0, (a, b) => a + b);

  int get total => products.fold(
        0,
        (sum, p) => sum + p.price * (cart[p.id] ?? 0),
      );

  void add(Product p) {
    setState(() {
      cart[p.id] = (cart[p.id] ?? 0) + 1;
    });
  }

  void changeQty(Product p, int delta) {
    setState(() {
      final next = (cart[p.id] ?? 0) + delta;
      if (next <= 0) {
        cart.remove(p.id);
      } else {
        cart[p.id] = next;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cats = ['ټول', 'موبایلونه', 'کمپیوټرونه', 'لوازم'];

    final visible = products.where((p) {
      return (category == 'ټول' || p.category == category) &&
          (p.name.toLowerCase().contains(query.toLowerCase()) ||
              p.category.contains(query));
    }).toList();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rahimy Market',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: brand),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: ink,
            foregroundColor: Colors.white,
            title: const Text(
              'Rahimy Market',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                onPressed: () => setState(() => tab = 1),
                icon: Badge(
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),
            ],
          ),
          body: tab == 1
              ? CartPage(
                  cart: cart,
                  total: total,
                  changeQty: changeQty,
                  checkout: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CheckoutPage(
                          total: total,
                          itemCount: cartCount,
                          onComplete: () {
                            setState(() {
                              cart.clear();
                              tab = 0;
                            });
                          },
                        ),
                      ),
                    );
                  },
                )
              : tab == 2
                  ? const Center(
                      child: Text(
                        'زما حساب\n\nد حسابونو سیستم به په راتلونکې نسخه کې وصل شي.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : Column(
                      children: [
                        Container(
                          color: ink,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          child: TextField(
                            onChanged: (v) => setState(() => query = v),
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'محصول ولټوئ...',
                              hintStyle:
                                  const TextStyle(color: Colors.white70),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Colors.white70,
                              ),
                              filled: true,
                              fillColor: Colors.white12,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 58,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            children: cats.map((c) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: ChoiceChip(
                                  label: Text(c),
                                  selected: category == c,
                                  onSelected: (_) {
                                    setState(() => category = c);
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: visible.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: .72,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemBuilder: (_, i) {
                              final product = visible[i];
                              return ProductCard(
                                product: product,
                                add: () => add(product),
                                open: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductPage(
                                        product: product,
                                        add: () => add(product),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) {
              setState(() => tab = v);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                label: 'بازار',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                label: 'سبد',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'حساب',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback add;
  final VoidCallback open;

  const ProductCard({
    super.key,
    required this.product,
    required this.add,
    required this.open,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: InkWell(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: const Color(0xFFFFF1DC),
                child: Icon(product.icon, size: 68, color: ink),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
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
                      color: Color(0xFFB45D00),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: add,
                      child: const Text('سبد ته اضافه کړه'),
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
  final VoidCallback add;

  const ProductPage({
    super.key,
    required this.product,
    required this.add,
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
                  color: const Color(0xFFFFF1DC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(product.icon, size: 120, color: ink),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${product.price} AFN',
              style: const TextStyle(
                fontSize: 20,
                color: Color(0xFFB45D00),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(product.description),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                add();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('محصول سبد ته اضافه شو'),
                  ),
                );
              },
              child: const Text('سبد ته اضافه کړه'),
            ),
          ],
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  final Map<String, int> cart;
  final int total;
  final void Function(Product, int) changeQty;
  final VoidCallback checkout;

  const CartPage({
    super.key,
    required this.cart,
    required this.total,
    required this.changeQty,
    required this.checkout,
  });

  @override
  Widget build(BuildContext context) {
    final items =
        products.where((p) => (cart[p.id] ?? 0) > 0).toList();

    if (items.isEmpty) {
      return const Center(
        child: Text('ستاسو د خریداري سبد تش دی.'),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            children: items.map((p) {
              return ListTile(
                leading: CircleAvatar(child: Icon(p.icon)),
                title: Text(p.name),
                subtitle: Text('${p.price} AFN × ${cart[p.id]}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => changeQty(p, -1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('${cart[p.id]}'),
                    IconButton(
                      onPressed: () => changeQty(p, 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'ټول: $total AFN',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: checkout,
                    child: const Text('ادامه او فرمایش'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController address = TextEditingController();

  bool submitted = false;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('د فرمایش معلومات')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(
              labelText: 'د مشتری نوم',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'د اړیکې شمېره',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: address,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'د تحویل بشپړ پته',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('آنلاین تادیه'),
              subtitle: const Text(
                'د تادیاتو شرکت تر وصل کېدو پورې دا ازمایښتي پړاو دی.',
              ),
            ),
          ),
          Text(
            'د فرمایش اندازه: ${widget.total} AFN',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: submitted
                ? null
                : () {
                    if (name.text.trim().isEmpty ||
                        phone.text.trim().isEmpty ||
                        address.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ټول معلومات بشپړ کړئ.'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      submitted = true;
                    });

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
                        );
                      },
                    );
                  },
            child: const Text('ازمایښتي فرمایش ثبت کړه'),
          ),
        ],
      ),
    );
  }
}
