import 'dart:convert';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/features/dashboard/data/models/menu_model.dart';
import 'package:f2cflutter/shared/providers/app_providers.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/version/version.dart' show VersionProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:f2cflutter/features/dashboard/dashboard.dart' show infoCard, menucard;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  final storage = const FlutterSecureStorage();
  final ApiService _apiProvider = ApiService();
  GlobalKey<ScaffoldState> drawerKey = GlobalKey();

  bool isLoading = true;
  List<MenuModel> menus = [
    MenuModel(
      title: 'loopsInvoice',
      icon: 'assets/svg/quote.svg',
      route: 'Invoice',
      count: 0,
    ),
    MenuModel(
      title: 'loopsQuote',
      icon: 'assets/svg/form.svg',
      route: 'Quote',
      count: 0,
    ),
  ];

  GlobalKey<ScaffoldState> get drawer {
    return drawerKey;
  }

  Future<void> dashboardValue() async {
    final String companyId = Provider.of<UserProvider>(context, listen: false)
        .userData
        .companyid
        .toString();
    final res = await _apiProvider.get(
      '/temp7/GetById?id=&companyid=$companyId',
    ) as Response;
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final MenuModel updateInv = menus.firstWhere((item) => item.route == 'Invoice');
      final MenuModel updatQuo = menus.firstWhere((item) => item.route == 'Quote');
      setState(() {
        isLoading = false;
        updateInv.count = int.parse(data[0]["postedUserName"].toString());
        updatQuo.count = int.parse(data[0]["unPostedUserID"].toString());
      });
    }

    if (res.statusCode == 401) {
      await storage.deleteAll();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, 'Login', (_) => false);
      }
    }
  }

  @override
  void initState() {
    dashboardValue();
    super.initState();
  }

  Future<void> navigateToScreens() async {
    await context
        .read<VersionProvider>()
        .checkAppVersionAndMonitorSession(context);

  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    final tProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Scaffold(
      key: drawer,
      drawer: Drawer(
        child: Container(
          color: kWhite,
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              SizedBox(
                child: DrawerHeader(
                  decoration: BoxDecoration(color: themeProvider.primaryColor),
                  padding: EdgeInsets.zero,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Consumer<UserProvider>(builder: (context, data, child) {
                        return Expanded(
                          child: Container(
                            color: themeProvider.primaryColor,
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '${data.user.firstName} ${data.user.address2}',
                                  style: kHeadTitleB.copyWith(color: kWhite),
                                  maxLines: 2,
                                ),
                                const SizedBox(
                                  height: 5,
                                ),
                                Text(
                                  '${data.user.email}',
                                  style: kSubHeadingR.copyWith(color: kWhite),
                                ),
                                Text(
                                  'loopsCLOUD ID ${data.user.userId} ',
                                  style: kSmallTitleR.copyWith(color: kWhite),
                                ),
                              ],
                            ),
                          ),
                        );
                      },),
                    ],
                  ),
                ),
              ),
              ListTile(
                title: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/svg/apps.svg',
                      colorFilter: ColorFilter.mode(themeProvider.primaryColor, BlendMode.srcIn),
                      height: 20,
                      width: 20,
                    ),
                    const Text(
                      '    Dashboard',

                    ),
                  ],
                ),
              ),

              ListTile(
                onTap: () {
                  drawer.currentState?.closeDrawer();
                  Navigator.pushNamed(context, 'HomeScreen');
                },
                title: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/svg/apps.svg',
                      colorFilter: ColorFilter.mode(themeProvider.primaryColor, BlendMode.srcIn),
                      height: 20,
                      width: 20,
                    ),
                    const Text(
                      '    Products design',
                      style: kBodyTitleR,
                    ),
                  ],
                ),
              ),
              ListTile(
                onTap: () {
                  drawer.currentState?.closeDrawer();
                  Navigator.pushNamed(context, 'Products');
                },
                title: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/svg/apps.svg',
                      colorFilter: ColorFilter.mode(themeProvider.primaryColor, BlendMode.srcIn),
                      height: 20,
                      width: 20,
                    ),
                    const Text(
                      '    Products',
                      style: kBodyTitleR,
                    ),
                  ],
                ),
              ),
              ListTile(
                onTap: () async {
                  final contextForDispose = context;
                  drawer.currentState?.closeDrawer();
                  await storage.deleteAll();
                  tProvider.changeStatus();
                  if (!context.mounted) return;
                  final productProvider = Provider.of<ProductsProvider>(context, listen: false);
                  await productProvider.deleteAllProductTables();
                  if (!context.mounted) return;
                  AppProviders.disposeAllDisposableProviders(contextForDispose);
                  if (!context.mounted) return;
                  await navigateToScreens();
                },
                title: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/svg/logout.svg',
                      colorFilter: ColorFilter.mode(Colors.red[800]!, BlendMode.srcIn),
                      height: 20,
                      width: 20,
                    ),
                    Text(
                      '    Logout',
                      style: kBodyTitleSB.copyWith(color: Colors.red[800]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => drawer.currentState?.openDrawer(),
          icon: const Icon(
            Icons.menu,
            size: 30,
          ),
        ),
        backgroundColor: themeProvider.primaryColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: Image.asset(
              'assets/images/loop_white.png',
              height: 90,
              width: 90,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            infoCard(context),
            Visibility(
              visible: !isLoading,
              child: GridView.builder(
                scrollDirection: Axis.vertical,
                padding: const EdgeInsets.all(15),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: MediaQuery.of(context).size.width /
                      (MediaQuery.of(context).size.height / 1.8),
                ),
                itemCount: menus.length,
                itemBuilder: (BuildContext ctx, index) {
                  final MenuModel item = menus[index];
                  return menucard(item, context);
                },
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
