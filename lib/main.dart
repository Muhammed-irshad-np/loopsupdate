import 'dart:async';
import 'dart:io';
import 'package:dart_vlc/dart_vlc.dart';
import 'package:desktop_window/desktop_window.dart';
import 'package:f2cflutter/shared/widgets/misc/dismiss_keyboard.dart';
import 'package:f2cflutter/features/auth/auth.dart'
    show AvatarProvider, UserProvider, Avatars, AvatarDao;
import 'package:f2cflutter/shared/providers/app_providers.dart';
import 'package:f2cflutter/features/chef/chef.dart' show ChefProvider;
import 'package:f2cflutter/features/credit_note/credit_note.dart'
    show CreditNoteProvider;
import 'package:f2cflutter/features/customers/customers.dart'
    show CustomerProvider;
import 'package:f2cflutter/features/kot/kot.dart' show KotProvider;
import 'package:f2cflutter/shared/providers/providers.dart'
    show LoadingProvider;
import 'package:f2cflutter/features/payments/payments.dart'
    show MergeBillProvider;
import 'package:f2cflutter/shared/providers/providers.dart'
    show NetworkProvider;
import 'package:f2cflutter/features/notifications/notifications.dart'
    show NotificationProvider;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/payments/payments.dart'
    show PaymentProvider;
import 'package:f2cflutter/features/products/products.dart'
    show ProductsProvider, ProductsDao;
import 'package:f2cflutter/shared/providers/providers.dart'
    show ScrollListeningProvider;
import 'package:f2cflutter/features/payments/payments.dart'
    show SplitBillProvider;
import 'package:f2cflutter/features/tables/tables.dart' show TableProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/version/version.dart' show VersionProvider;
import 'package:f2cflutter/features/orders/orders.dart' show VoidOrderProvider;
import 'package:f2cflutter/shared/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/app/routes/router.dart' as route;
import 'package:f2cflutter/app/routes/route_names.dart' as route_names;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:window_manager/window_manager.dart';

//* INITIALIZERS
const storage = FlutterSecureStorage();
Timer? _rootTimer;
Timer? _lockTimer;
final NavigationService _navigation = NavigationService();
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
      alwaysOnTop: true, // This hide the taskbar and appear the app on top
      titleBarStyle: TitleBarStyle.hidden,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
    DartVLC.initialize();

    // setWindowMaxSize(const Size(1280, 720));
    // setWindowMinSize(const Size(1280, 720));
  }

  SystemChrome.setPreferredOrientations(
    [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
  ).then((_) async {
    HttpOverrides.global = MyHttpOverrides();
    await SentryFlutter.init(
      (options) {
        options.dsn =
            'https://bad24c6a02de49a8bd66956f93b4af9b@o4504773239635968.ingest.sentry.io/4504773243174912';
        options.tracesSampleRate = 1.0;
      },
      appRunner: () => runApp(const MyApp()),
    );
  });
}

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => const AppRoot();
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class ExitIntent extends Intent {
  const ExitIntent();
}

class _AppRootState extends State<AppRoot> {
  static const exitApp = SingleActivator(
    LogicalKeyboardKey.escape,
    shift: true,
  ); // shift+ENTER==>EXIT
  @override
  void initState() {
    super.initState();
    initializeTimer();
  }

  void initializeTimer({BuildContext? context}) {
    if (_rootTimer != null) _rootTimer!.cancel();
    if (_lockTimer != null) _lockTimer!.cancel();
    const time = Duration(minutes: 120);

    if (context != null) {
      _rootTimer = Timer(time, () {
        logOutUser(context: context);
      });
    }
  }

  void logOutUser({required BuildContext context}) async {
    // Log out the user if they're logged in, then cancel the timer.
    final themeProvider = context.read<ThemeProvider>();
    await storage.deleteAll();
    await ProductsDao().deleteAllTables();
    themeProvider.changeStatus();
    if (!context.mounted) return;
    // Capture context right before use after async gap
    final contextForDispose = context;
    AppProviders.disposeAllDisposableProviders(contextForDispose);
    final List<Avatars> avatarList = await AvatarDao().queryAllRows();

    if (avatarList.isNotEmpty) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _navigation.pushNamedAndRemoveUntil('AvatarScreen');
      });
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _navigation.pushNamedAndRemoveUntil('Login');
      });
    }
    _rootTimer?.cancel();
    _lockTimer?.cancel();
  }

