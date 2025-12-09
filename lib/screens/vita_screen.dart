// lib/screens/vita_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../core/scroll_registrar.dart';
import '../core/utils.dart';

class VitaScreen extends StatefulWidget {
  final String? initialCategoryId;
  final String? initialSubId;
  const VitaScreen({Key? key, this.initialCategoryId, this.initialSubId}) : super(key: key);
  @override
  _VitaScreenState createState() => _VitaScreenState();
}

class _VitaScreenState extends State<VitaScreen> {
  late ScrollController _scrollController;
  List<Map<String, dynamic>> _categories = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _scroll_controller_init();
    _loadCatalog();
  }

  void _scroll_controller_init() {
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scrollController);
  }

  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scroll_controller_safe().dispose(); } catch (_) {}
    super.dispose();
  }

  ScrollController _scroll_controller_safe() => _scrollController;

  Future<void> _loadCatalog() async {
    try {
      final raw = await rootBundle.loadString('assets/data/vita_catalog.json').catchError((_) => '');
      if (raw.isNotEmpty) {
        final decoded = json.decode(raw);
        if (decoded is Map && decoded['categories'] is List) {
          _categories = List<Map<String, dynamic>>.from(decoded['categories'].map((e) => Map<String, dynamic>.from(e)));
        } else if (decoded is List) {
          _categories = List<Map<String, dynamic>>.from(decoded.map((e) => Map<String, dynamic>.from(e)));
        }
      }

      if (_categories.isEmpty) {
        _categories = _defaultHardcodedCategories();
      }

      for (final cat in _categories) {
        final title = (cat['title'] ?? '').toString();
        final slug = (cat['id'] ?? _slugifyToLatin(title)).toString();
        final subs = cat['subs'];
        if (subs == null || subs is! List) {
          final count = (cat['subcount'] ?? 0) as int;
          cat['subs'] = List.generate(count, (i) {
            final idx = i + 1;
            return {
              'id': '${slug}_sub$idx',
              'title': 'Раздел $idx',
              'image': 'assets/images/vita/${slug}_sub$idx.png',
              'description': ''
            };
          });
        } else {
          cat['subs'] = (subs as List).map<Map<String, String>>((s) {
            if (s is Map) {
              final sid = (s['id'] ?? '${slug}_sub${(s['index'] ?? '')}').toString();
              final stitle = (s['title'] ?? 'Раздел').toString();
              final simg = (s['image'] ?? 'assets/images/vita/${slug}_sub${(s['index'] ?? '1')}.png').toString();
              final sdesc = (s['description'] ?? '').toString();
              return {'id': sid, 'title': stitle, 'image': simg, 'description': sdesc};
            }
            return {'id': '${slug}_sub1', 'title': 'Раздел 1', 'image': 'assets/images/vita/${slug}_sub1.png', 'description': ''};
          }).toList();
        }
      }

      setState(() {
        _loading = false;
        _loadError = null;
      });

      if (widget.initialCategoryId != null && widget.initialCategoryId!.isNotEmpty) {
        final cid = widget.initialCategoryId!;
        final found = _categories.firstWhere((c) => (c['id'] ?? '') == cid, orElse: () => {});
        if (found.isNotEmpty && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final subs = List<Map<String, String>>.from(found['subs'] ?? []);
            if (widget.initialSubId != null && widget.initialSubId!.isNotEmpty) {
              final sid = widget.initialSubId!;
              final s = subs.firstWhere((x) => (x['id'] ?? '') == sid, orElse: () => {});
              if (s.isNotEmpty) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => VitaSubsectionScreen(category: found['title'] ?? '', title: s['title'] ?? '', index: subs.indexOf(s) + 1, image: s['image'] ?? '', description: s['description'] ?? '')));
                return;
              }
            }
            Navigator.push(context, MaterialPageRoute(builder: (_) => VitaCategoryScreen(title: found['title'] ?? '', subs: subs.cast<Map<String,String>>(), image: found['image'] ?? '')));
          });
        }
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _loadError = e.toString();
        _categories = _defaultHardcodedCategories();
      });
    }
  }

  List<Map<String, dynamic>> _defaultHardcodedCategories() {
    return [
      {
        'id': 'vita_disney',
        'title': 'Vita Disney',
        'image': 'assets/images/vita_disney.png',
        'subcount': 8,
        'subs': List.generate(8, (i) => {
          'id': 'vita_disney_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_disney_sub${i + 1}.png',
          'description': ''
        })
      },
      {
        'id': 'vita_0250',
        'title': 'Vita 0.250Л',
        'image': 'assets/images/vita_0250.png',
        'subcount': 11,
        'subs': List.generate(11, (i) => {
          'id': 'vita_0250_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_0250_sub${i + 1}.png',
          'description': ''
        })
      },
      {
        'id': 'vita_1l',
        'title': 'VITA 1Л',
        'image': 'assets/images/vita_1l.png',
        'subcount': 13,
        'subs': List.generate(13, (i) => {
          'id': 'vita_1l_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_1l_sub${i + 1}.png',
          'description': ''
        })
      },
      {
        'id': 'vita_premium_1l',
        'title': 'Vita Premium 1Л',
        'image': 'assets/images/vita_premium_1l.png',
        'subcount': 16,
        'subs': List.generate(16, (i) => {
          'id': 'vita_premium_1l_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_premium_1l_sub${i + 1}.png',
          'description': ''
        })
      },
      {
        'id': 'vita_fruit_cans',
        'title': 'Vita Фруктовые консервы',
        'image': 'assets/images/vita_fruit_cans.jpg',
        'subcount': 12,
        'subs': List.generate(12, (i) => {
          'id': 'vita_fruit_cans_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_fruit_cans_sub${i + 1}.png',
          'description': ''
        })
      },
      {
        'id': 'vita_jam',
        'title': 'Vita Джем',
        'image': 'assets/images/vita_jam.png',
        'subcount': 9,
        'subs': List.generate(9, (i) => {
          'id': 'vita_jam_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_jam_sub${i + 1}.png',
          'description': ''
        })
      },
      {
        'id': 'vita_premium_jam',
        'title': 'Vita Premium Джем',
        'image': 'assets/images/vita_premium_jam.jpg',
        'subcount': 6,
        'subs': List.generate(6, (i) => {
          'id': 'vita_premium_jam_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_premium_jam_sub${i + 1}.png',
          'description': ''
        })
      },
      {
        'id': 'vita_veg_cans',
        'title': 'Vita Овощные консервы',
        'image': 'assets/images/vita_veg_cans.png',
        'subcount': 9,
        'subs': List.generate(9, (i) => {
          'id': 'vita_veg_cans_sub${i + 1}',
          'title': 'Раздел ${i + 1}',
          'image': 'assets/images/vita/vita_veg_cans_sub${i + 1}.png',
          'description': ''
        })
      },
    ];
  }

  String _slugifyToLatin(String s) {
    if (s.isEmpty) return '';
    const tr = {
      'а': 'a','б': 'b','в': 'v','г': 'g','д': 'd','е': 'e','ё': 'yo','ж': 'zh','з': 'z','и': 'i','й': 'y',
      'к': 'k','л': 'l','м': 'm','н': 'n','о': 'o','п': 'p','р': 'r','с': 's','т': 't','у': 'u','ф': 'f',
      'х': 'kh','ц': 'ts','ч': 'ch','ш': 'sh','щ': 'sch','ъ': '','ы': 'y','ь': '','э': 'e','ю': 'yu','я': 'ya'
    };
    var res = s.toLowerCase();
    tr.forEach((k, v) => res = res.replaceAll(k, v));
    res = res.replaceAll(RegExp(r'[\s\-_]+'), '');
    res = res.replaceAll(RegExp(r'[^a-z0-9]'), '');
    return res;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(title: const Text('VITA — категории')), body: const Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('VITA — категории')),
      body: ListView(
        controller: _scroll_controller_safe(),
        padding: const EdgeInsets.all(12),
        children: [
          Center(
            child: Column(
              children: [
                AdaptiveImage('assets/images/vita.png', width: 200, height: 160, fitOverride: BoxFit.scaleDown),
                const SizedBox(height: 12),
                const Text('VITA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
              ],
            ),
          ),
          if (_loadError != null)
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0), child: Text('Ошибка загрузки данных: $_loadError', style: const TextStyle(color: Colors.red))),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final cat = _categories[idx];
              final title = (cat['title'] ?? 'Категория').toString();
              final image = (cat['image'] ?? '').toString();
              final subs = List<Map<String, String>>.from(cat['subs'] ?? []);
              final imgPath = image.isNotEmpty ? image : 'assets/images/vita/${_slugifyToLatin(title)}_cat.png';

              return Card(
                elevation: 2,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  leading: GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImageScreen(url: imgPath, title: title))),
                      child: SizedBox(width: 76, height: 76, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: AdaptiveImage(imgPath, fitOverride: BoxFit.scaleDown, width: 76, height: 76)))),
                  title: Text(title),
                  subtitle: Text('Ассортимент: ${subs.length} позиций'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VitaCategoryScreen(title: title, subs: subs, image: imgPath))),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class VitaCategoryScreen extends StatefulWidget {
  final String title;
  final String image;
  final List<Map<String, String>> subs;
  const VitaCategoryScreen({required this.title, required this.subs, this.image = '', Key? key}) : super(key: key);
  @override
  _VitaCategoryScreenState createState() => _VitaCategoryScreenState();
}

