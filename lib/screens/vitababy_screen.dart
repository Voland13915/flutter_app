// lib/screens/vitababy_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../core/scroll_registrar.dart';
import '../core/utils.dart';

class VitaBabyScreen extends StatefulWidget {
  final String? initialCategoryId;
  final String? initialSubId;
  const VitaBabyScreen({Key? key, this.initialCategoryId, this.initialSubId}) : super(key: key);
  @override _VitaBabyScreenState createState() => _VitaBabyScreenState();
}

class _VitaBabyScreenState extends State<VitaBabyScreen> {
  late ScrollController _scrollController;
  List<Map<String,dynamic>> _categories = [];
  bool _loading = true;
  String? _loadError;

  @override void initState() { super.initState(); _scroll_controller_init(); _loadCatalog(); }
  void _scroll_controller_init() { _scrollController = ScrollController(); ScrollRegistrar.register(_scrollController); }
  @override void dispose() { ScrollRegistrar.unregister(_scroll_controller_safe()); try { _scroll_controller_safe().dispose(); } catch (_) {} super.dispose(); }
  ScrollController _scroll_controller_safe() => _scrollController;

  Future<void> _loadCatalog() async {
    try {
      final raw = await rootBundle.loadString('assets/data/vitababy_catalog.json').catchError((_) => '');
      if (raw.isNotEmpty) {
        final decoded = json.decode(raw);
        if (decoded is Map && decoded['categories'] is List) {
          _categories = List<Map<String,dynamic>>.from(decoded['categories'].map((e) => Map<String,dynamic>.from(e)));
        }
      }
      if (_categories.isEmpty) _categories = _defaultHardcoded();
      for (final c in _categories) {
        final title = (c['title'] ?? '').toString();
        final slug = (c['id'] ?? _slugifyToLatin(title)).toString();
        final subs = c['subs'];
        if (subs == null || subs is! List) {
          final count = (c['subcount'] ?? 0) as int;
          c['subs'] = List.generate(count, (i) => {'id':'${slug}_sub${i+1}','title':'Раздел ${i+1}','image':'assets/images/vitababy/${slug}_sub${i+1}.png','description':''});
        } else {
          c['subs'] = (subs as List).map<Map<String,String>>((s)=> Map<String,String>.from(s)).toList();
        }
      }
      setState(()=> _loading=false);
      if (widget.initialCategoryId != null && widget.initialCategoryId!.isNotEmpty) {
        final cid = widget.initialCategoryId!;
        final found = _categories.firstWhere((c)=> (c['id'] ?? '') == cid, orElse: ()=>{});
        if (found.isNotEmpty && mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final subs = List<Map<String,String>>.from(found['subs'] ?? []);
            if (widget.initialSubId != null && widget.initialSubId!.isNotEmpty) {
              final sid = widget.initialSubId!;
              final s = subs.firstWhere((x)=> (x['id'] ?? '')==sid, orElse: ()=>{});
              if (s.isNotEmpty) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => VitaBabySubsectionScreen(category: found['title'] ?? '', title: s['title'] ?? '', index: subs.indexOf(s)+1, image: s['image'] ?? '', description: s['description'] ?? '')));
                return;
              }
            }
            Navigator.push(context, MaterialPageRoute(builder: (_) => VitaBabyCategoryScreen(title: found['title'] ?? '', subs: subs, image: found['image'] ?? '')));
          });
        }
      }
    } catch (e) {
      setState(()=> _loading=false); _loadError = e.toString(); _categories = _defaultHardcoded();
    }
  }

  List<Map<String,dynamic>> _defaultHardcoded() {
    final base = [
      {'id':'vitababy_1','title':'Vita Baby Пюре A','image':'assets/images/vitababy_1.png','subcount':14},
      {'id':'vitababy_2','title':'Vita Baby Пюре B','image':'assets/images/vitababy_2.png','subcount':10},
    ];
    return base.map((c){ final id = c['id'] as String; final count = c['subcount'] as int; c['subs'] = List.generate(count, (i) => {'id':'${id}_sub${i+1}','title':'Раздел ${i+1}','image':'assets/images/vitababy/${id}_sub${i+1}.png','description':''}); return c; }).toList();
  }

  String _slugifyToLatin(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s\-_]+'), '').replaceAll(RegExp(r'[^a-z0-9]'), '');

  @override Widget build(BuildContext context) {
    if (_loading) return Scaffold(appBar: AppBar(title: const Text('Vita Baby')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(appBar: AppBar(title: const Text('Vita Baby')), body: ListView(controller: _scroll_controller_safe(), padding: const EdgeInsets.all(12), children: [
      AdaptiveImage('assets/images/vita_baby.png', width: 200, height: 160, fitOverride: BoxFit.scaleDown), const SizedBox(height: 12),
      const SizedBox(height: 12),
      const Text('Vita Baby', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      ..._categories.map((cat){ final title = cat['title'] ?? ''; final img = cat['image'] ?? ''; final subs = List<Map<String,String>>.from(cat['subs'] ?? []); return Card(child: ListTile(leading: SizedBox(width:64,height:64,child: AdaptiveImage(img, fitOverride: BoxFit.scaleDown)), title: Text(title.toString()), subtitle: Text('Позиции: ${subs.length}'), onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_) => VitaBabyCategoryScreen(title: title.toString(), subs: subs, image: img.toString()))))); }).toList(),
    ]));
  }
}

