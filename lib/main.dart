import 'package:flutter/material.dart';

void main() => runApp(const SmilePizzaApp());

const kOrange = Color(0xFFF26B1D);
const kGreen = Color(0xFF2E9E4F);
const kYellow = Color(0xFFFFD84D);
const kCream = Color(0xFFFFF6EC);
const kBrown = Color(0xFF3A1F0B);
const kMuted = Color(0xFF8A6A55);
const kGlass = Color(0x38FFFFFF);

String fmt(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return '$b сум';
}

class Product {
  final String name;
  final int price;
  final bool isNew;
  const Product(this.name, this.price, {this.isNew = false});
}

const products = <Product>[
  Product('Пепперони', 65000, isNew: true),
  Product('Мясная', 72000, isNew: true),
  Product('Маргарита', 55000),
  Product('Четыре сыра', 69000),
];

class SmilePizzaApp extends StatelessWidget {
  const SmilePizzaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smile Pizza',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kOrange),
        scaffoldBackgroundColor: kCream,
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  int cart = 0;

  @override
  Widget build(BuildContext context) {
    final titles = ['Меню', 'Заказ', 'Корзина', 'Скидка', 'Профиль'];
    return Scaffold(
      body: tab == 0
          ? HomePage(onAdd: () => setState(() => cart++))
          : SafeArea(child: Center(child: Text(titles[tab], style: const TextStyle(fontSize: 22, color: kBrown)))),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0x33F26B1D),
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: kOrange),
            label: 'Меню',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: kOrange),
            label: 'Заказ',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cart > 0,
              label: Text('$cart'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cart > 0,
              label: Text('$cart'),
              child: const Icon(Icons.shopping_cart, color: kOrange),
            ),
            label: 'Корзина',
          ),
          const NavigationDestination(
            icon: Icon(Icons.percent),
            selectedIcon: Icon(Icons.percent, color: kOrange),
            label: 'Скидка',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: kOrange),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final VoidCallback onAdd;
  const HomePage({super.key, required this.onAdd});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool delivery = true;
  int cat = 0;
  final cats = ['Новинки', 'Акции', 'Пицца', 'Напитки'];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _header(context),
        const SizedBox(height: 14),
        SizedBox(
          height: 104,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _promo(w * 0.78, kYellow, kBrown, 'Акция', '2 пиццы – напиток в подарок'),
              _promo(w * 0.78, kGreen, Colors.white, 'Новинка', 'Пицца с креветками'),
              _promo(w * 0.78, kOrange, Colors.white, 'Бесплатная доставка', 'По всему городу Карши'),
            ],
          ),
        ),
        _bonusCard(),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: cats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => ChoiceChip(
              label: Text(cats[i]),
              selected: cat == i,
              showCheckmark: false,
              selectedColor: kOrange,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(color: cat == i ? Colors.white : kBrown),
              onSelected: (_) => setState(() => cat = i),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text('Новинки', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: kBrown)),
        ),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.68,
          padding: const EdgeInsets.all(16),
          children: [for (final p in products) _productCard(p)],
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      color: kOrange,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 16),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Smile\nPizza',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600, height: 1.1),
              ),
              const Spacer(),
              _circle(Icons.search, null),
              const SizedBox(width: 8),
              _circle(Icons.notifications_none, '3'),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: kGlass, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                _seg('Доставка', true),
                _seg('Самовывоз', false),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(8)),
                  child: Icon(delivery ? Icons.location_on : Icons.storefront, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        delivery ? 'Укажите адрес доставки' : 'Выберите ресторан',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: kBrown),
                      ),
                      Text(
                        delivery ? 'Бесплатная доставка по Карши' : 'Можно забрать в ближайшее время',
                        style: const TextStyle(fontSize: 12, color: kMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: kMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(IconData icon, String? badge) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: kGlass, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white),
        ),
        if (badge != null)
          Positioned(
            top: -3,
            right: -3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(9)),
              child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 11)),
            ),
          ),
      ],
    );
  }

  Widget _seg(String label, bool isDelivery) {
    final selected = delivery == isDelivery;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => delivery = isDelivery),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(label, style: TextStyle(color: selected ? kBrown : Colors.white)),
        ),
      ),
    );
  }

  Widget _promo(double width, Color bg, Color fg, String tag, String title) {
    return Container(
      width: width,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tag, style: TextStyle(color: fg, fontSize: 12)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w600, height: 1.25)),
        ],
      ),
    );
  }

  Widget _bonusCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ваш баланс', style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Text('1 520', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  const Icon(Icons.monetization_on, color: kYellow, size: 24),
                ],
              ),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.qr_code_2, size: 46, color: kBrown),
              ),
              const SizedBox(height: 3),
              const Text('Показать QR', style: TextStyle(color: Colors.white, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _productCard(Product p) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0DCC9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(color: const Color(0xFFFFE9D2), borderRadius: BorderRadius.circular(10)),
              child: Stack(
                children: [
                  const Center(child: Icon(Icons.local_pizza, size: 56, color: kOrange)),
                  if (p.isNew)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                        decoration: BoxDecoration(color: const Color(0xFFD93025), borderRadius: BorderRadius.circular(9)),
                        child: const Text('NEW', style: TextStyle(color: Colors.white, fontSize: 11)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(p.name, style: const TextStyle(fontSize: 14, color: kBrown)),
          Text(fmt(p.price), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kBrown)),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: widget.onAdd,
            style: FilledButton.styleFrom(
              backgroundColor: kOrange,
              minimumSize: const Size.fromHeight(38),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('В корзину'),
          ),
        ],
      ),
    );
  }
}
