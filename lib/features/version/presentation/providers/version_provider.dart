import 'dart:io';

import 'package:f2cflutter/features/auth/auth.dart' show AvatarDao;
import 'package:f2cflutter/features/version/data/datasources/version_datasource.dart' show VersionDao;
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';

import 'package:f2cflutter/features/auth/auth.dart' show Avatars;
import 'package:f2cflutter/features/version/version.dart' show Version, VersionDetails, versionDetailsFromJson;

import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart';
import 'package:open_store/open_store.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:version/version.dart' as ver;
import 'package:f2cflutter/core/constants/app_constants.dart';

import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';

class VersionProvider extends DisposableProvider {

  final ApiService _provider = ApiService();
  VersionDetails versionDetail = VersionDetails();
  final storage = const FlutterSecureStorage();
  bool appForce = false;

  Future<VersionDetails> getVersion() async {
    final String platform = Platform.isAndroid ? "android" : "ios";
    try {
      final Response? res =
          await _provider.get('/general/getversions?type=$platform') as Response?;
      if (res?.statusCode == 200) {
        versionDetail = versionDetailsFromJson(res!.body);
      }
      return versionDetail;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> checkAppVersionAndMonitorSession(BuildContext context) async {
    final currentContext = context;
    appForce = false;
    final versionProvider = currentContext.read<VersionProvider>();
    currentContext.read<ThemeProvider>().changeStatus();
    await versionProvider.getVersion();

    if (versionProvider.versionDetail.id != null && !Platform.isWindows) {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final String version = (packageInfo.version);
      final ver.Version latestVersion =
          ver.Version.parse(version); // app package version

      final ver.Version currentVersion = ver.Version.parse(
          versionProvider.versionDetail.version!,); //API Version
      if (latestVersion != currentVersion) {
        if (versionProvider.versionDetail.force == "1") {
          if (!currentContext.mounted) return;
          showDialog<void>(
              context: currentContext,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text("App Update Required!"),
                  content: const Text(
                      "Please, update app to new version to continue using.",),
                  actions: [
                    TextButton(
                      child: const Text("Update"),
                      onPressed: () {
                        OpenStore.instance.open(
                          appStoreId:
                              iosAppId, // AppStore id of your app for iOS
                          appStoreIdMacOS:
                              iosAppId, // AppStore id of your app for MacOS (appStoreId used as default)
                          androidAppBundleId:
                              'com.f2c.loopspos.live', // Android app bundle package name
                        );
                      },
                    ),
                  ],
                );
              },);
        } else {
          if (!currentContext.mounted) return;
          await showDialog<void>(
              context: currentContext,
              builder: (BuildContext context1) {
                return AlertDialog(
                  title: const Text("App Update Required!"),
                  content: const Text(
                      "Please, update app to new version to continue using.",),
                  actions: [
                    TextButton(
                      child: const Text("Update now"),
                      onPressed: () {
                        OpenStore.instance.open(
                          appStoreId:
                              iosAppId, // AppStore id of your app for iOS
                          appStoreIdMacOS:
                              iosAppId, // AppStore id of your app for MacOS (appStoreId used as default)
                          androidAppBundleId:
                              'com.f2c.loopspos.live', // Android app bundle package name
                        );
                      },
                    ),
                    TextButton(
                      child: const Text("Later"),
                      onPressed: () async {
                        Navigator.pop(context1);
                        if (!currentContext.mounted) return;
                        await moveToLogin(currentContext);
                      },
                    ),
                  ],
                );
              },);
        }
      } else {
        if (!currentContext.mounted) return;
        await moveToLogin(currentContext);
      }
    } else {
      if (!currentContext.mounted) return;
      await moveToLogin(currentContext);
    }
  }

  Future<void> moveToLogin(BuildContext context) async {
    final currentContext = context;
    final List<Version> versions = await VersionDao().queryAllRows();
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    final String versionData = (packageInfo.version);
    final Version version = Version(
        currentVersion:
            versions.isEmpty ? versionData : versions[0].currentVersion,
        newVersion: versionData,);
    if (versions.isEmpty || versionData != versions[0].currentVersion) {
      await ProductsDao().dropAndCreateTables();
      await VersionDao().insert(version);
    } else {
      await OrdersDao().queryAllColumns();
      await OrderLineDao().queryAllColumns();
    }

    try {
      final List<Avatars> avatarList = await AvatarDao().queryAllRows();
      if (!currentContext.mounted) return;
      if (avatarList.isNotEmpty) {
        Navigator.pushNamedAndRemoveUntil(
            currentContext, 'AvatarScreen', (_) => false,);
      } else {
        Navigator.pushNamedAndRemoveUntil(currentContext, 'Login', (_) => false);
      }
    } catch (e) {
      if (!currentContext.mounted) return;
      Navigator.pushNamedAndRemoveUntil(currentContext, 'Login', (_) => false);
    }
  }

  @override
  void disposeValues() {}
}
