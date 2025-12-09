//lib/core/route_observer.dart
import 'package:flutter/widgets.dart';
import 'scroll_registrar.dart';

class AppRouteObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    ScrollRegistrar.clearCurrentAndHide();
    super.didPush(route, previousRoute);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    ScrollRegistrar.clearCurrentAndHide();
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    ScrollRegistrar.recomputeVisibility();
    super.didPop(route, previousRoute);
  }
}
