import 'dart:ui';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/shared/providers/app_providers.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:f2cflutter/features/version/version.dart' show VersionProvider;

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {

  TextEditingController passwordController = TextEditingController();
  GlobalKey<FormState> loginformkey = GlobalKey<FormState>();

  Future<void> onSubmit() async {
    final uProvider = context.read<UserProvider>();
    if (loginformkey.currentState!.validate()) {
      final ApiService provider = ApiService();

      final http.Response res = (await provider.post(
          '/AuthAPI?username=${uProvider.userData.userId}&password=${passwordController.text}',
          null,)) as http.Response;
      if (!mounted) return;
      if (res.statusCode == 200) {
        Navigator.of(context).pop();
      } else {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Incorrect PIN or Password',
            duration: const Duration(seconds: 2),);
      }
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uProvider = context.read<UserProvider>();
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final tProvider = Provider.of<ThemeProvider>(context, listen: false);
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Material(
        color: Colors.transparent,
        child: Container(
          color: Colors.transparent,
          width: MediaQuery.of(context).size.width * 0.9,
          child: Center(
            child: Form(
              key: loginformkey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image(
                    image: const AssetImage(
                        'assets/images/loopsRestaurantLogoGlobal.png',),
                    width: MediaQuery.of(context).size.width * 0.1.sw,

                  ),
                  SizedBox(
                    height: 30.sh,
                  ),
                  Text(
                    "${uProvider.userData.firstName!} | ${uProvider.selectedCompany.companyName}",
                    style: TextStyle(
                        color: themeProvider.secondaryHeaderColor,
                        fontSize: 24.sf,
                        fontWeight: FontWeight.w600,),
                  ),
                  SizedBox(
                    height: 40.sh,
                  ),
                  const Text(
                      "Your PIN or Password is required to retrieve your session ",),
                  SizedBox(
                    height: 20.sh,
                  ),
                  SizedBox(
                    width: 280,
                    child: kTextInputField(
                      contentPadding:
                          const EdgeInsets.only(bottom: 0.0, top: 5.0),

                      prefix:
                          const Padding(padding: EdgeInsets.only(left: 15.0)),
                      onFieldSubmitted: (val) {
                        onSubmit();
                      },
                      suffix: IconButton(
                        icon: Icon(
                          Icons.arrow_forward,
                          color: themeProvider.secondaryHeaderColor,
                        ),
                        onPressed: () async {
                          await onSubmit();
                        },
                      ),
                      isDense: true,
                      capitalization: TextCapitalization.none,
                      controller: passwordController,
                      cursorColour: themeProvider.secondaryHeaderColor,
                      password: true,
                      title: 'Enter PIN or Password',
                      titleStyle:
                          kBodyTitleRS.copyWith(color: themeProvider.cardColor),
                      fillColor: themeProvider.primaryColorLight,
                      validator: RequiredValidator(
                        errorText: 'Please enter PIN or Password',
                      ).call,
                    ),
                  ),
                  SizedBox(
                    height: 30.sh,
                  ),
                  InkWell(
                      onTap: () async {
                        final currentContext = context;
                        final contextForDispose = context;
                        if (!context.mounted) return;
                        const storage = FlutterSecureStorage();
                        final versionProvider = currentContext.read<VersionProvider>();
                        await storage.deleteAll();
                        await ProductsDao().deleteAllTables();
                        tProvider.changeStatus();
                        if (!context.mounted) return;
                        AppProviders.disposeAllDisposableProviders(contextForDispose);
                        if (!context.mounted) return;
                        await versionProvider.checkAppVersionAndMonitorSession(contextForDispose);
                      },
                      child: Text(
                        "OR, sign in as a new user",
                        style: kfDisplayTitleSB.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