class _VitaCategoryScreenState extends State<VitaCategoryScreen> {
  late ScrollController _scrollController;
  @override
  void initState() {
    super.initState();
    _scroll_controller_init();
  }
  void _scroll_controller_init() {
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scrollController);
  }
  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scroll_controller_safe().dispose(); } catch (_) {}
    super.dispose();
  }
  ScrollController _scroll_controller_safe() => _scrollController;

  @override
  Widget build(BuildContext context) {
    final headerImage = widget.image.isNotEmpty ? widget.image : 'assets/images/vita/${widget.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '')}_cat.png';
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        controller: _scroll_controller_safe(),
        padding: const EdgeInsets.all(12),
        children: [
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImageScreen(url: headerImage, title: widget.title))),
              child: Container(height: 160, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: AdaptiveImage(headerImage, fitOverride: BoxFit.scaleDown, width: double.infinity, height: 160)))),
          const SizedBox(height: 12),
          Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Ниже — список подразделов. Нажмите на подраздел, чтобы открыть страницу с фото и содержимым.'),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.subs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              final sub = widget.subs[idx];
              final subTitle = sub['title'] ?? 'Раздел ${idx + 1}';
              final imgPath = sub['image'] ?? '';
              return Card(child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                leading: SizedBox(width: 64, height: 64, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: AdaptiveImage(imgPath, fitOverride: BoxFit.scaleDown, width: 64, height: 64))),
                title: Text(subTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VitaSubsectionScreen(category: widget.title, title: subTitle, index: idx + 1, image: imgPath, description: sub['description'] ?? ''))),
              ));
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class VitaSubsectionScreen extends StatefulWidget {
  final String category;
  final String title;
  final int index;
  final String image;
  final String description;
  const VitaSubsectionScreen({required this.category, required this.title, required this.index, this.image = '', this.description = '', Key? key}) : super(key: key);
  @override
  _VitaSubsectionScreenState createState() => _VitaSubsectionScreenState();
}

