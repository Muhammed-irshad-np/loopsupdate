import 'dart:convert';
import 'dart:developer';

import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/features/auth/auth.dart' show AvatarDao;
import 'package:f2cflutter/features/notifications/data/datasources/notification_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/auth/auth.dart' show Avatars;
import 'package:f2cflutter/features/auth/data/models/company_model.dart';
import 'package:f2cflutter/features/auth/data/models/devices_model.dart';
import 'package:f2cflutter/features/notifications/notifications.dart' show Notifications;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/customers/customers.dart' show StaffDetails;
import 'package:f2cflutter/features/auth/auth.dart' show UserRights, UserModel;
import 'package:f2cflutter/features/auth/data/models/user_rights_model.dart' show userRightsFromJson;
import 'package:f2cflutter/features/customers/data/models/staff_model.dart' show staffDetailsFromJson;
import 'package:f2cflutter/features/auth/auth.dart' show AvatarProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:f2cflutter/shared/services/navigation_service.dart';
import 'package:f2cflutter/features/notifications/notifications.dart' show NotificationProvider;

class UserProvider extends DisposableProvider {

  final FlutterSecureStorage storage = const FlutterSecureStorage();

  final ApiService _provider = ApiService();
  final NavigationService _navigation = NavigationService();
  int selectedTab = 0;

  UserModel user = UserModel();
  List<UserRights> userRights = [];
  List<Devices> devices = [];
  List<Devices> filterdKOTDevices = [];
  List<Devices> filterdDevices = [];
  List<Devices> filteredCashRegistries = [];
  CompanyDetails companyDetails = CompanyDetails();
  List<StaffDetails> staffDetails = [];
  CompanyDetails selectedCompany = CompanyDetails();
  GlobalKey<ScaffoldState> drawerKey = GlobalKey();

  bool isLoading = false;
  bool homeVisible = true;
  bool? dineInVisible = false;
  bool? deliveryVisible = false;
  bool? takeAwayVisible = false;
  bool? tableVisible = false;
  bool? orderVisible = false;
  bool? orderViewVisible = false;
  bool? voidOrderVisible = false;
  bool? reportsVisible = false;
  bool? kotVisible = false;
  bool? creditNoteVisible = false;
  bool? chefVisible = false;
  bool? runnerVisible = false;
  bool? paymentVisible = false;
  bool? mergeBillVisible = false;
  bool? splitBillVisible = false;
  bool? returnsVisible = false;
  bool? voidPaymentVisible = false;
  bool? editOrderVisible = false;
  bool? orderSubmitVisible = false;
  bool? menuCardVisible = false;
  bool? discountVisible = false;
  bool bluetoothLoading = false;
  List<dynamic> tablist = [];
  int checkupdate = 0;
  int userupdate = 0;
  bool rememberMe = false;
  bool showLock = false;

  GlobalKey<ScaffoldState> get drawer {
    return drawerKey;
  }

  UserModel get userData {
    return user;
  }

  Orders? gorder;

  String? timeString;

  void getTime() {
    final String formattedDateTime = _formatDateTime();
    timeString = formattedDateTime;
    notifyListeners();
  }

  String _formatDateTime() {
    return DateFormat.jm().format(DateTime.now());
  }

