import 'package:flutter/material.dart';

void main() => runApp(const SmilePizzaApp());

const kOrange = Color(0xFFF26B1D);
const kGreen = Color(0xFF2E9E4F);
const kYellow = Color(0xFFFFD84D);
const kCream = Color(0xFFFFF6EC);
const kBrown = Color(0xFF3A1F0B);
const kMuted = Color(0xFF8A6A55);
const kGlass = Color(0x38FFFFFF);
const kTint = Color(0xFFFFE9D2);

final ButtonStyle orangeBtn = FilledButton.styleFrom(
  backgroundColor: kOrange,
  minimumSize: const Size.fromHeight(48),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
);

String fmt(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return '$b сум';
}

IconData catIcon(String c) {
  switch (c) {
    case 'drinks':
      return Icons.local_drink;
    case 'snacks':
      return Icons.fastfood;
    case 'combo':
      return Icons.redeem;
    default:
      return Icons.local_pizza;
  }
}

// ---------- Данные (тестовые, потом заменим на настоящее меню) ----------

class Cat {
  final String id;
  final String name;
  const Cat(this.id, this.name);
}

const categories = <Cat>[
  Cat('pizza', 'Пицца'),
  Cat('drinks', 'Напитки'),
  Cat('snacks', 'Закуски и соусы'),
  Cat('combo', 'Комбо и десерты'),
];

class Variant {
  final String label;
  final int price;
  const Variant(this.label, this.price);
}

class Product {
  final String id;
  final String name;
  final String desc;
  final String cat;
  final List<Variant> variants;
  final bool isNew;
  const Product(this.id, this.name, this.desc, this.cat, this.variants, {this.isNew = false});

  int get minPrice => variants.map((v) => v.price).reduce((a, b) => a < b ? a : b);
}

const products = <Product>[
  Product('p1', 'Пепперони', 'Пепперони, моцарелла, томатный соус', 'pizza',
      [Variant('25 см', 45000), Variant('30 см', 62000), Variant('35 см', 79000)],
      isNew: true),
  Product('p2', 'Мясная', 'Говядина, колбаса, ветчина, лук, моцарелла', 'pizza',
      [Variant('25 см', 48000), Variant('30 см', 66000), Variant('35 см', 85000)],
      isNew: true),
  Product('p3', 'Маргарита', 'Томаты, моцарелла, базилик', 'pizza',
      [Variant('25 см', 38000), Variant('30 см', 52000), Variant('35 см', 68000)]),
  Product('p4', 'Четыре сыра', 'Моцарелла, чеддер, пармезан, сыр с плесенью', 'pizza',
      [Variant('25 см', 50000), Variant('30 см', 68000), Variant('35 см', 88000)]),
  Product('p5', 'Морская', 'Креветки, оливки, моцарелла, томатный соус', 'pizza',
      [Variant('25 см', 55000), Variant('30 см', 75000), Variant('35 см', 95000)]),
  Product('p6', 'Овощная', 'Перец, грибы, томаты, оливки, лук', 'pizza',
      [Variant('25 см', 40000), Variant('30 см', 55000), Variant('35 см', 72000)]),
  Product('d1', 'Кола', 'Газированный напиток', 'drinks',
      [Variant('0,5 л', 8000), Variant('1 л', 12000), Variant('1,5 л', 15000)]),
  Product('d2', 'Холодный чай', 'Лимон или персик', 'drinks',
      [Variant('0,5 л', 8000), Variant('1 л', 12000)]),
  Product('d3', 'Вода', 'Без газа', 'drinks', [Variant('0,5 л', 4000)]),
  Product('s1', 'Картофель фри', 'Хрустящий, с солью', 'snacks',
      [Variant('Стандарт', 15000), Variant('Большая', 22000)]),
  Product('s2', 'Наггетсы', 'Куриные, с соусом', 'snacks',
      [Variant('6 шт', 22000), Variant('9 шт', 30000)]),
  Product('s3', 'Соус сырный', 'Порция 40 г', 'snacks', [Variant('1 шт', 5000)]),
  Product('s4', 'Соус чесночный', 'Порция 40 г', 'snacks', [Variant('1 шт', 5000)]),
  Product('c1', 'Комбо 2 пиццы', 'Две пиццы 30 см и кола 1,5 л', 'combo', [Variant('Набор', 125000)],
      isNew: true),
  Product('c2', 'Семейное комбо', 'Две пиццы 35 см, фри и две колы', 'combo', [Variant('Набор', 185000)]),
  Product('c3', 'Чизкейк', 'Классический, порция', 'combo', [Variant('1 шт', 18000)]),
];

