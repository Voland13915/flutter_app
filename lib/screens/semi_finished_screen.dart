// lib/screens/semi_finished_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:photo_view/photo_view.dart';
import '../core/scroll_registrar.dart';
import '../core/utils.dart';

class SemiFinishedScreen extends StatefulWidget {
  const SemiFinishedScreen({Key? key}) : super(key: key);

  @override
  _SemiFinishedScreenState createState() => _SemiFinishedScreenState();
}

class _SemiFinishedScreenState extends State<SemiFinishedScreen> {
  late Future<List<Map<String, dynamic>>> _futureMedia;
  late ScrollController _scrollController;
  List<Map<String, dynamic>> _media = [];

  final Map<String, String> _fruitAssets = {
    'apple': 'assets/images/apple.png',
    'peach': 'assets/images/peach.png',
    'plum': 'assets/images/plum.png',
    'apricot': 'assets/images/apricot.png',
  };

  final List<String> _packingPlaceholders = [
    'assets/images/packing/drum.png',
    'assets/images/packing/autotank.png',
    'assets/images/packing/flexitank.png',
    'assets/images/packing/bin.png',
  ];

  @override
  void initState() {
    super.initState();
    _futureMedia = loadJsonAsset('assets/private_label_media.json');
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scrollController);
    _futureMedia.then((list) {
      setState(() => _media = list);
    });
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

