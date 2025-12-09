// lib/screens/about_screen.dart
import 'package:flutter/material.dart';
import '../core/scroll_registrar.dart';
import '../core/utils.dart';
import '../widgets/media_helpers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';

class AboutCompanyScreen extends StatefulWidget {
  const AboutCompanyScreen({Key? key}) : super(key: key);
  @override
  _AboutCompanyScreenState createState() => _AboutCompanyScreenState();
}

class _AboutCompanyScreenState extends State<AboutCompanyScreen> {
  late Future<List<Map<String, dynamic>>> _futureMedia;
  late ScrollController _scrollController;
  List<Map<String, dynamic>> _media = [];

  @override
  void initState() {
    super.initState();
    _futureMedia = loadJsonAsset('assets/about_media.json');
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scroll_controller_safe());
    _futureMedia.then((list) => setState(() => _media = list));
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
    return Scaffold(
      appBar: AppBar(title: const Text('О нас')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureMedia,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done && _media.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_media.isEmpty) _media = snapshot.data ?? [];

          final items = _media.where((m) {
            try {
              return !((m['role'] == 'background') || (m['bg'] == true));
            } catch (_) {
              return true;
            }
          }).toList();

          if (items.isEmpty) {
            return ListView(
              controller: _scroll_controller_safe(),
              children: const [
                SizedBox(height: 40),
                Center(child: Text('Нет материалов для "О нас"')),
              ],
            );
          }

          return ListView(
            controller: _scroll_controller_safe(),
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AboutMediaDetailScreen(media: {'url': 'assets/images/f32i2d5k1o.png', 'title': 'ORHEI-VIT - СУТЬ КАЧЕСТВА, ТРАДИЦИЙ И ИННОВАЦИЙ', 'desc': '', 'thumbnail': 'assets/images/f32i2d5k1o.png'})),
                  );
                },
                child: Container(
                  height: 200,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                    color: Colors.white,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AdaptiveImage('assets/images/f32i2d5k1o.png', fitOverride: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const OrheiVitInfo(),
              const SizedBox(height: 24),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AboutMediaDetailScreen(media: {'url': 'assets/images/_5ado67b6a.jpg', 'title': 'ГЕОГРАФИЯ ПРОДАЖ', 'desc': '', 'thumbnail': 'assets/images/_5ado67b6a.jpg'})),
                  );
                },
                child: Container(
                  height: 200,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                    color: Colors.white,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: AdaptiveImage('assets/images/_5ado67b6a.jpg', fitOverride: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const OrheiVitInfo2(),
              const SizedBox(height: 24),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AboutMediaDetailScreen(media: {
                      'url': 'assets/videos/i1dlm9ijnv.mp4',
                      'title': 'КАЧЕСТВО И БЕЗОПАСНОСТЬ',
                      'desc': '',
                      'thumbnail': 'assets/images/3n8ruo2uen.jpg',
                      'type': 'video'
                    })),
                  );
                },
                child: Container(
                  height: 200,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                    color: Colors.white,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AdaptiveImage('assets/images/3n8ruo2uen.jpg', fitOverride: BoxFit.cover),
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const OrheiVitInfo3(),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class AboutMediaDetailScreen extends StatefulWidget {
  final Map<String, dynamic> media;

  const AboutMediaDetailScreen({required this.media, Key? key}) : super(key: key);

  @override
  _AboutMediaDetailScreenState createState() => _AboutMediaDetailScreenState();
}

class _AboutMediaDetailScreenState extends State<AboutMediaDetailScreen> {
  VideoPlayerController? _controller;
  bool _isPlaying = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    final mediaUrl = widget.media['url'].toString();
    if (mediaUrl.endsWith('.mp4') || widget.media['type'] == 'video') {
      _controller = VideoPlayerController.asset(mediaUrl)
        ..initialize().then((_) {
          setState(() {});
        })
        ..addListener(() {
          if (_controller!.value.position == _controller!.value.duration) {
            setState(() {
              _isPlaying = false;
              _showControls = true;
            });
          }
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _controller!.play();
        _showControls = false;
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _isPlaying) {
            setState(() => _showControls = false);
          }
        });
      } else {
        _controller!.pause();
        _showControls = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaUrl = widget.media['url'].toString();
    final isVideo = mediaUrl.endsWith('.mp4') || widget.media['type'] == 'video';
    final thumbnail = widget.media['thumbnail']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(widget.media['title']?.toString() ?? 'Детали')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                color: Colors.black,
              ),
              child: isVideo
                  ? _controller?.value.isInitialized == true
                  ? GestureDetector(
                onTap: () {
                  setState(() => _showControls = !_showControls);
                  if (_showControls) {
                    Future.delayed(const Duration(seconds: 3), () {
                      if (mounted && _isPlaying) {
                        setState(() => _showControls = false);
                      }
                    });
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                      child: VideoPlayer(_controller!),
                    ),
                    if (_showControls)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.3),
                            ],
                          ),
                        ),
                      ),
                    if (_showControls)
                      Center(
                        child: GestureDetector(
                          onTap: _togglePlayPause,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.7),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isPlaying ? Icons.pause : Icons.play_arrow,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              )
                  : Stack(
                fit: StackFit.expand,
                children: [
                  if (thumbnail.isNotEmpty)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                      child: AdaptiveImage(thumbnail, fitOverride: BoxFit.cover),
                    ),
                  const Center(child: CircularProgressIndicator(color: Colors.white)),
                ],
              )
                  : ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: AdaptiveImage(mediaUrl, fitOverride: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.media['title']?.toString() ?? '',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.media['desc']?.toString() ?? '',
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                  if (mediaDetailWidgets.containsKey(mediaUrl))
                    mediaDetailWidgets[mediaUrl]!,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrheiVitInfo extends StatelessWidget {
  const OrheiVitInfo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            '«Orhei-Vit» - лидер продукции из овощей и фруктов в Республике Молдова. Компании принадлежат самые популярные бренды в своих сегментах молдавского рынка, такие как Naturalis, VITA, VITA Baby, Gustos, Boom и др.',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
          SizedBox(height: 16),
          Text(
            '«Orhei-Vit» производит очень широкий ассортимент продукции: соки, нектары, детское питание, овощные консервы, джемы, варенье, а также полуфабрикаты: концентрированные соки, фруктовые и овощные пасты и пюре, ароматизаторы. В общей сложности это более 200 наименований продукции. Вся продукция изготавливается исключительно из натурального сырья.',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
          SizedBox(height: 16),
          Text(
            'Компания «Orhei-Vit» была основана в 1945 году с открытием Орхейского консервного завода. Сегодня «Orhei-Vit» имеет 3 филиала (Орхей, Каушаны, Бричаны), а также собственное сельскохозяйственное предприятие и дистрибьюторскую компанию. Центральный офис компании находится в Кишиневе.',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
          SizedBox(height: 16),
          Text(
            'В настоящее время мощности «Orhei-Vит» позволяют перерабатывать 100 млн. кг сырья в сезон, из которого производится 13 млн. литров концентрированного сока, 600 тыс. литров яблочного ароматизатора, 3 млн. кг яблочного пюре, 1 млн. кг абрикосового пюре, 1 млн кг персикового пюре, 3 млн кг сливового пюре и пасты, 2 млн кг грушевого, вишневого, тыквенного и морковного пюре, 3 млн фруктовых и овощных консервов, 3 млн консервированного зеленого горошка и 3 млн банок детского питания в год.',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class OrheiVitInfo2 extends StatelessWidget {
  const OrheiVitInfo2({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'География продаж «Орхей-Вит» обширна - более 35 стран, в том числе: Австрия, Бангладеш, Болгария, Венгрия, Великобритания, Германия, Грузия, Дания, Италия, Израиль, Замбия, Канада, Казахстан, Китай, Монголия, Индия, Южная Корея, Польша, Литва, Латвия, Эстония, Румыния, Украина, США и др.',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class OrheiVitInfo3 extends StatelessWidget {
  const OrheiVitInfo3({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Компания сертифицирована и одобрена мировыми покупателями и имеет несколько международных стандартов и систем управления безопасностью. Качество и безопасность нашей продукции основаны на гарантии того, что все ингредиенты, упаковочные материалы и производственные процессы подходят для изготовления безопасных и здоровых продуктов питания.',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
          SizedBox(height: 16),
          Text(
            'Компания «Orhei-Vit» внедрила на всех своих производственных линиях систему самоконтроля HACCP (Hazard Analysis and Critical Control Points), которая анализирует основные риски, определяет критические контрольные точки и принимает корректирующие меры в рамках цикла непрерывного совершенствования PDCA (plan, do, check and act).',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
          SizedBox(height: 16),
          Text(
            'Мониторинг и контроль качества нашей продукции и процессов проходит путем проверки соответствия заданным параметрам, регистрации результатов проверок и проведения лабораторных анализов (внутренних и внешних).',
            style: TextStyle(fontSize: 16, color: Colors.black, height: 1.5),
          ),
          SizedBox(height: 16),
        ],
      ),
    );
  }
}

final Map<String, Widget> mediaDetailWidgets = {
  'assets/images/f32i2d5k1o.png': const OrheiVitInfo(),
  'assets/images/_5ado67b6a.jpg': const OrheiVitInfo2(),
  'assets/videos/i1dlm9ijnv.mp4': const OrheiVitInfo3(),
};