const branches = <String>[
  'Филиал 1 – Qarshi sh., 293-uy (Infin bank ro\u2019parasida)',
  'Филиал 2 – адрес добавим позже',
  'Филиал 3 – адрес добавим позже',
];

// ---------- Корзина ----------

class CartLine {
  final Product product;
  final Variant variant;
  int qty;
  CartLine(this.product, this.variant, this.qty);
  int get total => variant.price * qty;
}

class Cart extends ChangeNotifier {
  final List<CartLine> lines = [];
  bool delivery = true;
  String address = '';
  int branch = 0;

  int get count => lines.fold<int>(0, (s, l) => s + l.qty);
  int get total => lines.fold<int>(0, (s, l) => s + l.total);

  void add(Product p, Variant v) {
    for (final l in lines) {
      if (l.product.id == p.id && l.variant.label == v.label) {
        l.qty++;
        notifyListeners();
        return;
      }
    }
    lines.add(CartLine(p, v, 1));
    notifyListeners();
  }

  void change(CartLine l, int d) {
    l.qty += d;
    if (l.qty <= 0) lines.remove(l);
    notifyListeners();
  }

  void clear() {
    lines.clear();
    notifyListeners();
  }

  void setDelivery(bool v) {
    delivery = v;
    notifyListeners();
  }

  void setAddress(String a) {
    address = a;
    notifyListeners();
  }

  void setBranch(int i) {
    branch = i;
    notifyListeners();
  }
}

final cart = Cart();

