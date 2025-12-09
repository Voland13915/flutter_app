// lib/screens/products_screen.dart
import 'package:flutter/material.dart';
import 'package:namer_app/screens/boom_screen.dart';
import 'package:namer_app/screens/gustos_screen.dart';
import 'package:namer_app/screens/vitababy_screen.dart';
import '../core/scroll_registrar.dart';
import '../core/utils.dart';
import '../widgets/media_helpers.dart';
import 'vita_screen.dart';
import 'naturalis_screen.dart';

class ProductsScreen extends StatefulWidget {
  final String category;
  final List<Map<String, dynamic>> products;
  const ProductsScreen({this.category = 'Категория', required this.products, Key? key}) : super(key: key);
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late ScrollController _scrollController;

  final List<Map<String, dynamic>> _brands = [
    {
      'name': 'VITA',
      'image': 'assets/images/vita.png',
      'desc': 'Соки, такие как апельсиновый, яблочный, соки и нектары высшего качества, фруктовые консервы, джемы и овощные консервы.',
      'screen': 'vita',
    },
    {
      'name': 'Naturalis',
      'image': 'assets/images/naturalis.png',
      'desc': 'Натуральные соки, включая яблочный, яблочно-виноградный, персиковый и другие, с акцентом на свежих и натуральных вкусах.',
      'screen': 'naturalis',
    },
    {
      'name': 'GUSTOS',
      'image': 'assets/images/gustos.png',
      'desc': 'Продукты, такие как яблоко-клубника-банан, яблоко-мята, с акцентом на фруктовый и освежающий вкус.',
      'screen': 'gustos',
    },
    {
      'name': 'Vita Baby',
      'image': 'assets/images/vita_baby.png',
      'desc': 'Детские пюре и соки, такие как яблочно-абрикосовый со сливками, яблочно-виноградный, обеспечивают естественное питание для детей.',
      'screen': 'vitababy',
    },
    {
      'name': 'BOOM!',
      'image': 'assets/images/boom.png',
      'desc': 'Энергетические напитки и яркие продукты для активного образа жизни.',
      'screen': 'boom',
    },
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scroll_controller_safe());
  }

  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scrollController.dispose(); } catch (_) {}
    super.dispose();
  }

  ScrollController _scroll_controller_safe() => _scrollController;

  void _navigateToBrandScreen(String screenType) {
    Widget screen;
    switch (screenType) {
      case 'vita':
        screen = const VitaScreen();
        break;
      case 'naturalis':
        screen = const NaturalisScreen();
        break;
      case 'gustos':
        screen = const GustosScreen();
        break;
      case 'vitababy':
        screen = const VitaBabyScreen();
        break;
      case 'boom':
        screen = const BoomScreen();
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: SingleChildScrollView(
        controller: _scroll_controller_safe(),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'БРЕНДЫ',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _brands.length,
              itemBuilder: (context, index) {
                final brand = _brands[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: SizedBox(
                      width: 80,
                      height: 80,
                      child: AdaptiveImage(brand['image'] ?? '', fitOverride: BoxFit.scaleDown),
                    ),
                    title: Text(brand['name'] ?? ''),
                    subtitle: Text(brand['desc'] ?? ''),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _navigateToBrandScreen(brand['screen'] ?? ''),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  const ProductDetailsScreen({required this.product, Key? key}) : super(key: key);
  @override
  _ProductDetailsScreenState createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scroll_controller_safe());
  }

  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scrollController.dispose(); } catch (_) {}
    super.dispose();
  }

  ScrollController _scroll_controller_safe() => _scrollController;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(title: Text(product['name'] ?? '')),
      body: ListView(controller: _scroll_controller_safe(), children: [
        AdaptiveImage(product['image'] ?? '', height: 220, fitOverride: BoxFit.cover),
        Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          Text(product['name'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(product['desc'] ?? '', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 24),
          ElevatedButton.icon(icon: const Icon(Icons.star_border), label: const Text('Добавить в избранное'), onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Добавлено в избранное')))),
        ]))
      ]),
    );
  }
}