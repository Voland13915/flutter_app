// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../core/scroll_registrar.dart';
import '../core/utils.dart';
import 'about_screen.dart';
import 'contacts_screen.dart';
import 'products_screen.dart';
import 'private_label_screen.dart';
import 'semi_finished_screen.dart';

import 'vita_screen.dart';
import 'naturalis_screen.dart';
import 'gustos_screen.dart';
import 'vitababy_screen.dart';
import 'boom_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ScrollController _scrollController;

  final List<String> _collage = List.generate(15, (i) => 'assets/images/collage/${i + 1}.png');

  final List<Map<String, String>> _collageTargets = [
    {'type': 'vita', 'target': 'vita_disney'},
    {'type': 'vita', 'target': 'vita_0250'},
    {'type': 'vita', 'target': 'vita_1l'},
    {'type': 'vita', 'target': 'vita_premium_1l'},
    {'type': 'vita', 'target': 'vita_fruit_cans'},
    {'type': 'naturalis', 'target': 'naturalis_1l'},
    {'type': 'naturalis', 'target': 'naturalis_2l'},
    {'type': 'gustos', 'target': 'gustos_1l'},
    {'type': 'boom', 'target': 'boom_033l'},
    {'type': 'naturalis', 'target': 'naturalis_0200'},
    {'type': 'vita', 'target': 'vita_jam'},
    {'type': 'vita', 'target': 'vita_premium_jam'},
    {'type': 'vita', 'target': 'vita_veg_cans'},
    {'type': 'vitababy', 'target': 'vitababy_purees'},
    {'type': 'vitababy', 'target': 'vitababy_juices'},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scrollController);
  }

  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try {
      _scroll_controller_safe().dispose();
    } catch (_) {}
    super.dispose();
  }

  ScrollController _scroll_controller_safe() => _scrollController;

  void _onCollageTap(int idx) {
    if (idx < 0 || idx >= _collageTargets.length) return;
    final entry = _collageTargets[idx];
    final type = entry['type'];
    final target = entry['target'];
    final sub = entry['sub'];

    switch (type) {
      case 'vita':
        Navigator.push(context, MaterialPageRoute(builder: (_) => VitaScreen(initialCategoryId: target ?? '', initialSubId: sub ?? '')));
        break;
      case 'naturalis':
        Navigator.push(context, MaterialPageRoute(builder: (_) => NaturalisScreen(initialCategoryId: target ?? '', initialSubId: sub ?? '')));
        break;
      case 'gustos':
        Navigator.push(context, MaterialPageRoute(builder: (_) => GustosScreen(initialCategoryId: target ?? '', initialSubId: sub ?? '')));
        break;
      case 'vitababy':
        Navigator.push(context, MaterialPageRoute(builder: (_) => VitaBabyScreen(initialCategoryId: target ?? '', initialSubId: sub ?? '')));
        break;
      case 'boom':
        Navigator.push(context, MaterialPageRoute(builder: (_) => BoomScreen(initialCategoryId: target ?? '', initialSubId: sub ?? '')));
        break;
      default:
        Navigator.push(context, MaterialPageRoute(builder: (_) => ProductsScreen(category: target ?? 'Категория', products: [])));
    }
  }

  Widget _buildTopMenu() {
    final menu = [
      {'label': 'Готовая продукция', 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductsScreen(category: 'Готовая продукция', products: [])))},
      {'label': 'Полуфабрикаты', 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SemiFinishedScreen()))},
      {'label': 'Private label', 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivateLabelScreen()))},
      {'label': 'О нас', 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutCompanyScreen()))},
      {'label': 'Контакты', 'action': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactsScreen()))},
    ];

    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        itemCount: menu.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, idx) {
          final item = menu[idx];
          return ElevatedButton(
            onPressed: item['action'] as void Function()?,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: Text(item['label']!.toString(), style: const TextStyle(fontSize: 14)),
          );
        },
      ),
    );
  }

  Widget _buildIntroText() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 8.0),
      child: Column(
        children: const [
          Text('ПОЗНАКОМЬТЕСЬ С НАШИМИ БРЕНДАМИ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              '"Orhei-Vit SRL" — лидер продукции из овощей и фруктов в Республике Молдова. Компании принадлежат самые популярные бренды в своих сегментах на молдавском рынке, такие как: Naturalis, VITA, VITA Premium, Vita Baby, Gustos, Boom и другие.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollage() {
    final imgs = List<String>.from(_collage);
    while (imgs.length < 15) imgs.add('');

    final rows = [
      [0],
      [1, 2],
      [3, 4],
      [5],
      [6, 7],
      [8, 9],
      [10],
      [11, 12],
      [13, 14],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows.map((row) {
        if (row.length == 1) {
          final i = row[0];
          final img = imgs[i];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: AspectRatio(
              aspectRatio: 16 / 7,
              child: GestureDetector(
                onTap: () => _onCollageTap(i),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AdaptiveImage(img, fitOverride: BoxFit.cover, width: double.infinity, height: double.infinity),
                ),
              ),
            ),
          );
        } else {
          final left = row[0];
          final right = row[1];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: GestureDetector(
                      onTap: () => _onCollageTap(left),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: AdaptiveImage(imgs[left], fitOverride: BoxFit.cover, width: double.infinity, height: double.infinity),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: GestureDetector(
                      onTap: () => _onCollageTap(right),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: AdaptiveImage(imgs[right], fitOverride: BoxFit.cover, width: double.infinity, height: double.infinity),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(children: [
          AdaptiveImage('assets/images/logo.png', width: 28, height: 28),
          const SizedBox(width: 10),
          const Text('Orhei-Vit', style: TextStyle(color: Colors.black)),
        ]),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: ListView(
          controller: _scroll_controller_safe(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          children: [
            _buildTopMenu(),
            const SizedBox(height: 18),
            _buildIntroText(),
            _buildCollage(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

