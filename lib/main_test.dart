import 'dart:io';

import 'package:dart_vlc/dart_vlc.dart';
import 'package:desktop_window/desktop_window.dart';
import 'package:f2cflutter/app_config.dart';
import 'package:f2cflutter/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:window_manager/window_manager.dart';

//FOR TEST FLAVOR
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await DesktopWindow.setFullScreen(true);
    final Size size = await DesktopWindow.getWindowSize();
    await DesktopWindow.setMinWindowSize(size);
    await windowManager.ensureInitialized();
    final WindowOptions windowOptions = WindowOptions(
      fullScreen: true,
      skipTaskbar: true,
      center: true,
      size: size,
      // alwaysOnTop: true, // This hide the taskbar and appear the app on top
      titleBarStyle: TitleBarStyle.hidden,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
    DartVLC.initialize();
    // setWindowMinSize(const Size(1280, 720));
  }
  const configuredApp = AppConfig(
    appName: 'loopsPOSTest',
    flavorName: 'qa',
    apiBaseUrl: 'http://f2csoft-001-site9.dtempurl.com',
    child: MyApp(),
  );

  SystemChrome.setPreferredOrientations(
          [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],)
      .then((_) async {
    await SentryFlutter.init((options) {
      options.dsn =
          'https://bad24c6a02de49a8bd66956f93b4af9b@o4504773239635968.ingest.sentry.io/4504773243174912';
      options.tracesSampleRate = 1.0;
    }, appRunner: () => runApp(configuredApp),);
  });
}
