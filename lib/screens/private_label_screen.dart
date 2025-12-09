// lib/screens/private_label_screen.dart
import 'package:flutter/material.dart';
import '../core/scroll_registrar.dart';
import '../core/utils.dart';
import '../widgets/media_helpers.dart';

class PrivateLabelScreen extends StatefulWidget {
  const PrivateLabelScreen({Key? key}) : super(key: key);

  @override
  _PrivateLabelScreenState createState() => _PrivateLabelScreenState();
}

class _PrivateLabelScreenState extends State<PrivateLabelScreen> {
  late Future<List<Map<String, dynamic>>> _futureMedia;
  late ScrollController _scrollController;
  List<Map<String, dynamic>> _media = [];

  @override
  void initState() {
    super.initState();
    _futureMedia = loadJsonAsset('assets/private_label_media.json');
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scroll_controller_safe());
    _futureMedia.then((list) => setState(() => _media = list));
  }

  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scrollController.dispose(); } catch (_) {}
    super.dispose();
  }

  ScrollController _scroll_controller_safe() => _scrollController;

  Widget _centeredHeadline(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 16.0),
      child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
    );
  }

  Widget _titleInfoBlock(String title, String info) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
      child: Column(
        children: [
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(info, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.35)),
        ],
      ),
    );
  }

  Widget _imageTile(String url) {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImage(url: url))),
          child: Container(color: Colors.white, child: AdaptiveImage(url, fitOverride: BoxFit.scaleDown)),
        ),
      ),
    );
  }

  Widget _buildCarousel(List<String> urls, {required String emptyText}) {
    if (urls.isEmpty) {
      return SizedBox(height: 140, child: Center(child: Text(emptyText)));
    }
    return SizedBox(
      height: 140,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, idx) {
          return SizedBox(width: 220, child: _imageTile(urls[idx]));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Private Label / Контрактное производство')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureMedia,
        builder: (context, snapshot) {
          final media = snapshot.data ?? _media;
          final certs = media.where((m) {
            final t = (m['type'] ?? '').toString().toLowerCase();
            return t == 'cert' || t == 'certificate' || t == 'certification';
          }).map((m) => (m['url'] ?? '').toString()).where((u) => u.isNotEmpty).toList();

          final packs = media.where((m) {
            final t = (m['type'] ?? '').toString().toLowerCase();
            return t == 'pack' || t == 'packaging' || t == 'package';
          }).map((m) => (m['url'] ?? '').toString()).where((u) => u.isNotEmpty).toList();

          final certsLimited = certs.length > 8 ? certs.sublist(0, 8) : certs;
          final packsLimited = packs.length > 6 ? packs.sublist(0, 6) : packs;

          return SingleChildScrollView(
            controller: _scroll_controller_safe(),
            padding: const EdgeInsets.symmetric(vertical: 18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _centeredHeadline('Уважаемые потенциальные Клиенты / Партнёры'),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    'Компания ”Orhei-Vit” предоставляет возможность для розлива соков и производства консерваций под Вашим собственным брендом, которая может быть оправданным несколькими ключевыми аргументами:',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),
                ),
                const SizedBox(height: 20),
                _titleInfoBlock(
                  '1. ПРОФЕССИОНАЛИЗМ И КОМПЕТЕНТНОСТЬ',
                  '„Orhei-Vit” - признанная компания в перерабатывающей промышленности Республики Молдова, имеющая многолетний опыт (более 75 лет) в производстве соков и консервов. Наши современные технические возможности и ‘ноу-хау’ (know-how) обеспечивают высокое качество конечного продукта, что очень важно для развития и поддержания репутации вашего бренда.',
                ),
                _titleInfoBlock(
                  '2. ЭКОНОМИЯ РЕСУРСОВ',
                  'Сотрудничество с «Orhei-Vit» позволит вам избежать необходимости инвестировать в собственные производственные мощности, что значительно сократит первоначальные капитальные затраты и упростит процесс вывода продукта на рынок.',
                ),
                _titleInfoBlock(
                  '3. МАСШТАБИРУЕМОСТЬ',
                  'Компания «Orhei-Vit» способна обрабатывать большие объемы заказов, что дает вам возможность гибко управлять производственными потоками в соответствии с рыночным спросом, не беспокоясь об ограничении производственных мощностей.',
                ),
                _titleInfoBlock(
                  '4. КОНТРОЛЬ КАЧЕСТВА',
                  'Компания Orhei-Vit придерживается строгих стандартов качества и гарантирует, что каждая партия продукции соответствует местным и международным стандартам безопасности пищевых продуктов. Мы сертифицированы.',
                ),
                _titleInfoBlock(
                  '5. ЛОГИСТИЧЕСКИЕ ПРЕИМУЩЕСТВА',
                  'Сотрудничая с «Орхей-Вит», вы сможете сократить логистические расходы и время доставки продукции до конечного потребителя, что позволит ускорить цикл оборачиваемости товара и улучшить управление запасами.',
                ),
                _titleInfoBlock(
                  '6. СОСРЕДОТОЧЬТЕСЬ НА МАРКЕТИНГЕ И ПРОДАЖАХ',
                  'Освободив ресурсы, которые могли бы быть потрачены на управление производством, ваша компания сможет сосредоточиться на маркетинге, продажах и развитии бренда, что является ключом к успеху на конкурентном рынке.',
                ),
                const SizedBox(height: 18),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12.0), child: Text('Международные сертификации', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600))),
                const SizedBox(height: 8),
                _buildCarousel(certsLimited, emptyText: 'Сертификации пока не добавлены (ожидается JSON).'),
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Мы рады предложить вам возможность использовать упаковку Tetra Pak, стекло, жестебанка под собственной торговой маркой для вашей продукции.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12.0), child: Text('Варианты упаковки', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600))),
                const SizedBox(height: 8),
                _buildCarousel(packsLimited, emptyText: 'Фотографии упаковки пока не добавлены (ожидается JSON).'),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}
