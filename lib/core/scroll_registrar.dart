//lib/core/scroll_registrar.dart
import 'package:flutter/widgets.dart';

class ScrollRegistrar {
  static ScrollController? _current;
  static final ValueNotifier<bool> visibility = ValueNotifier<bool>(false);

  static const double _showThreshold = 200.0;

  static void register(ScrollController controller) {
    if (_current == controller) return;
    _detachCurrent();
    _current = controller;
    try {
      _current!.addListener(_onScroll);
    } catch (_) {}

    if (_current!.hasClients) {
      _updateVisibilityFromController();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _updateVisibilityFromController();
        } catch (_) {}
      });
    }
  }

  static void unregister(ScrollController controller) {
    if (_current == controller) {
      _detachCurrent();
      _current = null;
      visibility.value = false;
    }
  }
  static void _detachCurrent() {
    try {
      _current?.removeListener(_onScroll);
    } catch (_) {}
  }
  static void _onScroll() {
    if (_current == null) return;
    final show = _current!.hasClients && _current!.offset > _showThreshold;
    if (visibility.value != show) visibility.value = show;
  }

  static Future<void> scrollToTop() async {
    final c = _current;
    if (c == null) return;
    if (!c.hasClients) return;
    try {
      await c.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOut);
    } catch (_) {}
  }

  static void clearCurrentAndHide() {
    _detachCurrent();
    _current = null;
    visibility.value = false;
  }

  static void recomputeVisibility() {
    try {
      _updateVisibilityFromController();
    } catch (_) {}
  }

  static void _updateVisibilityFromController() {
    final show = (_current?.hasClients ?? false) && ((_current?.offset ?? 0) > _showThreshold);
    if (visibility.value != show) visibility.value = show;
  }
}