// You'll probably want to wrap this function in a debounce
  void _handleUserInteraction({BuildContext? context}) {
    if (_rootTimer != null && !_rootTimer!.isActive) {
      _rootTimer?.cancel();
      _rootTimer = null;
      // This means the user has been logged out
      return;
    }

    _rootTimer?.cancel();

    initializeTimer(context: context);
  }

  @override
  Widget build(BuildContext context) {
    // Hide the notification bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

    // var config = AppConfig.of(context)!;
    // baseFullUrl = config.apiBaseUrl;
    //  print(baseFullUrl);
    return DismissKeyboard(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<NetworkProvider>(
            create: (context) => NetworkProvider(),
          ),
          ChangeNotifierProvider<ThemeProvider>(
            create: (context) => ThemeProvider(),
          ),
          ChangeNotifierProvider<UserProvider>(
            create: (context) => UserProvider(),
          ),
          ChangeNotifierProvider<ProductsProvider>(
            create: (context) => ProductsProvider(),
          ),
          ChangeNotifierProvider<TableProvider>(
            create: (context) => TableProvider(),
          ),
          ChangeNotifierProvider<OrdersProvider>(
            create: (context) => OrdersProvider(),
          ),
          ChangeNotifierProvider<KotProvider>(
            create: (context) => KotProvider(),
          ),
          ChangeNotifierProvider<PaymentProvider>(
            create: (context) => PaymentProvider(),
          ),
          ChangeNotifierProvider<LoadingProvider>(
            create: (context) => LoadingProvider(),
          ),
          ChangeNotifierProvider<NotificationProvider>(
            create: (context) => NotificationProvider(),
          ),
          ChangeNotifierProvider<ScrollListeningProvider>(
            create: (context) => ScrollListeningProvider(),
          ),
          ChangeNotifierProvider<VoidOrderProvider>(
            create: (context) => VoidOrderProvider(),
          ),
          ChangeNotifierProvider<ChefProvider>(
            create: (context) => ChefProvider(),
          ),
          ChangeNotifierProvider<AvatarProvider>(
            create: (context) => AvatarProvider(),
          ),
          ChangeNotifierProvider<SplitBillProvider>(
            create: (context) => SplitBillProvider(),
          ),
          ChangeNotifierProvider<MergeBillProvider>(
            create: (context) => MergeBillProvider(),
          ),
          ChangeNotifierProvider<CreditNoteProvider>(
            create: (context) => CreditNoteProvider(),
          ),
          ChangeNotifierProvider<VersionProvider>(
            create: (context) => VersionProvider(),
          ),
          ChangeNotifierProvider<CustomerProvider>(
            create: (context) => CustomerProvider(),
          ),
        ],
        child: Builder(
          builder: (BuildContext context) {
            final BuildContext rootContext = context;
            return Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) {
                _handleUserInteraction(context: rootContext);
              },
              onPointerMove: (_) {
                _handleUserInteraction(context: rootContext);
              },
              onPointerUp: (_) {
                _handleUserInteraction(context: rootContext);
              },
              child: Shortcuts(
                shortcuts: const {exitApp: ExitIntent()},
                child: Actions(
                  actions: {
                    ExitIntent: CallbackAction<ExitIntent>(
                      onInvoke: (ExitIntent intent) => exit(0),
                    ),
                  },
                  child: Focus(
                    autofocus: true,
                    child: MaterialApp(
                      debugShowCheckedModeBanner: false,
                      theme: Provider.of<ThemeProvider>(context, listen: true)
                          .currentTheme,

                      navigatorKey: NavigationService.navigatorKey,
                      onGenerateRoute: route.generateRoute,
                      // home: const SplashPage(),
                      initialRoute: route_names.splashPage,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