  Future<void> getDevices() async {
    filterdDevices = [];
    filterdKOTDevices = [];
    filteredCashRegistries = [];
    try {
      final Response? res = await _provider.post(
          "/DevicesAPI/GetDevicesList",
          jsonEncode({
            "compid": user.companyid,
            "pageNumber": 1,
            "rowsPerPage": 80000,
            "startDate": null,
            "endDate": null,
            "filterValue": "",
            "flag": 0,
          }),
          headers: {
            'accept': '*/*',
            'Authorization': 'Bearer ${user.token.toString()}',
            'userid': user.userId.toString(),
            'Content-Type': 'application/json',
          },) as Response?;

      if (res?.statusCode == 200) {
        log("get devices");
        devices = devicesFromJson(res!.body);
        for (var device in devices) {
          if (device.isBill == true) {
            filterdDevices.add(device);
          }
          if (device.isKot == true) {
            filterdKOTDevices.add(device);
          }
          if (device.deviceTypeId == 5) {
            filteredCashRegistries.add(device);
          }
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getUserRights() async {
    final userid = await storage
        .read(key: 'data')
        .then((value) => jsonDecode(value!)['userId']);

    final companyid = await storage
        .read(key: 'data')
        .then((value) => jsonDecode(value!)['companyid']);

    final token = await storage.read(key: 'token');
    final Response? res1 = await _provider.get(
        '/AuthAPI/MenuPermision?userId=$userid&companyid=$companyid',
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
          'userid': userid.toString(),
        },) as Response?;
    try {
      if (res1?.statusCode == 200) {
        log("get user rights");
        userRights = userRightsFromJson(res1!.body);

        dineInVisible = false;
        deliveryVisible = false;
        takeAwayVisible = false;
        tableVisible = false;
        orderVisible = false;
        orderViewVisible = false;
        voidOrderVisible = false;
        reportsVisible = true;
        kotVisible = false;
        creditNoteVisible = false;
        chefVisible = false;
        runnerVisible = false;
        paymentVisible = false;
        mergeBillVisible = false;
        splitBillVisible = false;
        returnsVisible = false;
        voidPaymentVisible = false;
        editOrderVisible = false;
        orderSubmitVisible = false;
        menuCardVisible = false;
        discountVisible = false;
        for (var rights in userRights) {
          if (rights.menuName == Rights.homescreen.name &&
              rights.editAllowed == true) {
            homeVisible = true;
          } else if (rights.menuName == Rights.dinein.name &&
              rights.editAllowed == true) {
            dineInVisible = true;
          } else if (rights.menuName == Rights.delivery.name &&
              rights.editAllowed == true) {
            deliveryVisible = true;
          } else if (rights.menuName == Rights.takeaway.name &&
              rights.editAllowed == true) {
            takeAwayVisible = true;
          } else if ((rights.menuName == Rights.tablereserve.name &&
                  rights.editAllowed == true) ||
              (rights.menuName == Rights.tableseat.name &&
                  rights.editAllowed == true)) {
            tableVisible = true;
          } else if (rights.menuName == Rights.order.name &&
              rights.editAllowed == true) {
            orderVisible = true;
          } else if (rights.menuName == Rights.orderview.name &&
              rights.editAllowed == true) {
            orderViewVisible = true;
          } else if (rights.menuName == Rights.voidorder.name &&
              rights.editAllowed == true) {
            voidOrderVisible = true;
          } else if (rights.menuName == Rights.kot.name &&
              rights.editAllowed == true) {
            kotVisible = true;
            chefVisible = true;
          } else if (rights.menuName == Rights.runner.name &&
              rights.editAllowed == true) {
            runnerVisible = true;
          } else if (rights.menuName == Rights.payment.name &&
              rights.editAllowed == true) {
            paymentVisible = true;
          } else if (rights.menuName == Rights.returns.name &&
              rights.editAllowed == true) {
            creditNoteVisible = true;
          } else if (rights.menuName == Rights.report.name &&
              rights.editAllowed == true) {
            reportsVisible = true;
          } else if (rights.menuName == Rights.mergebill.name &&
              rights.editAllowed == true) {
            mergeBillVisible = true;
          } else if (rights.menuName == Rights.splitbill.name &&
              rights.editAllowed == true) {
            splitBillVisible = true;
          } else if (rights.menuName == Rights.voidfrompayment.name &&
              rights.editAllowed == true) {
            voidPaymentVisible = true;
          } else if (rights.menuName == Rights.editorder.name &&
              rights.editAllowed == true) {
            editOrderVisible = true;
          } else if (rights.menuName == Rights.ordersubmit.name &&
              rights.editAllowed == true) {
            orderSubmitVisible = true;
          } else if (rights.menuName == Rights.menucard.name &&
              rights.editAllowed == true) {
            menuCardVisible = true;
          } else if (rights.menuName == Rights.discount.name &&
              rights.editAllowed == true) {
            discountVisible = true;
          }
        }

        if (kDebugMode) {
          print(orderVisible);
        }
        if (kDebugMode) {
          print(splitBillVisible);
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getCompanyData() async {
    try {
      final token = await storage.read(key: 'token');

      final Response? res = await _provider.get(
          '/CompanyAPI/GetCompany?CompanyId=${user.companyid} &userId=${user.userId}',
          headers: {
            'accept': '*/*',
            'Authorization': 'Bearer $token',
            'userid': user.userId.toString(),
          },) as Response?;

      if (res?.statusCode == 200) {
        log("get company data");
        companyDetails = companyDetailsFromJson(res!.body);

        selectedCompany = companyDetails;
        decimalPoints = selectedCompany.decimalpoint ?? 2;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> getData() async {
    getUserRights();
    getDevices();
    getCompanyData();
    getStaffData();
    setGorder();
  }

  Future<void> getStaffData() async {
    try {
      final Response? res = await _provider.post(
          '/StaffAPI/GetStaffList',
          jsonEncode({
            "compid": user.companyid,
            "pageNumber": 1,
            "rowsPerPage": 80000,
            "startDate": null,
            "endDate": null,
            "filterValue": "",
            "flag": 0,
          }),
          headers: {
            'accept': '*/*',
            'Authorization': 'Bearer ${user.token.toString()}',
            'userid': user.userId.toString(),
            'Content-Type': 'application/json',
          },) as Response?;

      if (res?.statusCode == 200) {
        log("get stFF DETAILS");
        staffDetails = staffDetailsFromJson(res!.body);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> login(String username, String password, BuildContext context,
      {bool? checkValue, bool fromAvatar = false,}) async {
    AvatarProvider? avatarProvider;
    if (fromAvatar) {
      avatarProvider = context.read<AvatarProvider>();
    }
    try {
      if (!fromAvatar) {
        changeLoaderStatus(status: true);
      }
      await loginUser(username, password, context,
          checkValue: checkValue, fromAvatar: fromAvatar,);
      if (fromAvatar == true && avatarProvider != null) {
        avatarProvider.changeLoaderOnAvatar(status: false);
      }
      if (!fromAvatar) {
        changeLoaderStatus(status: false);
      }
    } catch (e) {
      if (!fromAvatar) {
        changeLoaderStatus(status: false);
      }
      if (fromAvatar == true && avatarProvider != null) {
        avatarProvider.changeLoaderOnAvatar(status: false);
      }
      if (kDebugMode) {
        print("${e}is the error");
      }
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Try Again!",
          duration: const Duration(seconds: 2),);
    }

  }

  Future<dynamic> loginUser(String username, String password, BuildContext context,
      {bool? checkValue, bool? fromAvatar,}) async {
    final currentContext = context;
    final notificationProvider = Provider.of<NotificationProvider>(currentContext, listen: false);
    final avatarProvider = fromAvatar == true ? currentContext.read<AvatarProvider>() : null;
    final Response? res = await _provider.post(
        '/AuthAPI?username=$username&password=$password', null,) as Response?;
    if (res?.statusCode == 200) {

      final data = jsonDecode(res!.body) as Map<String, dynamic>;
      user = UserModel.fromJson(data);

      if (user.userId == 0) {
        SnackbarService.rawSnackbar(
            backgroundColor: preparedGreen,
            message: 'Invalid username or password',
            duration: const Duration(seconds: 2),);
        return;
      }
      await storage.write(key: 'token', value: user.token);

      await storage.write(key: 'data', value: json.encode(data));
      if (checkValue == true) {
        final Avatars avatar = Avatars(userId: username, userName: user.firstName);
        storeAvatarToDao(avatar);
      }

      final Notifications notification =
          Notifications(id: user.notificationId.toString());
      await NotificationDao().insert(notification);
      notificationProvider.lastID = user.notificationId.toString();
      final List<dynamic> x = await NotificationDao().querySelect();
      debugPrint("length${x.length}");

      await getData();

      changeLoaderStatus(status: false);
      SnackbarService.rawSnackbar(
          backgroundColor: preparedGreen,
          message: 'Login Success',
          duration: const Duration(seconds: 2),);

      SchedulerBinding.instance.addPostFrameCallback((_) {
        _navigation.pushNamedAndRemoveUntil('HomeScreen');
      });

    } else {
      fromAvatar == true
          ? SnackbarService.rawSnackbar(
              backgroundColor: Colors.red,
              message: 'Enter Valid Pin',
              duration: const Duration(seconds: 2),)
          : SnackbarService.rawSnackbar(
              backgroundColor: Colors.red,
              message: 'loopsID or Password Incorrect',
              duration: const Duration(seconds: 2),);
      if (fromAvatar == true && avatarProvider != null) {
        avatarProvider.changeLoaderOnAvatar(status: false);
        notifyListeners();
      }
      changeLoaderStatus(status: false);
      notifyListeners();
      return;
    }
    notifyListeners();
  }

  Future<void> setGorder({Orders? passedOrder}) async {
    if (passedOrder != null) {
      gorder = passedOrder;
    } else {
      final List<Orders> orders = await OrdersDao().queryAllRows();
      if (orders.isNotEmpty) {
        log("set g order");
        gorder = orders[0] as Orders?;
      }
    }
    notifyListeners();
  }

  Future<void> userSession() async {
    final String? localstorage = await storage.read(key: "data");

    final data = json.decode(localstorage!) as List<dynamic>;
    user = UserModel.fromJson(data[0] as Map<String, dynamic>);
    await setGorder();
    changeIndex(0);

    notifyListeners();
  }

  Future<Response> registerUser(
      Map<String, dynamic> body, BuildContext context,) async {
    final Response res = await _provider.post('/User/saveClouduser', body) as Response;
    if (res.statusCode == 200) {
      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Contact Administration',
      duration: const Duration(seconds: 2),);
    return Response('', 400);
  }

  Future<Response> resetPassword(String id, int check, BuildContext context,
      {String? code,}) async {
    final String now = DateTime.now().toIso8601String();
    final Response res = await _provider.post(
        '/user/saveuserverification?userid=$id&check=$check&code=$code&timelimit=$now',
        null,) as Response;
    if (res.statusCode == 200) {
      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Contact Administration',
      duration: const Duration(seconds: 2),);
    return Response('', 400);
  }

  Future<Response> retreiveID(String email, int check, BuildContext context,
      {String? code,}) async {
    final String now = DateTime.now().toIso8601String();
    final Response res = await _provider.post(
        '/user/saveuserverification?email=$email&check=$check&code=$code&timelimit=$now',
        null,) as Response;
    if (res.statusCode == 200) {
      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Contact Administration',
      duration: const Duration(seconds: 2),);
    return Response('', 400);
  }

  Future<Response> sendEmail(String email, int check, BuildContext context,
      {String? code,}) async {
    try {
      final Response res = await http.post(
          Uri.parse('$emailFullUrl/home/sendUserEmail?receiver=$email&key=$f2ckey&code=$code&check=$check',),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(null),);
      if (res.statusCode == 200) {
        return res;
      }
      return Response('', res.statusCode);
    } catch (e) {
      return Response('', 400);
    }
  }

  void changeIndex(int index) {
    selectedTab = index;
    if (userupdate == 1) {
      checkupdate = 0;
    }

    if (index == 0) {

      SchedulerBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }

    notifyListeners();
  }

  Future<void> storeAvatarToDao(Avatars data) async {
    await AvatarDao().insertOrUpdateForFetching(data);
    notifyListeners();
  }

  void changeLoaderStatus({bool? status = false}) {
    isLoading = status!;
    notifyListeners();
  }

  void changeLockVisibility(dynamic val) {
    showLock = val as bool;
    notifyListeners();
  }

  @override
  void disposeValues() {
    gorder = null;
    selectedTab = 0;
    dineInVisible = false;
    deliveryVisible = false;
    takeAwayVisible = false;
    tableVisible = false;
    orderVisible = true;
    orderViewVisible = false;
    voidOrderVisible = false;
    kotVisible = false;
    runnerVisible = false;
    paymentVisible = false;
    creditNoteVisible = false;
    chefVisible = false;
    returnsVisible = false;
    discountVisible = false;
    mergeBillVisible = false;
    splitBillVisible = false;
    voidPaymentVisible = false;
    editOrderVisible = false;
    homeVisible = true;
    showLock = false;
    devices = [];
    filteredCashRegistries = [];
    isLoading = false;
    checkupdate = 0;
  }
}
