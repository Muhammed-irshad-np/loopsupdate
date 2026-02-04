import 'dart:async';
import 'dart:io';

import 'package:dart_vlc/dart_vlc.dart';
import 'package:desktop_window/desktop_window.dart';
import 'package:f2cflutter/shared/widgets/misc/dismiss_keyboard.dart';
import 'package:f2cflutter/features/auth/data/datasources/avatar_datasource.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/features/auth/data/models/avatar_model.dart';
import 'package:f2cflutter/shared/providers/app_providers.dart';
import 'package:f2cflutter/features/auth/presentation/providers/avatar_provider.dart';
import 'package:f2cflutter/features/chef/presentation/providers/chef_provider.dart';
import 'package:f2cflutter/features/credit_note/presentation/providers/credit_note_provider.dart';
import 'package:f2cflutter/features/customers/presentation/providers/customer_provider.dart';
import 'package:f2cflutter/features/kot/presentation/providers/kot_provider.dart';
import 'package:f2cflutter/shared/providers/loader_provider.dart';
import 'package:f2cflutter/features/payments/presentation/providers/merge_bill_provider.dart';
import 'package:f2cflutter/shared/providers/network_provider.dart';
import 'package:f2cflutter/features/notifications/presentation/providers/notification_provider.dart';
import 'package:f2cflutter/features/orders/presentation/providers/orders_provider.dart';
import 'package:f2cflutter/features/payments/presentation/providers/payments_provider.dart';
import 'package:f2cflutter/features/products/presentation/providers/products_provider.dart';
import 'package:f2cflutter/shared/providers/scroll_provider.dart';
import 'package:f2cflutter/features/payments/presentation/providers/split_bill_provider.dart';
import 'package:f2cflutter/features/tables/presentation/providers/table_provider.dart';
import 'package:f2cflutter/shared/providers/theme_provider.dart';
import 'package:f2cflutter/features/auth/presentation/providers/user_provider.dart';
import 'package:f2cflutter/features/version/presentation/providers/version_provider.dart';
import 'package:f2cflutter/features/orders/presentation/providers/void_order_provider.dart';
import 'package:f2cflutter/shared/services/navigation_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/app/routes/router.dart' as route;
import 'package:f2cflutter/app/routes/route_names.dart';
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
      alwaysOnTop: true,
      titleBarStyle: TitleBarStyle.hidden,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
    DartVLC.initialize();
  }

  SystemChrome.setPreferredOrientations(
    [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight],
  ).then((_) async {
    HttpOverrides.global = AppHttpOverrides();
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

/// Secure HTTP overrides - only allow self-signed certs in debug mode
/// for specific development hosts
class AppHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) {
        // Only allow in debug mode for specific dev hosts
        if (kDebugMode) {
          return host == 'localhost' ||
              host == '192.168.1.43' ||
              host == 'www.expenseye.com';
        }
        return false; // Enforce SSL in production
      };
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

class _AppRootState extends State<AppRoot> {
  static const exitApp = SingleActivator(
    LogicalKeyboardKey.escape,
    shift: true,
  ); // shift+ESCAPE==>EXIT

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
    final currentContext = context;
    final themeProvider = currentContext.read<ThemeProvider>();
    AppProviders.disposeAllDisposableProviders(currentContext);
    await storage.deleteAll();
    await ProductsDao().deleteAllTables();
    themeProvider.changeStatus();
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

  void _handleUserInteraction({BuildContext? context}) {
    if (_rootTimer != null && !_rootTimer!.isActive) {
      _rootTimer?.cancel();
      _rootTimer = null;
      return;
    }
    _rootTimer?.cancel();
    initializeTimer(context: context);
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);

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
                      initialRoute: splashPage,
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

class ExitIntent extends Intent {
  const ExitIntent();
}
