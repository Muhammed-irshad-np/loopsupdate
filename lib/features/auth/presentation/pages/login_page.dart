import 'package:f2cflutter/shared/widgets/misc/scale.dart';

import 'package:f2cflutter/features/auth/auth.dart' show AvatarDao;
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/features/auth/auth.dart' show Avatars;
import 'package:f2cflutter/shared/providers/app_providers.dart';
import 'package:f2cflutter/features/auth/auth.dart' show AvatarProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/features/auth/presentation/widgets/login_form.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {

  GlobalKey<FormState> loginformkey = GlobalKey<FormState>();
  GlobalKey<FormState> registerformkey = GlobalKey<FormState>();
  late TabController _tabController;

  bool isLoading = false;

  void switchTab(int? tab) {
    _tabController.animateTo(tab ?? 0);
  }

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<AvatarProvider>(context, listen: false)
            .changeLoaderOnAvatar(status: false);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      deleteTables();
    });
  }

  Future<void> deleteTables() async {
    await ProductsDao().deleteAllTables();
    if (mounted) {
      AppProviders.disposeAllDisposableProviders(context);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Scaffold(
      backgroundColor: themeProvider.primaryColorDark,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(

          child: ConstrainedBox(
            constraints: const BoxConstraints(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 1,
                  child: Image.asset(
                    'assets/images/top-banner.png',
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 40.sh, left: 48.sw),
                      child: Image.asset(
                        'assets/images/loopsRestaurantLogoGlobal.png',
                        width: 100.sw,
                        height: 50.sh,
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        final navigator = Navigator.of(context);
                        final List<Avatars> avatarList =
                            await AvatarDao().queryAllRows();
                        if (!mounted) return;
                        if (avatarList.isNotEmpty) {
                          if (!mounted) return;
                          navigator.pushNamed('AvatarScreen');
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.only(right: 48.sw),
                        child: Icon(
                          Icons.menu,
                          color: themeProvider.secondaryHeaderColor,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(
                  height: 25.sh,
                ),
                const Center(child: LoginForm()),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
