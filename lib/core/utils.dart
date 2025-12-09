// lib/core/utils.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

Future<List<Map<String, dynamic>>> loadJsonAsset(String assetPath) async {
  try {
    final s = await rootBundle.loadString(assetPath);
    final decoded = json.decode(s);
    if (decoded is List) {
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      return [];
    }
  } catch (e) {
    debugPrint('loadJsonAsset error for $assetPath: $e');
    return [];
  }
}

Future<void> launchPhone(BuildContext context, String phone) async {
  try {
    final normalized = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri(scheme: 'tel', path: normalized);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Невозможно позвонить: $phone')));
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка при попытке позвонить: $e')));
  }
}

Future<void> launchEmail(BuildContext context, String toEmail, {String? subject, String? body}) async {
  try {
    final params = <String, String>{};
    if (subject != null) params['subject'] = subject;
    if (body != null) params['body'] = body;
    final query = params.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');

    final uri = Uri(
      scheme: 'mailto',
      path: toEmail,
      query: query.isEmpty ? null : query,
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Невозможно открыть почту')));
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ошибка при попытке открыть почту: $e')));
  }
}

Future<void> openMaps(BuildContext context, String address) async {
  try {
    final encoded = Uri.encodeComponent(address);
    final geoUri = Uri.parse('geo:0,0?q=$encoded');
    final webUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');

    if (await canLaunchUrl(geoUri)) {
      await launchUrl(geoUri);
      return;
    }

    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
      return;
    }

    await launchUrl(webUri, mode: LaunchMode.externalApplication);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Не удалось открыть карту: $e')));
  }
}

class AdaptiveImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxFit? fitOverride;
  final Widget? placeholder;

  const AdaptiveImage(
      this.url, {
        Key? key,
        this.width,
        this.height,
        this.borderRadius,
        this.fitOverride,
        this.placeholder,
      }) : super(key: key);

  bool get _isAsset => url.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final fit = fitOverride ?? BoxFit.scaleDown;

    Widget img;
    if (_isAsset) {
      img = Image.asset(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (c, e, s) => _fallbackPlaceholder(),
      );
    } else {
      img = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (c, u) => placeholder ?? _fallbackPlaceholder(),
        errorWidget: (c, u, e) => _fallbackPlaceholder(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }

  Widget _fallbackPlaceholder() => Container(
    color: Colors.grey[200],
    child: const Center(child: Icon(Icons.image, color: Colors.grey)),
  );
}

String safeHeroTag(Map<String, dynamic> media) {
  final url = (media['url'] ?? '').toString();
  if (url.isNotEmpty) return url;
  final id = (media['id'] ?? '').toString();
  if (id.isNotEmpty) return id;
  return media.hashCode.toString();
}