// ---------- Приложение ----------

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

  Widget _body() {
    switch (tab) {
      case 0:
        return HomePage(onGoCart: () => setState(() => tab = 2));
      case 2:
        return CartPage(onGoMenu: () => setState(() => tab = 0));
      case 1:
        return const Soon(icon: Icons.receipt_long, text: 'Здесь будут ваши заказы');
      case 3:
        return const Soon(icon: Icons.percent, text: 'Скидки и бонусы появятся позже');
      default:
        return const Soon(icon: Icons.person, text: 'Профиль и вход по SMS – следующий шаг');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _body(),
      bottomNavigationBar: ListenableBuilder(
        listenable: cart,
        builder: (context, _) => NavigationBar(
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
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
                child: const Icon(Icons.shopping_cart_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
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
      ),
    );
  }
}

class Soon extends StatelessWidget {
  final IconData icon;
  final String text;
  const Soon({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: kMuted),
              const SizedBox(height: 12),
              Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: kBrown)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Главная / меню ----------

class HomePage extends StatefulWidget {
  final VoidCallback onGoCart;
  const HomePage({super.key, required this.onGoCart});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int cat = 0;

  Future<void> _pick(Product p) async {
    Variant? v;
    if (p.variants.length == 1) {
      v = p.variants.first;
    } else {
      v = await showModalBottomSheet<Variant>(
        context: context,
        useSafeArea: true,
        backgroundColor: Colors.white,
        builder: (_) => ProductSheet(product: p),
      );
    }
    if (v == null || !mounted) return;
    cart.add(p, v);
    final m = ScaffoldMessenger.of(context);
    m.clearSnackBars();
    m.showSnackBar(SnackBar(
      content: Text('${p.name} (${v.label}) добавлено'),
      duration: const Duration(seconds: 2),
      action: SnackBarAction(label: 'Корзина', onPressed: widget.onGoCart),
    ));
  }

  Future<void> _editAddress() async {
    final r = await showDialog<String>(
      context: context,
      builder: (_) => AddressDialog(initial: cart.address),
    );
    if (r != null) cart.setAddress(r);
  }

  Future<void> _pickBranch() async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Выберите филиал', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: kBrown)),
          ),
          for (var i = 0; i < branches.length; i++)
            ListTile(
              leading: const Icon(Icons.storefront, color: kGreen),
              title: Text(branches[i]),
              trailing: cart.branch == i ? const Icon(Icons.check, color: kOrange) : null,
              onTap: () {
                cart.setBranch(i);
                Navigator.pop(ctx);
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final current = categories[cat];
    final list = products.where((p) => p.cat == current.id).toList();
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => ListView(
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
                _promo(w * 0.78, kOrange, Colors.white, 'Доставка', 'Такси привезёт горячую пиццу'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => ChoiceChip(
                label: Text(categories[i].name),
                selected: cat == i,
                showCheckmark: false,
                selectedColor: kOrange,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(color: cat == i ? Colors.white : kBrown),
                onSelected: (_) => setState(() => cat = i),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(current.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: kBrown)),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.68,
            padding: const EdgeInsets.all(16),
            children: [for (final p in list) _productCard(p)],
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final d = cart.delivery;
    final title = d
        ? (cart.address.isEmpty ? 'Укажите адрес доставки' : cart.address)
        : branches[cart.branch];
    final sub = d ? 'Доставка такси, оплата водителю' : 'Можно забрать в ближайшее время';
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
              _circle(Icons.search),
              const SizedBox(width: 8),
              _circle(Icons.notifications_none),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: kGlass, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [_seg('Доставка', true), _seg('Самовывоз', false)]),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: d ? _editAddress : _pickBranch,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: kGreen, borderRadius: BorderRadius.circular(8)),
                    child: Icon(d ? Icons.location_on : Icons.storefront, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600, color: kBrown)),
                        Text(sub, style: const TextStyle(fontSize: 12, color: kMuted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: kMuted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: kGlass, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white),
    );
  }

  Widget _seg(String label, bool isDelivery) {
    final selected = cart.delivery == isDelivery;
    return Expanded(
      child: GestureDetector(
        onTap: () => cart.setDelivery(isDelivery),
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

  Widget _productCard(Product p) {
    final multi = p.variants.length > 1;
    return GestureDetector(
      onTap: () => _pick(p),
      child: Container(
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
                decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(10)),
                child: Stack(
                  children: [
                    Center(child: Icon(catIcon(p.cat), size: 56, color: kOrange)),
                    if (p.isNew)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                          decoration: BoxDecoration(
                              color: const Color(0xFFD93025), borderRadius: BorderRadius.circular(9)),
                          child: const Text('NEW', style: TextStyle(color: Colors.white, fontSize: 11)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: kBrown)),
            Text(
              multi ? 'от ${fmt(p.minPrice)}' : fmt(p.minPrice),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kBrown),
            ),
            const SizedBox(height: 6),
            FilledButton(
              onPressed: () => _pick(p),
              style: FilledButton.styleFrom(
                backgroundColor: kOrange,
                minimumSize: const Size.fromHeight(38),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(multi ? 'Выбрать' : 'В корзину'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Выбор размера ----------

class ProductSheet extends StatefulWidget {
  final Product product;
  const ProductSheet({super.key, required this.product});

  @override
  State<ProductSheet> createState() => _ProductSheetState();
}

class _ProductSheetState extends State<ProductSheet> {
  int sel = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final v = p.variants[sel];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(14)),
            child: Center(child: Icon(catIcon(p.cat), size: 64, color: kOrange)),
          ),
          const SizedBox(height: 12),
          Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: kBrown)),
          const SizedBox(height: 4),
          Text(p.desc, style: const TextStyle(color: kMuted)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < p.variants.length; i++)
                ChoiceChip(
                  label: Text(p.variants[i].label),
                  selected: sel == i,
                  showCheckmark: false,
                  selectedColor: kOrange,
                  labelStyle: TextStyle(color: sel == i ? Colors.white : kBrown),
                  onSelected: (_) => setState(() => sel = i),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context, v),
            style: orangeBtn,
            child: Text('В корзину · ${fmt(v.price)}'),
          ),
        ],
      ),
    );
  }
}

class AddressDialog extends StatefulWidget {
  final String initial;
  const AddressDialog({super.key, required this.initial});

  @override
  State<AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<AddressDialog> {
  late final TextEditingController c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Адрес доставки'),
      content: TextField(
        controller: c,
        autofocus: true,
        maxLines: 2,
        decoration: const InputDecoration(hintText: 'Улица, дом, ориентир'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
        FilledButton(
          onPressed: () => Navigator.pop(context, c.text.trim()),
          style: FilledButton.styleFrom(backgroundColor: kOrange),
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}

// ---------- Корзина ----------

class CartPage extends StatelessWidget {
  final VoidCallback onGoMenu;
  const CartPage({super.key, required this.onGoMenu});

  Future<void> _checkout(BuildContext context) async {
    final pay = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (_) => const CheckoutSheet(),
    );
    if (pay == null || !context.mounted) return;
    final online = pay != 'cash';
    cart.clear();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Заказ принят'),
        content: Text(online
            ? 'Это тестовая версия: заказ пока никуда не отправляется. Онлайн-оплату Payme и Click подключим на следующем шаге.'
            : 'Это тестовая версия: заказ пока никуда не отправляется. Отправку в Telegram подключим на следующем шаге.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            style: FilledButton.styleFrom(backgroundColor: kOrange),
            child: const Text('Хорошо'),
          ),
        ],
      ),
    );
    onGoMenu();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.lines.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 64, color: kMuted),
                  const SizedBox(height: 12),
                  const Text('Корзина пуста', style: TextStyle(fontSize: 18, color: kBrown)),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onGoMenu,
                    style: FilledButton.styleFrom(
                      backgroundColor: kOrange,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    child: const Text('Перейти в меню'),
                  ),
                ],
              ),
            );
          }
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Корзина', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: kBrown)),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final l in cart.lines) _line(l),
                    const SizedBox(height: 4),
                    _summary(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: FilledButton(
                  onPressed: () => _checkout(context),
                  style: orangeBtn,
                  child: Text('Оформить заказ · ${fmt(cart.total)}'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _line(CartLine l) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0DCC9)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: kTint, borderRadius: BorderRadius.circular(10)),
            child: Icon(catIcon(l.product.cat), color: kOrange, size: 30),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.product.name, style: const TextStyle(fontWeight: FontWeight.w600, color: kBrown)),
                Text(l.variant.label, style: const TextStyle(fontSize: 12, color: kMuted)),
                Text(fmt(l.total), style: const TextStyle(color: kBrown)),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => cart.change(l, -1),
            icon: const Icon(Icons.remove_circle_outline, color: kMuted),
          ),
          Text('${l.qty}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => cart.change(l, 1),
            icon: const Icon(Icons.add_circle_outline, color: kOrange),
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    final d = cart.delivery;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          _row('Сумма заказа', fmt(cart.total)),
          const SizedBox(height: 6),
          _row(d ? 'Доставка' : 'Самовывоз', d ? 'такси, оплата водителю' : 'бесплатно'),
          const Divider(height: 20),
          _row('Итого', fmt(cart.total), bold: true),
        ],
      ),
    );
  }

  Widget _row(String a, String b, {bool bold = false}) {
    final st = TextStyle(
      fontSize: bold ? 17 : 14,
      fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
      color: kBrown,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(a, style: st), Text(b, style: st)],
    );
  }
}