  @override
  Widget build(BuildContext context) {
    final certs = _media.where((m) {
      final t = (m['type'] ?? '').toString().toLowerCase();
      return t == 'cert' || t == 'certificate' || t == 'certification';
    }).map((m) => (m['url'] ?? '').toString()).where((u) => u.isNotEmpty).toList();

    final packsFromJson = _media.where((m) {
      final t = (m['type'] ?? '').toString().toLowerCase();
      return t == 'pack' || t == 'packaging' || t == 'package';
    }).map((m) => (m['url'] ?? '').toString()).where((u) => u.isNotEmpty).toList();

    final packingImages = _packingPlaceholders;

    return Scaffold(
      appBar: AppBar(title: const Text('Полуфабрикаты')),
      body: SingleChildScrollView(
        controller: _scroll_controller_safe(),
        padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 6),
          const Text('КОНЦЕНТРИРОВАННЫЕ СОКИ, ПЮРЕ, ПАСТЫ И АРОМАТИЗАТОРЫ',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          const Text(
            '«Orhei-Vit» производит широкий ассортимент полуфабрикатов. Ежегодно мы перерабатываем 100.000 тонн сырья и производим: концентрат яблочного сока, яблочный аромат, яблочное пюре, абрикосовое пюре, персиковое пюре, сливовое пюре и сливовую пасту, грушевое, вишневое, тыквенное, морковное пюре.',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 12),
          const Text(
            'Основываясь на многолетнем опыте, мы поставляем и перерабатываем овощи и фрукты высочайшего качества из Республики Молдова. Orhei-Vit» оснащен современным, высокопроизводительным оборудованием и складскими мощностями.',
            style: TextStyle(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 10),
          const Text(
            'Наши полуфабрикаты производятся без добавления консервантов и являются 100% натуральными. Употребляются в виде восстановленного сока в различных сферах применения, таких как 100% соки, нектары, безалкогольные напитки, смузи, джемы, мармелад, хлебобулочные, молочные изделия и др. Для производства наших пюре и концентратов мы используем фрукты только самого высокого качества.',
            style: TextStyle(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 20),

          _buildFruitSection(),

          const SizedBox(height: 22),
          const Text('PACKING', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _buildPackingCarousel(packingImages),

          const SizedBox(height: 20),
          const Text('Качество и безопасность', textAlign: TextAlign.left, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text(
            'Компания сертифицирована и одобрена мировыми покупателями и имеет несколько международных стандартов и систем управления безопасностью. Качество и безопасность нашей продукции основаны на гарантии того, что все ингредиенты, упаковочные материалы и производственные процессы подходят для изготовления безопасных и здоровых продуктов питания.',
            style: TextStyle(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 10),
          const Text(
            'Компания «Orhei-Vit» внедрила на всех своих производственных линиях систему самоконтроля HACCP (Hazard Analysis and Critical Control Points), которая анализирует основные риски, определяет критические контрольные точки и принимает корректирующие меры в рамках цикла непрерывного совершенствования PDCA (plan, do, check and act).',
            style: TextStyle(fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 10),
          const Text(
            'Мониторинг и контроль качества нашей продукции и процессов проходит путем проверки соответствия заданным параметрам, регистрации результатов проверок и проведения лабораторных анализов (внутренних и внешних).',
            style: TextStyle(fontSize: 15, height: 1.4),
          ),

          const SizedBox(height: 22),
          const Text('Международные сертификации', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _buildCertCarousel(certs),

          const SizedBox(height: 28),
          const Center(child: Text('ПОЖАЛУЙСТА СВЯЖИТЕСЬ С НАМИ ДЛЯ ПОЛУЧЕНИЯ АКТУАЛЬНЫХ ПРЕДЛОЖЕНИЙ И ЦЕН', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          const SizedBox(height: 12),
          const Center(child: Text('+373 22835433', style: TextStyle(fontSize: 16))),
          const SizedBox(height: 6),
          const Center(child: Text('sfp@orhei-vit.com', style: TextStyle(fontSize: 16))),
          const SizedBox(height: 18),

          _ContactFormSection(),

          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  Widget _buildFruitSection() {
    final fruitItems = [
      {
        'key': 'apple',
        'title': 'Яблоко',
        'lines': [
          'Концентрат яблочного сока чистый 70% Brix',
          'Концентрат яблочного сока мутный 65% Brix',
          'Яблочное пюре однокомпонентное',
          'Концентрат яблочного пюре 30-32% Brix',
          'Яблочный аромат, водная фаза'
        ]
      },
      {
        'key': 'peach',
        'title': 'Персик',
        'lines': [
          'Персиковое пюре однократного применения',
          'Концентрат персикового пюре 20-22%, 30-32% Brix'
        ]
      },
      {
        'key': 'plum',
        'title': 'Слива',
        'lines': [
          'Сливовое пюре однократного применения',
          'Концентрат сливового пюре 30-32 % Brix',
          'Сливовая паста, 56% Brix'
        ]
      },
      {
        'key': 'apricot',
        'title': 'Абрикос',
        'lines': [
          'Абрикосовое пюре однократного применения',
          'Концентрат абрикосового пюре 30-32% Brix'
        ]
      }
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: Column(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 18,
            alignment: WrapAlignment.center,
            children: fruitItems.map((it) {
              final key = it['key'] as String;
              final img = _fruitAssets.containsKey(key) ? _fruitAssets[key]! : '';
              return SizedBox(
                width: 160,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (img.isNotEmpty) {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImage(url: img, title: it['title'] as String)));
                        }
                      },
                      child: ClipOval(
                        child: AdaptiveImage(img, width: 110, height: 110, fitOverride: BoxFit.scaleDown),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(it['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: (it['lines'] as List<String>).map((s) => Text('• $s', style: const TextStyle(fontSize: 13))).toList(),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPackingCarousel(List<String> images) {
    debugPrint('Packing images: $images');
    if (images.isEmpty) return SizedBox(height: 120, child: Center(child: Text('Нет изображений упаковки')));
    final titles = ['DRUM', 'AUTOTANK', 'FLEXI TANK', 'BIN'];
    return SizedBox(
      height: 140,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, idx) {
          final url = images[idx];
          final title = idx < titles.length ? titles[idx] : '';
          debugPrint('Loading packing image: $url');
          return Column(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImage(url: url, title: title))),
                child: Container(
                  width: 112,
                  height: 90,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.white),
                  child: ClipRRect(borderRadius: BorderRadius.circular(8), child: AdaptiveImage(url, fitOverride: BoxFit.scaleDown, width: 220, height: 90)),
                ),
              ),
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          );
        },
      ),
    );
  }

  List<Map<String, String>> _videosFromMedia() {
    return _media.where((m) {
      final t = (m['type'] ?? '').toString().toLowerCase();
      return t == 'video' || t == 'video_file' || t == 'movie';
    }).map((m) {
      return {
        'url': (m['url'] ?? '').toString(),
        'thumbnail': (m['thumbnail'] ?? '').toString(),
        'title': (m['title'] ?? '').toString(),
      };
    }).where((m) => m['url']!.isNotEmpty).toList();
  }

  Widget _buildCertCarousel(List<String> certUrls) {
    if (certUrls.isEmpty) return SizedBox(height: 120, child: Center(child: Text('Сертификации ещё не добавлены')));
    return SizedBox(
      height: 120,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: certUrls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, idx) {
          final url = certUrls[idx];
          return GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImage(url: url))),
            child: Container(
              width: 220,
              height: 110,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.white),
              child: ClipRRect(borderRadius: BorderRadius.circular(8), child: AdaptiveImage(url, fitOverride: BoxFit.scaleDown, width: 220, height: 110)),
            ),
          );
        },
      ),
    );
  }
}

class FullScreenImage extends StatelessWidget {
  final String url;
  final String? title;
  const FullScreenImage({required this.url, this.title, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ImageProvider provider = url.startsWith('assets/') ? AssetImage(url) : NetworkImage(url);
    return Scaffold(appBar: AppBar(title: Text(title ?? '')), body: PhotoView(imageProvider: provider, backgroundDecoration: const BoxDecoration(color: Colors.white)));
  }
}

class _ContactFormSection extends StatefulWidget {
  @override
  State<_ContactFormSection> createState() => _ContactFormSectionState();
}

class _ContactFormSectionState extends State<_ContactFormSection> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _send() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final message = _messageCtrl.text.trim();
    final subject = 'Запрос с сайта (Полуфабрикаты)';
    final body = 'Имя: $name\nE-mail: $email\n\nСообщение:\n$message';
    await launchEmail(context, 'sfp@orhei-vit.com', subject: subject, body: body);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: Form(
        key: _formKey,
        child: Column(children: [
          TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Имя', border: OutlineInputBorder()), validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите имя' : null),
          const SizedBox(height: 10),
          TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'E-mail', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress, validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Введите e-mail';
            final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
            if (!re.hasMatch(v.trim())) return 'Неверный e-mail';
            return null;
          }),
          const SizedBox(height: 10),
          TextFormField(controller: _messageCtrl, decoration: const InputDecoration(labelText: 'Сообщение', border: OutlineInputBorder()), minLines: 3, maxLines: 6, validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите сообщение' : null),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.send), label: const Text('Отправить'), onPressed: _send)),
            const SizedBox(width: 12),
          ]),
        ]),
      ),
    );
  }
}