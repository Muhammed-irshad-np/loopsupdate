
import 'dart:developer';
import 'dart:io';
import 'dart:ui';
import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/auth/data/models/devices_model.dart';
import 'package:f2cflutter/features/notifications/notifications.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/tables/tables.dart' show TableProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/version/version.dart' show VersionProvider;
import 'package:f2cflutter/features/credit_note/credit_note.dart';
import 'package:f2cflutter/features/home/home.dart' show LockScreen;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/payments/presentation/pages/payment_tab.dart' show PaymentScreen;
import 'package:f2cflutter/features/products/presentation/pages/products_scale_design.dart' show ProductsScaleDesign;
import 'package:f2cflutter/features/kot/presentation/pages/kot_screen.dart' show KotScreen;
import 'package:f2cflutter/features/runner/runner.dart' show RunnerScreen;
import 'package:f2cflutter/features/reports/reports.dart' show DailyReportScreen;
import 'package:f2cflutter/features/chef/chef.dart' show ChefScreen;
import 'package:f2cflutter/features/credit_note/credit_note.dart' show CreditNoteScreen;
import 'package:f2cflutter/features/reports/reports.dart';
import 'package:f2cflutter/features/runner/runner.dart';
import 'package:f2cflutter/features/chef/chef.dart';
import 'package:f2cflutter/features/kot/kot.dart';
import 'package:f2cflutter/features/auth/auth.dart' show AvatarProvider, Avatars;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/features/products/products.dart' hide ProductsScaleDesign;
import 'home_tab.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:f2cflutter/features/kot/kot.dart' show KotProvider;
import 'package:f2cflutter/app/app.dart' show ExitIntent;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const exitApp = SingleActivator(LogicalKeyboardKey.escape, shift: true);
  final storage = const FlutterSecureStorage();
  NavigationRailLabelType labelType = NavigationRailLabelType.all;
  String? version;
  double? realHeight;
  double? realWidth;
  bool isConnecting = false;
  Timer? _lockTimer;

  void getScreenSize(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    realHeight = height;
    realWidth = width;
  }

  var isFirstLoad = true;
  var isFirstLoad1 = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      refreshDataOnReturn();
    });
  }

  Future<void> fetchCompleteDataForAllDao(BuildContext context) async {
    final contextForUse = context;
    final contextForTables = context;
    final contextForProducts = context;
    final contextForOrder = context;
    final productProvider = Provider.of<ProductsProvider>(contextForUse, listen: false);
    final orderProvider = Provider.of<OrdersProvider>(contextForUse, listen: false);
    final userProvider = Provider.of<UserProvider>(contextForUse, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      productProvider.changeMessage(Strings.connectDB);
      productProvider.changeMessage(Strings.setUpDevice);
      productProvider.changeMessage(Strings.fetchingProducts);
      productProvider.changeMessage(Strings.syncingOrders);
    });
    
    await orderProvider.deleteAllOrders();

    if (!context.mounted) return;
    final tableProvider = Provider.of<TableProvider>(contextForTables, listen: false);
    if (!context.mounted) return;
    await tableProvider.fetchTablesFromServer(contextForTables);
    if (!context.mounted) return;

    final List<Products> productsList = await productProvider.getAllProducts();
    if (productsList.isEmpty) {
      if (!context.mounted) return;
      await productProvider.fetchProductsFromServer(contextForProducts);
      if (!context.mounted) return;
      await productProvider.fetchAndStoreProductsToDao();
    } else {
      if (productsList[0].companyId.toString() !=
          userProvider.userData.companyid.toString()) {
        await productProvider.deleteAllProductTables();
        if (!context.mounted) return;
        await productProvider.fetchProductsFromServer(contextForProducts);
        if (!context.mounted) return;
        await productProvider.fetchAndStoreProductsToDao();
      }
    }
    if (!context.mounted) return;
    await orderProvider.fetchAndStoreCompleteData(contextForOrder);
  }

  Future<void> refreshData() async {
    final orderProvider = Provider.of<OrdersProvider>(context, listen: false);
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final kotProvider = Provider.of<KotProvider>(context, listen: false);
    final productProvider = Provider.of<ProductsProvider>(context, listen: false);

    await orderProvider.fetchUpdatedOrders();
    await paymentProvider.refreshOrders();
    if (!mounted) return;
    await kotProvider.fetchKOTFromDB(context, 4);
    await productProvider.refreshProductsAndCategories();
    if (!mounted) return;

    setState(() {

    });
  }

  Future<void> refreshDataOnReturn() async {
    await refreshData();
  }

  Future<void> fetchNotifications(BuildContext context) async {
    if (!context.mounted) return;
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    final List<Notifications> notifications =
        await notificationProvider
            .fetchNotificationsFromServer(context);
    if (!context.mounted) return;

    if (notifications.isNotEmpty) {
      debugPrint(
          "HOME: Received ${notifications.length} new notifications. Triggering refreshData.",);
      await refreshData();
    } else {

    }
  }

  Timer? mytimer;
  Timer? currentTime;
  @override
  void initState() {
    super.initState();
    initializeTimer();

    currentTime = Timer.periodic(const Duration(seconds: 1),
        (Timer t) => context.read<UserProvider>().getTime(),);

    if (isFirstLoad1) {
      fetchCompleteDataForAllDao(context).then((value) {
        connectDevices().then((value) => isFirstLoad1 = false);
      });

    }
    mytimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      await fetchNotifications(context);
    });

    _getVersion();
  }

  @override
  void dispose() {
    mytimer?.cancel();
    currentTime?.cancel();
    super.dispose();
  }

  void initializeTimer({BuildContext? context}) {
    if (_lockTimer != null) _lockTimer!.cancel();

    const time1 = Duration(minutes: 20);
    if (context != null) {
      _lockTimer = Timer(time1, () {
        showDialog<void>(
          barrierDismissible: false,
          context: context,
          builder: (BuildContext cxt) {
            return const PopScope(
              canPop: false,
              child: LockScreen(),
            );
          },
        );
        _lockTimer?.cancel();
      });
    }
  }

  void _handleUserInteraction({BuildContext? context}) {
    if (_lockTimer != null && !_lockTimer!.isActive) {
      _lockTimer?.cancel();
      _lockTimer = null;

      return;
    }

    _lockTimer?.cancel();

    initializeTimer(context: context);
  }

  Future<void> connectDevices() async {
    if (!context.mounted) return;
    final userProvider = context.read<UserProvider>();
    final List<Devices> devices = userProvider.devices;
    final productProvider = context.read<ProductsProvider>();
    const PaperSize paper = PaperSize.mm80;
    final profile = await CapabilityProfile.load();
    final printer = NetworkPrinter(paper, profile);
    productProvider.changeMessage("Connecting printers...");
    if (devices.isNotEmpty) {
      for (Devices device in devices) {
        final PosPrintResult res = await printer.connect(device.deviceIp!,
            port: int.parse(device.devicePort!),);
        if (!context.mounted) return;
        if (res == PosPrintResult.success) {
          productProvider.changeMessage(
              " Device:${device.deviceName} IP: ${device.deviceIp} Status: Connection Success",);

          productProvider.deviceList.insert(
            0,
            DeviceStatus(
                id: device.devicesId.toString(),
                ip: device.deviceIp,
                port: device.devicePort,
                deviceNameAndNumber: device.deviceName,
                time: userProvider.timeString,
                kot: device.isKot,
                bill: device.isBill,
                status: true,),
          );
          productProvider.deviceIds.insert(0, device.devicesId.toString());

          if (device.isKot == true) {
            productProvider.deviceKotIds.insert(0, device.devicesId.toString());
          }
          if (device.isBill == true) {
            productProvider.deviceBillIds
                .insert(0, device.devicesId.toString());
          }

          printer.disconnect();
        } else {
          productProvider.changeMessage(
              " Device: ${device.deviceName} IP: ${device.deviceIp} Status: Connection Failed",);
          productProvider.deviceList.insert(
            0,
            DeviceStatus(
              id: device.devicesId.toString(),
              ip: device.deviceIp,
              port: device.devicePort,
              deviceNameAndNumber: device.deviceName,
              time: userProvider.timeString,
              kot: device.isKot,
              bill: device.isBill,
              status: false,
            ),
          );

        }

      }
    } else {
      productProvider.changeMessage("No Printers found!!");
    }
  }

  void _getVersion() async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      version = packageInfo.version;
    });
  }

  Future<void> navigateToScreens() async {
    final currentContext = context;
    final navigatorContext = context;
    if (!context.mounted) return;
    final versionProvider = currentContext.read<VersionProvider>();
    await versionProvider.checkAppVersionAndMonitorSession(currentContext);
    if (!context.mounted) return;
    final avatarProvider = currentContext.read<AvatarProvider>();
    final List<Avatars> avatarList = await avatarProvider.fetchAvatarFromDb();
    if (!context.mounted) return;

    if (!context.mounted) return;
    if (!context.mounted) return;
    if (!context.mounted) return;
    if (avatarList.isNotEmpty) {
      Navigator.pushNamedAndRemoveUntil(navigatorContext, 'AvatarScreen', (_) => false);
    } else {
      Navigator.pushNamedAndRemoveUntil(navigatorContext, 'Login', (_) => false);
    }
  }

  void hideStatusBar(PointerEvent details) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: [SystemUiOverlay.bottom],);
  }

  NavigationRailDestination _navigationTabWidget(String image,
      BuildContext context, double toppadding, double bottompadding,
      {bool? isVisible, String? label,}) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    if (isVisible == true) {
      return NavigationRailDestination(
        icon: Image(
          image: AssetImage('assets/images/$image.png'),
          width: realWidth! * 0.027,
          color: themeProvider.secondaryHeaderColor,
        ),
        selectedIcon: Container(
            decoration: BoxDecoration(
                color: themeProvider.secondaryHeaderColor.withValues(alpha: .5),
                borderRadius: const BorderRadius.all(Radius.circular(7)),),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Image(
                image: AssetImage('assets/images/$image.png'),
                width: realWidth! * 0.027,
                color: themeProvider.secondaryHeaderColor,
              ),
            ),),
        label: Text(
          label ?? "",
        ),
      );
    } else {
      return NavigationRailDestination(
        icon: Container(),
        label: const Text(''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    log("home screen building .........................");
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    final tProvider = Provider.of<ThemeProvider>(context, listen: false);
    final pProvider = Provider.of<ProductsProvider>(context, listen: false);

    getScreenSize(context);

    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, dynamic result) async {
          if (didPop) return;
          final result = await showCupertinoDialog<bool>(
                context: context,
                builder: (BuildContext context) => CupertinoAlertDialog(
                  title: const Text('Exit App'),
                  content: const Text('Are you sure you want to exit the app?'),
                  actions: [
                    CupertinoDialogAction(
                      child: const Text('No'),
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    CupertinoDialogAction(
                      child: const Text('Yes'),
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              );
          if (result == true && context.mounted) {
            SystemNavigator.pop();
          }
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerUp: (_) {
            hideStatusBar;
            _handleUserInteraction(context: context);
          },
          onPointerMove: (_) {
            hideStatusBar;
            _handleUserInteraction(context: context);
          },
          onPointerDown: (_) {
            hideStatusBar;
            _handleUserInteraction(context: context);
          },
          child: Scaffold(
            backgroundColor: themeProvider.primaryColorDark,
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
                  child:
                      Consumer<UserProvider>(builder: (context, data, child) {
                    return SizedBox(
                      height: realHeight,
                      width: realWidth,
                      child: Row(
                        children: <Widget>[
                          Stack(
                            children: [
                              SingleChildScrollView(
                                physics: const ClampingScrollPhysics(),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                      minHeight:
                                          MediaQuery.of(context).size.height,),
                                  child: isFirstLoad1
                                      ? const SizedBox()
                                      : pProvider.completeAndUpdateLoader
                                          ? const SizedBox()
                                          : IntrinsicHeight(
                                              child: NavigationRail(

                                                backgroundColor: themeProvider
                                                    .primaryColorLight,
                                                minWidth: 72.sw,

                                                selectedIndex: data.selectedTab,
                                                groupAlignment: -1,
                                                onDestinationSelected:
                                                    (int index) {
                                                  data.changeIndex(index);
                                                },
                                                selectedLabelTextStyle:
                                                    kfSmallerTitleR.copyWith(
                                                        color: themeProvider
                                                            .secondaryHeaderColor,),
                                                unselectedLabelTextStyle:
                                                    kfSmallerTitleR.copyWith(
                                                        color: themeProvider
                                                            .secondaryHeaderColor,),
                                                labelType: labelType,
                                                destinations: _navTabs(),
                                              ),
                                            ),
                                ),
                              ),
                              Positioned(
                                  top: realHeight! * .97,
                                  left: realWidth! * .02,

                                  child: Text(

                                    Platform.isWindows
                                        ? 'v1.6.11'
                                        : 'v${version.toString()}',
                                    style: TextStyle(
                                        fontSize: 14.sf,
                                        fontWeight: FontWeight.w100,
                                        color:
                                            themeProvider.secondaryHeaderColor,),
                                  ),),
                            ],
                          ),
                          Expanded(
                            child: Scaffold(
                                appBar: PreferredSize(
                                  preferredSize: const Size.fromHeight(100),
                                  child: isFirstLoad1
                                      ? const SizedBox()
                                      : Container(
                                          width: double.infinity,
                                          height: 72.sh,
                                          decoration: BoxDecoration(
                                            color: themeProvider.shadowColor,
                                            border: Border(
                                                bottom: BorderSide(
                                                    color: themeProvider
                                                        .secondaryHeaderColor,
                                                    width: .5,),),
                                          ),
                                          child: Row(

                                            children: [
                                              Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 10,
                                                          top: 10,
                                                          bottom: 10,),
                                                  child: CachedNetworkImage(
                                                    imageUrl: isProduction
                                                        ? "https://loops.ae/images/${uProvider.selectedCompany.logo}"
                                                        : isTest
                                                            ? "http://loopsapi-001-site1.atempurl.com/images/${uProvider.selectedCompany.logo}"
                                                            : "https://loops.ae/images/${uProvider.selectedCompany.logo}",
                                                    placeholder: (context,
                                                            url,) =>
                                                        const CircularProgressIndicator(),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            const Icon(Icons.error),
                                                  ),),

                                              const Spacer(),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                    left: 150.sw,),
                                                child: Image.asset(
                                                  'assets/logo/transparentLogo.png',

                                                  width: 50.sw,
                                                  height: 50.sh,

                                                ),
                                              ),
                                              const Spacer(),

                                              Row(
                                                children: [
                                                  Transform.scale(
                                                    scale: 0.8,
                                                    child: Switch(
                                                      onChanged:
                                                          tProvider.toggleTheme,
                                                      value:
                                                          tProvider.isSwitched,
                                                      activeThumbColor: Colors.blue,
                                                      activeTrackColor:
                                                          const Color(
                                                              0xFFA0A0A0,),
                                                      inactiveThumbColor:
                                                          const Color(
                                                              0xFFA79F88,),
                                                      inactiveTrackColor:
                                                          const Color(
                                                              0xFF474137,),
                                                    ),
                                                  ),

                                                  InkWell(
                                                      onTap: () {
                                                        showDialog<void>(
                                                            barrierDismissible:
                                                                false,
                                                            context: context,
                                                            builder:
                                                                (BuildContext
                                                                    cxt,) {
                                                              return const PopScope(
                                                                  canPop: false,
                                                                  child:
                                                                      LockScreen(),);
                                                            },);
                                                      },
                                                      child: SizedBox(

                                                        child: Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  left: 15.sw,
                                                                  right: 15.sw,),
                                                          child:
                                                              SvgPicture.asset(
                                                            'assets/svg/lockIcon.svg',
                                                            colorFilter: ColorFilter.mode(themeProvider
                                                                .secondaryHeaderColor, BlendMode.srcIn,),

                                                            allowDrawingOutsideViewBox:
                                                                true,
                                                          ),
                                                        ),
                                                      ),),

                                                  InkWell(
                                                    onTap: context
                                                            .read<
                                                                ProductsProvider>()
                                                            .deviceList
                                                            .isNotEmpty
                                                        ? () {
                                                            showDialog<void>(
                                                              barrierDismissible:
                                                                  false,
                                                              context: context,
                                                              builder:
                                                                  (BuildContext
                                                                      cxt,) {
                                                                return StatefulBuilder(
                                                                  builder: (context,
                                                                      setState,) {
                                                                    context
                                                                        .read<
                                                                            ProductsProvider>()
                                                                        .deviceList
                                                                        .every(
                                                                            (device) {
                                                                      return true;
                                                                    });
                                                                    return Stack(
                                                                      children: [
                                                                        Center(
                                                                          child:
                                                                              Padding(
                                                                            padding:
                                                                                EdgeInsets.only(top: 50.sh),
                                                                            child:
                                                                                Container(
                                                                              color: themeProvider.colorScheme.surface,
                                                                              width: MediaQuery.of(context).size.width * 0.8,
                                                                              child: ListView(
                                                                                children: [
                                                                                  Theme(
                                                                                    data: Theme.of(context).copyWith(dividerColor: Colors.grey),
                                                                                    child: SingleChildScrollView(
                                                                                      scrollDirection: Axis.horizontal,
                                                                                      child: _createDataTable(
                                                                                        context.read<ProductsProvider>().deviceList,
                                                                                        context,
                                                                                        setState,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Positioned(
                                                                          top: 50
                                                                              .sh,
                                                                          right:
                                                                              125.sw,
                                                                          child:
                                                                              GestureDetector(
                                                                            onTap:
                                                                                (() {
                                                                              Navigator.of(context).pop();
                                                                            }),
                                                                            child:
                                                                                Padding(
                                                                              padding: const EdgeInsets.only(top: 5.0),
                                                                              child: SvgPicture.asset(
                                                                                'assets/svg/close-square.svg',
                                                                                colorFilter: ColorFilter.mode(themeProvider.secondaryHeaderColor, BlendMode.srcIn),
                                                                                height: 30,
                                                                                width: 30,
                                                                                allowDrawingOutsideViewBox: true,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    );
                                                                  },
                                                                );
                                                              },
                                                            );
                                                          }
                                                        : null,
                                                    child: SizedBox(

                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                left: 15.sw,
                                                                right: 15.sw,),
                                                        child: SvgPicture.asset(
                                                          'assets/svg/devices.svg',
                                                          colorFilter: ColorFilter.mode(themeProvider
                                                              .secondaryHeaderColor, BlendMode.srcIn,),
                                                          allowDrawingOutsideViewBox:
                                                              true,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  InkWell(
                                                    onTap: (() {
                                                      showDialog<void>(
                                                          barrierDismissible:
                                                              false,
                                                          context: context,
                                                          builder: (BuildContext
                                                              cxt,) {
                                                            return DropDownMenu(
                                                              isNotification: Provider.of<
                                                                              NotificationProvider>(
                                                                          context,
                                                                          listen:
                                                                              false,)
                                                                      .notificationMessages
                                                                      .isEmpty
                                                                  ? false
                                                                  : true,
                                                              children: Provider.of<
                                                                              NotificationProvider>(
                                                                          context,
                                                                          listen:
                                                                              false,)
                                                                      .notificationMessages
                                                                      .isEmpty
                                                                  ? Padding(
                                                                      padding: const EdgeInsets
                                                                          .all(
                                                                          10.0,),
                                                                      child:
                                                                          Text(
                                                                        "No notifications yet!!",
                                                                        style: kfDisplayTitleSB.copyWith(
                                                                            color:
                                                                                themeProvider.secondaryHeaderColor,),
                                                                      ),
                                                                    )
                                                                  : ListView.builder(
                                                                      padding: const EdgeInsets.all(0),

                                                                      itemCount: Provider.of<NotificationProvider>(context, listen: false).notificationMessages.length,
                                                                      itemBuilder: (context, index) {
                                                                        return ListTile(
                                                                          tileColor:
                                                                              themeProvider.primaryColorLight,
                                                                          title:
                                                                              Text(
                                                                            Provider.of<NotificationProvider>(context, listen: false).notificationMessages[index],
                                                                            style:
                                                                                kfBodyTitleM.copyWith(color: themeProvider.secondaryHeaderColor),
                                                                          ),
                                                                        );
                                                                      },),
                                                            );
                                                          },);
                                                    }),
                                                    child: SizedBox(

                                                      child: Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                left: 15.sw,
                                                                right: 15.sw,),
                                                        child: SvgPicture.asset(
                                                          'assets/svg/notification.svg',
                                                          colorFilter: ColorFilter.mode(themeProvider
                                                              .secondaryHeaderColor, BlendMode.srcIn,),

                                                          allowDrawingOutsideViewBox:
                                                              true,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  InkWell(
                                                    onTap: (() {
                                                      showCupertinoDialog<void>(
                                                          context: context,
                                                          barrierDismissible:
                                                              false,
                                                          builder: (BuildContext
                                                              cxt,) {
                                                            return CupertinoAlertDialog(
                                                                title:
                                                                    const Text(
                                                                        "Note!",),
                                                                content: const Text(
                                                                    "Are you sure you want to Logout?",),
                                                                actions: [
                                                                  CupertinoDialogAction(
                                                                      child: const Text(
                                                                          "YES",),
                                                                      onPressed:
                                                                          () async {
                                                                        try {

                                                                          Navigator.of(context)
                                                                              .pop();
                                                                          navigateToScreens();

                                                                          storage
                                                                              .deleteAll();
                                                                          final productProvider = Provider.of<ProductsProvider>(context, listen: false);
                                                                          await productProvider.deleteAllProductTables();

                                                                        } catch (e) {
                                                                          log(
                                                                              'Logout error: $e',);

                                                                          if (context.mounted) {
                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                              SnackBar(content: Text('Error during logout: $e')),
                                                                            );
                                                                          }
                                                                        }
                                                                      },),
                                                                  CupertinoDialogAction(
                                                                      child: const Text(
                                                                          "NO",),
                                                                      onPressed:
                                                                          () {
                                                                        Navigator.of(context)
                                                                            .pop();
                                                                      },),
                                                                ],);
                                                          },);
                                                    }),
                                                    child: SizedBox(

                                                      child: Padding(
                                                          padding:
                                                              EdgeInsets.only(
                                                                  left: 15.sw,
                                                                  right: 15.sw,),
                                                          child:
                                                              SvgPicture.asset(
                                                            'assets/svg/logout.svg',
                                                            colorFilter: ColorFilter.mode(themeProvider
                                                                .secondaryHeaderColor, BlendMode.srcIn,),
                                                            allowDrawingOutsideViewBox:
                                                                true,
                                                          ),),
                                                    ),
                                                  ),

                                                  Container(
                                                    width: isFirstLoad1
                                                        ? realWidth! * .125.sw
                                                        : realWidth! * .136.sw,
                                                    height: realHeight! * .1.sh,
                                                    decoration: BoxDecoration(
                                                        color: themeProvider
                                                            .secondaryHeaderColor,
                                                        border: Border(
                                                            bottom: BorderSide(
                                                                color: themeProvider
                                                                    .secondaryHeaderColor,
                                                                width: .5,),),),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                          context
                                                                  .read<
                                                                      UserProvider>()
                                                                  .timeString ??
                                                              DateFormat.jm()
                                                                  .format(DateTime
                                                                      .now(),),
                                                          style: TextStyle(
                                                            fontSize: 14.sf,
                                                            fontWeight:
                                                                FontWeight.w600,

                                                          ),
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  left: 7,),
                                                          child:
                                                              SvgPicture.asset(
                                                            'assets/svg/clock.svg',
                                                            colorFilter: ColorFilter.mode(themeProvider
                                                                .shadowColor, BlendMode.srcIn,),
                                                            height: realWidth! *
                                                                .023,
                                                            width: realWidth! *
                                                                .023,
                                                            allowDrawingOutsideViewBox:
                                                                true,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                ),
                                body: isFirstLoad1
                                    ? Container(
                                        color: themeProvider.shadowColor,
                                        child: Center(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [

                                              SpinKitThreeBounce(
                                                color: themeProvider
                                                    .secondaryHeaderColor,
                                              ),
                                              SizedBox(
                                                height: 50.sh,
                                              ),
                                              Text(
                                                  context
                                                      .read<ProductsProvider>()
                                                      .message,
                                                  style: TextStyle(
                                                      color: context
                                                              .read<
                                                                  ProductsProvider>()
                                                              .message
                                                              .contains(
                                                                  "Success",)
                                                          ? Colors.green
                                                          : themeProvider
                                                              .secondaryHeaderColor,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,),),
                                            ],
                                          ),
                                        ),
                                      )
                                    : Consumer<UserProvider>(
                                        builder: (context, data, child) {
                                        return isFirstLoad1
                                            ? const SizedBox()
                                            : uProvider.tablist[data.selectedTab] ==
                                                        Rights.homescreen &&
                                                    uProvider.homeVisible
                                                ? const HomeTab()
                                                : uProvider.tablist[data.selectedTab] ==
                                                            Rights.order &&
                                                        uProvider.orderVisible ==
                                                            true
                                                    ? const ProductsScaleDesign()
                                                    : uProvider.tablist[data.selectedTab] ==
                                                                Rights.kot &&
                                                            uProvider.kotVisible ==
                                                                true
                                                        ? const KotScreen()
                                                        : uProvider.tablist[data.selectedTab] ==
                                                                    Rights
                                                                        .runner &&
                                                                uProvider.runnerVisible ==
                                                                    true
                                                            ? const RunnerScreen()
                                                            : uProvider.tablist[data.selectedTab] ==
                                                                        Rights
                                                                            .payment &&
                                                                    uProvider.paymentVisible ==
                                                                        true
                                                                ? const PaymentScreen()
                                                                : uProvider.tablist[data.selectedTab] == Rights.report &&
                                                                        uProvider.reportsVisible == true
                                                                    ? const DailyReportScreen()
                                                                    : uProvider.tablist[data.selectedTab] == Rights.chef
                                                                        ? const ChefScreen()
                                                                        : uProvider.tablist[data.selectedTab] == Rights.returns
                                                                            ? const CreditNoteScreen()
                                                                            : const HomeTab();
                                      },),

                                ),
                          ),
                        ],
                      ),
                    );
                  },),
                ),
              ),
            ),
          ),
        ),);
  }

  DataTable _createDataTable(
      List<DeviceStatus> devices, BuildContext context, Function setState,) {
    return DataTable(
      columns: _createColumns(context, devices, setState),
      rows: _createRows(devices, context, setState),
    );
  }

  List<DataColumn> _createColumns(
      BuildContext context, List<DeviceStatus> lines, Function setState,) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return [
      DataColumn(
        label: Text(
          'Device Name',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'IP',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Port',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Last Status',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Time',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Action',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
    ];
  }

  List<DataRow> _createRows(
      List<DeviceStatus> devices, BuildContext context, Function setState,) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return devices
        .map(
          (device) => DataRow(
            cells: [
              DataCell(Text(
                device.deviceNameAndNumber ?? "",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),),
              DataCell(Text(
                device.ip ?? "",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),),
              DataCell(Text(
                device.port ?? "",
                style: kfDisplayTitleSB.copyWith(
                    color: themeProvider.secondaryHeaderColor,),
              ),),
              DataCell(
                device.status == false
                    ? const Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.red,
                        ),
                      )
                    : const Center(child: Icon(Icons.check, color: Colors.green)),
              ),
              DataCell(Text(
                device.time ?? DateFormat.jm().format(DateTime.now()),
                style: kfDisplayTitleSB.copyWith(
                    color: themeProvider.secondaryHeaderColor,),
              ),),
              DataCell(
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(
                        themeProvider.secondaryHeaderColor,),
                  ),
                  onPressed: () async {
                    if (!context.mounted) return;
                    final productProvider = context.read<ProductsProvider>();
                    final userProvider = context.read<UserProvider>();
                    final userTimeString = userProvider.timeString;
                    setState(
                      () {

                        isConnecting = true;
                        device.statusString = "Checking...";
                      },
                    );
                    const PaperSize paper = PaperSize.mm80;
                    final profile = await CapabilityProfile.load();
                    final printer = NetworkPrinter(paper, profile);
                    try {
                      final PosPrintResult res = await printer
                          .connect(device.ip!, port: int.parse(device.port!));
                      if (!context.mounted) return;
                      if (res == PosPrintResult.success) {
                        device.status = true;
                        device.time = userTimeString;
                        setState(() {
                          isConnecting = false;
                          final bool exists = productProvider.deviceIds
                              .any((element) => element == device.id);

                          if (!exists) {
                            productProvider.deviceIds.insert(0, device.id!);
                          }
                          if (device.kot == true) {
                            final bool exists = productProvider.deviceKotIds
                                .any((element) => element == device.id);
                            if (!exists) {
                              productProvider.deviceKotIds
                                  .insert(0, device.id!);
                            }
                          }
                          if (device.bill == true) {
                            final bool exists = productProvider.deviceBillIds
                                .any((element) => element == device.id);
                            if (!exists) {
                              productProvider.deviceBillIds
                                  .insert(0, device.id!);
                            }
                          }

                          device.statusString = "Check Status";
                        });
                        printer.disconnect();
                      } else {
                        device.status = false;
                        productProvider.deviceIds.removeWhere((element) => element == device.id);
                        productProvider.deviceKotIds.removeWhere((element) => element == device.id);
                        productProvider.deviceBillIds.removeWhere((element) => element == device.id);

                        if (!context.mounted) return;
                        device.time = userTimeString;

                      }
                      setState(() {});
                    } catch (e) {
                      device.status = false;
                      if (!context.mounted) return;
                      device.time = userTimeString;
                      setState(
                        () {},
                      );
                    }
                    setState(
                      () {
                        isConnecting = false;
                        device.statusString = "Check Status";
                      },
                    );
                  },
                  child: Text(
                    device.statusString.isEmpty
                        ? "Check Status"
                        : device.statusString,
                  ),
                ),
              ),
            ],
          ),
        )
        .toList();
  }


  List<NavigationRailDestination> _navTabs() {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    uProvider.tablist = [];

    final List<NavigationRailDestination> menuList = [];
    if (uProvider.homeVisible) {
      menuList.add(_navigationTabWidget(
          'home', context, realHeight! * 0.01.toDouble(), 0,
          isVisible: uProvider.homeVisible, label: 'Home',),);
      uProvider.tablist.add(Rights.homescreen);
    }

    if (uProvider.orderVisible == true) {
      menuList.add(_navigationTabWidget(
          'menu', context, realHeight! * 0.01.toDouble(), 0,
          label: 'Order', isVisible: uProvider.orderVisible,),);
      uProvider.tablist.add(Rights.order);
    }
    if (uProvider.kotVisible == true) {
      menuList.add(_navigationTabWidget(
          'kot', context, realHeight! * 0.01.toDouble(), 0,
          label: 'KOT', isVisible: uProvider.kotVisible,),);
      uProvider.tablist.add(Rights.kot);
    }
    if (uProvider.runnerVisible == true) {
      menuList.add(
        _navigationTabWidget(
            'runner', context, realHeight! * 0.01.toDouble(), 0,
            label: 'Runner', isVisible: uProvider.runnerVisible,),
      );
      uProvider.tablist.add(Rights.runner);
    }
    if (uProvider.paymentVisible == true) {
      menuList.add(
        _navigationTabWidget(
            'payment', context, realHeight! * 0.01.toDouble(), 0,
            label: 'Payment', isVisible: uProvider.paymentVisible,),
      );
      uProvider.tablist.add(Rights.payment);
    }
    if (uProvider.reportsVisible == true) {
      menuList.add(
        _navigationTabWidget(
            'Activity', context, realHeight! * 0.01.toDouble(), 0,
            isVisible: uProvider.reportsVisible, label: 'Report',),
      );
      uProvider.tablist.add(Rights.report);
    }

    if (uProvider.creditNoteVisible == true) {
      menuList.add(
        _navigationTabWidget(
            'Filter', context, realHeight! * 0.01.toDouble(), 0,
            label: 'Return', isVisible: uProvider.creditNoteVisible,),
      );
      uProvider.tablist.add(Rights.returns);
    }

    return menuList;
  }
}

class DropDownMenu extends StatelessWidget {

  const DropDownMenu({
      super.key,
      this.children,
      this.isLogout = true,
      this.isVoid = false,
      this.isPrintKOT = false,
      this.isNotification = false,
  });
  final Widget? children;
  final bool isLogout;
  final bool isVoid;
  final bool isPrintKOT;
  final bool isNotification;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Align(
        alignment: Alignment.topRight,
        child: Material(
          color: Colors.transparent, //0xff1b1917
          child: Stack(
            children: [
              Container(
                padding: EdgeInsets.only(top: 25.sf, right: 15.sf),

                color: Colors.transparent,
                child: isNotification
                    ? Container(

                        width: 300.sw,
                                                        color: themeProvider.colorScheme.surface,
                        child: children,
                      )
                    : Container(
                        height: isVoid
                            ? 306.sw
                            : isPrintKOT
                                ? 210.sw
                                : 110.sw,
                        width: 155.sw,
                                                        color: themeProvider.colorScheme.surface,
                        child: children,
                      ),
              ),
              Positioned(
                top: 5,
                right: 5,
                child: GestureDetector(
                  onTap: (() {
                    Navigator.of(context).pop();
                  }),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: SvgPicture.asset(
                      'assets/svg/close-square.svg',
                      colorFilter: ColorFilter.mode(themeProvider.secondaryHeaderColor, BlendMode.srcIn),
                      height: 25.sf,
                      width: 25.sf,
                      allowDrawingOutsideViewBox: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