class VitaBabyCategoryScreen extends StatefulWidget {
  final String title; final String image; final List<Map<String,String>> subs;
  const VitaBabyCategoryScreen({required this.title, required this.subs, this.image = '', Key? key}) : super(key: key);
  @override _VitaBabyCategoryScreenState createState() => _VitaBabyCategoryScreenState();
}

class _VitaBabyCategoryScreenState extends State<VitaBabyCategoryScreen> {
  late ScrollController _scrollController;
  @override void initState() { super.initState(); _scroll_controller_init(); }
  void _scroll_controller_init(){ _scrollController = ScrollController(); ScrollRegistrar.register(_scrollController); }
  @override void dispose(){ ScrollRegistrar.unregister(_scroll_controller_safe()); try{ _scroll_controller_safe().dispose(); } catch(_){} super.dispose(); }
  ScrollController _scroll_controller_safe() => _scrollController;

  @override Widget build(BuildContext context) {
    final headerImage = widget.image.isNotEmpty ? widget.image : 'assets/images/vitababy/${widget.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '')}_cat.png';
    return Scaffold(appBar: AppBar(title: Text(widget.title)), body: ListView(controller: _scroll_controller_safe(), padding: const EdgeInsets.all(12), children: [
      GestureDetector(onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_) => VitaBabyFullScreenImage(url: headerImage, title: widget.title))), child: Container(height:160, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.white), child: ClipRRect(borderRadius: BorderRadius.circular(12), child: AdaptiveImage(headerImage, fitOverride: BoxFit.scaleDown, width: double.infinity, height: 160)))),
      const SizedBox(height:12),
      Text(widget.title, style: const TextStyle(fontSize:20, fontWeight: FontWeight.bold)),
      const SizedBox(height:8),
      ListView.separated(shrinkWrap:true, physics: const NeverScrollableScrollPhysics(), itemCount: widget.subs.length, separatorBuilder: (_,__) => const SizedBox(height:8), itemBuilder: (context, idx) {
        final s = widget.subs[idx];
        return Card(child: ListTile(leading: SizedBox(width:64,height:64,child: AdaptiveImage(s['image'] ?? '', fitOverride: BoxFit.scaleDown)), title: Text(s['title'] ?? ''), trailing: const Icon(Icons.chevron_right), onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_) => VitaBabySubsectionScreen(category: widget.title, title: s['title'] ?? '', index: idx+1, image: s['image'] ?? '', description: s['description'] ?? '')))));
      }),
    ]));
  }
}

class VitaBabySubsectionScreen extends StatelessWidget {
  final String category;
  final String title;
  final int index;
  final String image;
  final String description;
  const VitaBabySubsectionScreen({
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
    final fallback = 'assets/images/vitababy/${slug}_sub${index}.png';
    final img = image.isNotEmpty ? image : fallback;
    return Scaffold(
      appBar: AppBar(title: Text('$category — $title')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VitaBabyFullScreenImage(url: img, title: title))),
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
            const Text('Описание...'),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

class VitaBabyFullScreenImage extends StatelessWidget {
  final String url; final String? title;
  const VitaBabyFullScreenImage({required this.url, this.title, Key? key}) : super(key: key);
  @override Widget build(BuildContext context) { return Scaffold(appBar: AppBar(title: Text(title ?? 'Изображение')), body: Container(color: Colors.black, child: Center(child: InteractiveViewer(maxScale:5.0, child: AdaptiveImage(url, fitOverride: BoxFit.contain))))); }
}
