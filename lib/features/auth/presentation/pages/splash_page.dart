
import 'dart:io';

import 'package:dart_vlc/dart_vlc.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';

import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/version/version.dart' show VersionProvider;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final VideoPlayerController _controller;
  late final Player player;
  final storage = const FlutterSecureStorage();
  static const exitApp =
      SingleActivator(LogicalKeyboardKey.escape, shift: true);

  @override
  void initState() {
    super.initState();

    if (Platform.isWindows) {
      player = Player(id: 00);
      player.open(Media.asset('assets/video/logo_intro.mp4'), autoStart: true);
      player.playbackStream.listen((PlaybackState state) {
        if (state.isCompleted) {
          if (mounted) {
            context
                .read<VersionProvider>()
                .checkAppVersionAndMonitorSession(context);
          }
        }
      });
    } else {
      _controller = VideoPlayerController.asset('assets/video/logo_intro.mp4')
        ..initialize().then((_) {
          _controller.play();
        });
      _controller.addListener(onComplete);
    }

  }

  void onComplete() {
    if (_controller.value.position == _controller.value.duration) {
      if (mounted) {
        context.read<VersionProvider>().moveToLogin(context);
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    if (Platform.isWindows) {
      player.dispose();
    } else {
      _controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    Scale.setup(context, const Size(1194, 834));
    return Scaffold(
        backgroundColor: themeProvider.colorScheme.secondary,
        body: Shortcuts(
          shortcuts: const {exitApp: ExitIntent()},

          child: Actions(
            actions: {
              ExitIntent: CallbackAction<ExitIntent>(
                onInvoke: (ExitIntent intent) => exit(0),
              ),
            },
            child: Focus(
              autofocus: true,
              child: Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                decoration: const BoxDecoration(),
                child: Platform.isWindows
                    ? Video(
                        player: player,
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height,
                        volumeThumbColor: const Color(0xffff3838),
                        volumeActiveColor: const Color(0xffff3838),
                        showControls: false,
                      )
                    : Row(
                        children: [
                          Container(
                            width: 130,
                          ),
                          AspectRatio(
                            aspectRatio: _controller.value.aspectRatio,
                            child: VideoPlayer(
                              _controller,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),);
  }
}

class ExitIntent extends Intent {
  const ExitIntent();
}
