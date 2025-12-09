// lib/widgets/media_helpers.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../core/utils.dart';
import '../core/scroll_registrar.dart';

class FullScreenImage extends StatelessWidget {
  final String url;
  final String? title;
  const FullScreenImage({required this.url, this.title, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = url.startsWith('assets/') ? AssetImage(url) as ImageProvider : NetworkImage(url);
    return Scaffold(
      appBar: AppBar(title: Text(title ?? '')),
      body: PhotoView(
        imageProvider: provider,
        backgroundDecoration: const BoxDecoration(color: Colors.white),
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  final String? title;
  const VideoPlayerScreen({required this.videoUrl, this.title, Key? key}) : super(key: key);

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}
class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      if (widget.videoUrl.startsWith('assets/')) {
        _videoController = VideoPlayerController.asset(widget.videoUrl);
      } else {
        _videoController = VideoPlayerController.network(widget.videoUrl);
      }
      await _videoController!.initialize();
      _chewieController = ChewieController(videoPlayerController: _videoController!, autoPlay: true, looping: false);
      setState(() => _isReady = true);
    } catch (e) {
      debugPrint('Video fullscreen init error: $e');
      setState(() => _isReady = false);
    }
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? 'Видео')),
      body: Center(
        child: _isReady && _chewieController != null
            ? Chewie(controller: _chewieController!)
            : const CircularProgressIndicator(),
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
  VideoPlayerController? _previewVideoController;
  bool _videoPreviewReady = false;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    ScrollRegistrar.register(_scrollController);
    _initPreviewIfVideo();
  }

  Future<void> _initPreviewIfVideo() async {
    try {
      final isVideo = (widget.media['type'] ?? '').toString().toLowerCase() == 'video';
      if (!isVideo) return;
      final url = (widget.media['url'] ?? '').toString();
      if (url.isEmpty) return;

      if (url.startsWith('assets/')) {
        _previewVideoController = VideoPlayerController.asset(url);
      } else {
        _previewVideoController = VideoPlayerController.network(url);
      }
      await _previewVideoController!.initialize();
      _previewVideoController!.setLooping(true);
      _previewVideoController!.play();
      setState(() => _videoPreviewReady = true);
    } catch (e) {
      debugPrint('preview video init error: $e');
      setState(() => _videoPreviewReady = false);
    }
  }

  @override
  void dispose() {
    ScrollRegistrar.unregister(_scroll_controller_safe());
    try { _scroll_controller_safe().dispose(); } catch (_) {}
    _previewVideoController?.dispose();
    super.dispose();
  }

  ScrollController _scroll_controller_safe() => _scrollController;

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    final url = (media['url'] ?? '').toString();
    final isVideo = (media['type'] ?? '').toString().toLowerCase() == 'video';
    final thumb = (media['thumbnail'] ?? url).toString();

    final screenH = MediaQuery.of(context).size.height;
    final expandedH = screenH * 0.40;

    final heroTag = safeHeroTag(media);
    final title = (media['title'] ?? '').toString();
    final desc = (media['desc'] ?? '').toString();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        controller: _scroll_controller_safe(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: heroTag,
              child: Container(
                width: double.infinity,
                height: expandedH,
                color: Colors.black,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (isVideo)
                      (_videoPreviewReady && _previewVideoController != null
                          ? FittedBox(
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: _previewVideoController!.value.size.width,
                          height: _previewVideoController!.value.size.height,
                          child: VideoPlayer(_previewVideoController!),
                        ),
                      )
                          : (thumb.startsWith('assets/')
                          ? Image.asset(thumb, fit: BoxFit.cover)
                          : CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover, placeholder: (c, u) => Container(color: Colors.grey[200]))))
                    else
                      (thumb.startsWith('assets/')
                          ? Image.asset(thumb, fit: BoxFit.cover)
                          : CachedNetworkImage(imageUrl: thumb, fit: BoxFit.cover, placeholder: (c, u) => Container(color: Colors.grey[200]))),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            if (title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),

            if (title.isNotEmpty) const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: desc.isNotEmpty ? Text(desc, style: const TextStyle(fontSize: 16)) : const SizedBox.shrink(),
            ),

            const SizedBox(height: 18),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Wrap(
                spacing: 12.0,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      if (isVideo) {
                        if (url.isNotEmpty) {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => VideoPlayerScreen(videoUrl: url, title: title)));
                        }
                      } else {
                        if (url.isNotEmpty) {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => FullScreenImage(url: url, title: title)));
                        }
                      }
                    },
                    icon: const Icon(Icons.fullscreen),
                    label: const Text('Открыть полноэкранно'),
                  ),

                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text('Закрыть'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
