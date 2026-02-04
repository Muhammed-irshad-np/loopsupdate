
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/features/auth/auth.dart' show Avatars, AvatarProvider;
import 'package:f2cflutter/shared/providers/app_providers.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/presentation/widgets/avatar_card.dart';
import 'package:f2cflutter/features/auth/presentation/widgets/avatar_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

class AvatarScreen extends StatefulWidget {
  const AvatarScreen({super.key});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  List<Avatars> avatars = [];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 0), () {
      fetchAvatars();
    });

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      deleteTables();
    });
  }

  Future<void> deleteTables() async {
    await ProductsDao().deleteAllTables();
    if (!mounted) return;
    AppProviders.disposeAllDisposableProviders(context);
  }

  Future<dynamic> fetchAvatars() async {
    final avatarProvider = Provider.of<AvatarProvider>(context, listen: false);

    avatars = await avatarProvider.fetchAvatarFromDb();
    avatarProvider.changeLoaderOnAvatar(status: false);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return ScreenUtilInit(
        designSize: const Size(1194, 834),
        builder: (BuildContext context, Widget? child) {
          return Scaffold(
            backgroundColor: themeProvider.primaryColorDark,
            resizeToAvoidBottomInset: true,
            body: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  child: Column(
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
                            padding: EdgeInsets.only(left: 48.w, top: 40.h),
                            child: Image.asset(
                              'assets/images/restaurantPosLogo.png',
                              width: 100.w,
                              height: 50.h,
                            ),
                          ),
                        ],
                      ),
                      Provider.of<AvatarProvider>(context, listen: true)
                                  .isAvatarLoading ==
                              true
                          ? Center(
                              child: SpinKitDualRing(
                              color: themeProvider.secondaryHeaderColor,
                              size: 50,
                            ),)
                          : _avatarSection(),
                    ],
                  ),
                ),),
            floatingActionButton: FloatingActionButton.small(
              onPressed: () {
                Navigator.pushNamed(context, "Login");
              },
              shape: RoundedRectangleBorder(
                  side: BorderSide(
                      width: 1, color: themeProvider.secondaryHeaderColor,),
                  borderRadius: BorderRadius.circular(100),),
              backgroundColor: Colors.transparent,
              child: Icon(
                Icons.close,
                color: themeProvider.secondaryHeaderColor,
              ),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
          );
        },);
  }

  Widget _avatarSection() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return Padding(
      padding: EdgeInsets.only(left: 48.w, top: 40.h, right: 10.w),
      child: Wrap(
        runSpacing: 4,
        spacing: 4,
        alignment: WrapAlignment.center,
        children: List.generate(avatars.length, (index) {
          return GestureDetector(
              onTap: () async {
                context.read<AvatarProvider>().isAvatarLoading = false;
                return showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    isDismissible: true,
                    backgroundColor: themeProvider.primaryColorDark,
                    builder: (BuildContext context) {
                      return StatefulBuilder(builder: (context, state) {
                        return avatarPopup(avatars[index], context, state);
                      },);
                    },);
              },
              child: avatarCard(avatars[index], context),);
        }),
      ),
    );
  }
}