class _VitaSubsectionScreenState extends State<VitaSubsectionScreen> {
  late ScrollController _scrollController;
  @override
  void initState() {
    super.initState();
    _scroll_controller_init();
  }
  void _scroll_controller_init() {
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scrollController);
  }
  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scroll_controller_safe().dispose(); } catch (_) {}
    super.dispose();
  }
  ScrollController _scroll_controller_safe() => _scrollController;

  @override
  Widget build(BuildContext context) {
    final slug = widget.category.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
    final fallbackImg = 'assets/images/vita/${slug}_sub${widget.index}.png';
    final img = widget.image.isNotEmpty ? widget.image : fallbackImg;

    return Scaffold(
      appBar: AppBar(title: Text('${widget.category} — ${widget.title}')),
      body: SingleChildScrollView(
        controller: _scroll_controller_safe(),
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImageScreen(url: img, title: widget.title))),
              child: Container(height: 150, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: AdaptiveImage(img, fitOverride: BoxFit.scaleDown, width: double.infinity, height: 150)))),
          const SizedBox(height: 14),
          Text(widget.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (widget.description.isNotEmpty) Text(widget.description, style: const TextStyle(fontSize: 15, height: 1.4)) else const Text('Здесь можно поместить техническое описание, состав, упаковки, Brix, рецептуру и т.д.'),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

class FullScreenImageScreen extends StatelessWidget {
  final String url;
  final String? title;
  const FullScreenImageScreen({required this.url, this.title, Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final provider = url.startsWith('assets/') ? AssetImage(url) as ImageProvider : NetworkImage(url);
    return Scaffold(
      appBar: AppBar(title: Text(title ?? 'Изображение')),
      body: Container(color: Colors.black, child: Center(child: InteractiveViewer(maxScale: 5.0, child: AdaptiveImage(url, fitOverride: BoxFit.contain)))),
    );
  }
}
