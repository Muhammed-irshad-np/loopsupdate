import 'package:flutter/material.dart';

/// Navigation service for centralized routing.
/// Provides methods for navigation without requiring BuildContext.
class NavigationService {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void pop() {
    return navigatorKey.currentState!.pop();
  }

  Future<dynamic> pushNamed(String? routeName, {dynamic arguments}) {
    return navigatorKey.currentState!
        .pushNamed(routeName!, arguments: arguments);
  }

  Future<dynamic> pushNamedAndRemoveUntil(
    String? routeName, {
    dynamic arguments,
  }) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName!,
      (route) => false,
      arguments: arguments,
    );
  }

  Future<dynamic> pushRemoveUntil(Widget child) {
    return navigatorKey.currentState!.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => child,
      ),
      (route) => false,
    );
  }

  void popUntil(String? routeName) {
    return navigatorKey.currentState!
        .popUntil((route) => route.settings.name == routeName);
  }

  Future<dynamic> popAndPushNamed(String routeName) {
    return navigatorKey.currentState!.popAndPushNamed(routeName);
  }

  Route<void> navigateAnimated(Widget child) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;
        final tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }
}

/// Backward compatibility alias - use NavigationService instead
@Deprecated('Use NavigationService instead')
typedef NavigationSerivce = NavigationService;
