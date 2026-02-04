import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:flutter/material.dart';

class ScrollListeningProvider extends DisposableProvider {
  final ScrollController controllerForScroll = ScrollController();

  ScrollPhysics physics = const ClampingScrollPhysics();

  void listenScroll() {
    controllerForScroll.addListener(() {
      if (controllerForScroll.position.pixels <= 56) {
        physics = const ClampingScrollPhysics();
      } else {
        physics = const BouncingScrollPhysics();
      }
    });
    notifyListeners();
  }

  @override
  void disposeValues() {}
}