// ---------- Оформление заказа ----------

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({super.key});

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final name = TextEditingController();
  final phone = TextEditingController();
  late final TextEditingController address = TextEditingController(text: cart.address);
  final comment = TextEditingController();
  String pay = 'cash';
  String? error;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    address.dispose();
    comment.dispose();
    super.dispose();
  }

  void submit() {
    final d = cart.delivery;
    if (name.text.trim().isEmpty || phone.text.trim().length < 9 || (d && address.text.trim().isEmpty)) {
      setState(() => error = d ? 'Заполните имя, телефон и адрес' : 'Заполните имя и телефон');
      return;
    }
    if (d) cart.setAddress(address.text.trim());
    Navigator.pop(context, pay);
  }

  InputDecoration _dec(String label, {String? prefix}) => InputDecoration(
        labelText: label,
        prefixText: prefix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) {
    final d = cart.delivery;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Оформление заказа', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: kBrown)),
            const SizedBox(height: 14),
            TextField(controller: name, decoration: _dec('Имя')),
            const SizedBox(height: 10),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: _dec('Телефон', prefix: '+998 '),
            ),
            const SizedBox(height: 10),
            if (d) ...[
              TextField(controller: address, maxLines: 2, decoration: _dec('Адрес доставки')),
              const SizedBox(height: 6),
              const Text(
                'Доставка такси: стоимость поездки вы оплачиваете водителю отдельно.',
                style: TextStyle(fontSize: 12, color: kMuted),
              ),
            ] else
              Text('Заберёте в: ${branches[cart.branch]}', style: const TextStyle(color: kBrown)),
            const SizedBox(height: 10),
            TextField(controller: comment, maxLines: 2, decoration: _dec('Комментарий (необязательно)')),
            const SizedBox(height: 14),
            const Text('Оплата', style: TextStyle(fontWeight: FontWeight.w600, color: kBrown)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final e in const [('cash', 'Наличными'), ('payme', 'Payme'), ('click', 'Click')])
                  ChoiceChip(
                    label: Text(e.$2),
                    selected: pay == e.$1,
                    showCheckmark: false,
                    selectedColor: kOrange,
                    labelStyle: TextStyle(color: pay == e.$1 ? Colors.white : kBrown),
                    onSelected: (_) => setState(() => pay = e.$1),
                  ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error!, style: const TextStyle(color: Color(0xFFD93025))),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: submit,
              style: orangeBtn,
              child: Text('Подтвердить · ${fmt(cart.total)}'),
            ),
          ],
        ),
      ),
    );
  }
}
