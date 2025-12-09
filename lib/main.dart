// lib/main.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'core/scroll_registrar.dart';
import 'core/route_observer.dart';
import 'screens/home_screen.dart';

void main() {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    runApp(const OrheiVitApp());
  }, (error, stack) {
    debugPrint('Uncaught zone error: $error\n$stack');
  });
}

class OrheiVitApp extends StatefulWidget {
  const OrheiVitApp({Key? key}) : super(key: key);

  @override
  State<OrheiVitApp> createState() => _OrheiVitAppState();
}

class _OrheiVitAppState extends State<OrheiVitApp> with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ErrorWidget.builder = (FlutterErrorDetails details) {
      return Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 56, color: Colors.red),
                const SizedBox(height: 12),
                const Text('Ошибка приложения', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(details.exceptionAsString()),
                const SizedBox(height: 12),
                SizedBox(height: 300, child: SingleChildScrollView(child: Text(details.stack?.toString() ?? ''))),
              ],
            ),
          ),
        ),
      );
    };

    return MaterialApp(
      title: 'Orhei-Vit',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.transparent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.black,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
      navigatorObservers: [AppRouteObserver()],
      builder: (context, child) {
        return Stack(
          children: [
            Positioned.fill(child: AnimatedGradientBackground(controller: _animController)),
            if (child != null) child,
            const GlobalScrollToTopButton(),
          ],
        );
      },
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AnimatedGradientBackground extends StatelessWidget {
  final AnimationController controller;
  const AnimatedGradientBackground({required this.controller, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final startColors = [Colors.white, const Color(0xFFe6f2e6), const Color(0xFFdff0df)];
    final endColors = [const Color(0xFFe9f6ea), const Color(0xFFc8e6c6), const Color(0xFF9fd08f)];

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        final colors = List<Color>.generate(startColors.length, (i) => Color.lerp(startColors[i], endColors[i], t)!);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

class GlobalScrollToTopButton extends StatelessWidget {
  const GlobalScrollToTopButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ScrollRegistrar.visibility,
      builder: (context, visible, _) {
        return IgnorePointer(
          ignoring: !visible,
          child: AnimatedOpacity(
            opacity: visible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 220),
            child: SafeArea(
              child: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 18.0, bottom: 18.0),
                  child: FloatingActionButton(
                    backgroundColor: const Color(0xFF4F6B1D),
                    onPressed: () async {
                      await ScrollRegistrar.scrollToTop();
                    },
                    child: const Icon(Icons.arrow_upward, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
