// lib/screens/naturalis_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../core/scroll_registrar.dart';
import '../core/utils.dart';

class NaturalisScreen extends StatefulWidget {
  final String? initialCategoryId;
  final String? initialSubId;
  const NaturalisScreen({Key? key, this.initialCategoryId, this.initialSubId}) : super(key: key);

  @override
  _NaturalisScreenState createState() => _NaturalisScreenState();
}

class _NaturalisScreenState extends State<NaturalisScreen> {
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
      final raw = await rootBundle.loadString('assets/data/naturalis_catalog.json').catchError((_) => '');
      if (raw.isNotEmpty) {
        final decoded = json.decode(raw);
        if (decoded is Map && decoded['categories'] is List) {
          _categories = List<Map<String, dynamic>>.from(decoded['categories'].map((e) => Map<String, dynamic>.from(e)));
        } else if (decoded is List) {
          _categories = List<Map<String, dynamic>>.from(decoded.map((e) => Map<String, dynamic>.from(e)));
        }
      }
      if (_categories.isEmpty) _categories = _defaultHardcoded();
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
              'image': 'assets/images/naturalis/${slug}_sub$idx.png',
              'description': ''
            };
          });
        } else {
          cat['subs'] = (subs as List).map<Map<String, String>>((s) {
            if (s is Map) {
              return {
                'id': (s['id'] ?? '').toString(),
                'title': (s['title'] ?? '').toString(),
                'image': (s['image'] ?? '').toString(),
                'description': (s['description'] ?? '').toString()
              };
            }
            return {'id': '${slug}_sub1', 'title': 'Раздел 1', 'image': 'assets/images/naturalis/${slug}_sub1.png', 'description': ''};
          }).toList();
        }
      }

      setState(() { _loading = false; _loadError = null; });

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
                Navigator.push(context, MaterialPageRoute(builder: (_) => NaturalisSubsectionScreen(category: found['title'] ?? '', title: s['title'] ?? '', index: subs.indexOf(s) + 1, image: s['image'] ?? '', description: s['description'] ?? '')));
                return;
              }
            }
            Navigator.push(context, MaterialPageRoute(builder: (_) => NaturalisCategoryScreen(title: found['title'] ?? '', subs: subs, image: found['image'] ?? '')));
          });
        }
      }
    } catch (e) {
      setState(() { _loading = false; _loadError = e.toString(); _categories = _defaultHardcoded(); });
    }
  }

  List<Map<String, dynamic>> _defaultHardcoded() {
    final base = [
      {'id':'naturalis_1','title':'Naturalis Фрукты','image':'assets/images/naturalis_1.png','subcount':10},
      {'id':'naturalis_2','title':'Naturalis Нектары','image':'assets/images/naturalis_2.png','subcount':21},
      {'id':'naturalis_3','title':'Naturalis Специальные','image':'assets/images/naturalis_3.png','subcount':8},
    ];
    return base.map((c) {
      final id = c['id'] as String;
      final count = c['subcount'] as int;
      c['subs'] = List.generate(count, (i) => {
        'id': '${id}_sub${i+1}',
        'title': 'Раздел ${i+1}',
        'image': 'assets/images/naturalis/${id}_sub${i+1}.png',
        'description': ''
      });
      return c;
    }).toList();
  }

  String _slugifyToLatin(String s) {
    var res = s.toLowerCase();
    res = res.replaceAll(RegExp(r'[\s\-_]+'), '');
    res = res.replaceAll(RegExp(r'[^a-z0-9]'), '');
    return res;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(title: const Text('Naturalis')), body: const Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Naturalis')),
      body: ListView(
        controller: _scroll_controller_safe(),
        padding: const EdgeInsets.all(12),
        children: [
          AdaptiveImage('assets/images/naturalis.png', width: 200, height: 160, fitOverride: BoxFit.scaleDown),
          const SizedBox(height: 12),
          const Text('Naturalis', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._categories.map((cat) {
            final title = cat['title'] ?? '';
            final img = cat['image'] ?? '';
            final subs = List<Map<String,String>>.from(cat['subs'] ?? []);
            return Card(child: ListTile(
              leading: SizedBox(width:64, height:64, child: AdaptiveImage(img, fitOverride: BoxFit.scaleDown)),
              title: Text(title.toString()),
              subtitle: Text('Позиции: ${subs.length}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NaturalisCategoryScreen(title: title.toString(), subs: subs, image: img.toString()))),
            ));
          }).toList(),
        ],
      ),
    );
  }
}

class NaturalisCategoryScreen extends StatefulWidget {
  final String title;
  final String image;
  final List<Map<String, String>> subs;
  const NaturalisCategoryScreen({required this.title, required this.subs, this.image = '', Key? key}) : super(key: key);
  @override
  _NaturalisCategoryScreenState createState() => _NaturalisCategoryScreenState();
}

class _NaturalisCategoryScreenState extends State<NaturalisCategoryScreen> {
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
    final headerImage = widget.image.isNotEmpty ? widget.image : 'assets/images/naturalis/${widget.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '')}_cat.png';
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(controller: _scroll_controller_safe(), padding: const EdgeInsets.all(12), children: [
        GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NaturalisFullScreenImage(url: headerImage, title: widget.title))),
            child: Container(height: 160, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white),
                child: ClipRRect(borderRadius: BorderRadius.circular(12), child: AdaptiveImage(headerImage, fitOverride: BoxFit.scaleDown, width: double.infinity, height: 160)))),
        const SizedBox(height: 12),
        Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: widget.subs.length, separatorBuilder: (_,__) => const SizedBox(height:8), itemBuilder: (context, idx) {
          final sub = widget.subs[idx];
          final img = sub['image'] ?? '';
          return Card(child: ListTile(leading: SizedBox(width:64, height:64, child: AdaptiveImage(img, fitOverride: BoxFit.scaleDown)), title: Text(sub['title'] ?? ''), trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NaturalisSubsectionScreen(category: widget.title, title: sub['title'] ?? '', index: idx+1, image: img, description: sub['description'] ?? ''))),
          ));
        }),
      ]),
    );
  }
}

class NaturalisSubsectionScreen extends StatelessWidget {
  final String category;
  final String title;
  final int index;
  final String image;
  final String description;
  const NaturalisSubsectionScreen({
    required this.category,
    required this.title,
    required this.index,
    this.image = '',
    this.description = '',
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final slug = category.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
    final fallback = 'assets/images/naturalis/${slug}_sub${index}.png';
    final img = image.isNotEmpty ? image : fallback;
    return Scaffold(
      appBar: AppBar(title: Text('$category — $title')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NaturalisFullScreenImage(url: img, title: title)),
              ),
              child: Container(
                height: 150,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AdaptiveImage(img, fitOverride: BoxFit.scaleDown, width: double.infinity, height: 150),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (description.isNotEmpty)
              Text(description, style: const TextStyle(fontSize: 15, height: 1.4))
            else
              const Text('Здесь описание...'),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class NaturalisFullScreenImage extends StatelessWidget {
  final String url;
  final String? title;
  const NaturalisFullScreenImage({required this.url, this.title, Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final provider = url.startsWith('assets/') ? AssetImage(url) as ImageProvider : NetworkImage(url);
    return Scaffold(
      appBar: AppBar(title: Text(title ?? 'Изображение')),
      body: Container(color: Colors.black, child: Center(child: InteractiveViewer(maxScale: 5.0, child: AdaptiveImage(url, fitOverride: BoxFit.contain)))),
    );
  }
}
