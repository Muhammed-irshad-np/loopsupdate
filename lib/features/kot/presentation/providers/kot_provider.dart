
import 'dart:convert';

import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';

import 'package:f2cflutter/features/kot/kot.dart' show KotTabs;
import 'package:f2cflutter/features/orders/orders.dart' show Orders, OrdersProvider, ordersFromJsonWithData;
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/shared/services/snackbar_service.dart';

class KotProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  List<Orders> orders = [];
  List<Orders> pendingOrders = [];
  List<Orders> served = [];
  List<Orders> completed = [];
  List<Orders> cancelled = [];

  final List<KotTabs> _tabDetails = [
    KotTabs(status: 'To-do', quantity: 0, isTapped: true),
    KotTabs(status: 'Completed', quantity: 0, isTapped: false),
    KotTabs(status: 'Cancelled', quantity: 0, isTapped: false),
  ];

  List<KotTabs> get tabDetails {
    return _tabDetails;
  }

  void toggleKotTab(int index) {
    for (var tab in _tabDetails) {
      tab.isTapped = false;
    }
    _tabDetails[index].isTapped = true;
    if (_tabDetails[0].isTapped) {
      orders = pendingOrders;
    } else if (_tabDetails[1].isTapped) {
      orders = completed;
    } else if (_tabDetails[2].isTapped) {
      orders = cancelled;
    }
  }

  void toggleRunnerTab(int index) {
    for (final tab in _tabDetails) {
      tab.isTapped = false;
    }
    _tabDetails[index].isTapped = true;
    if (_tabDetails[0].isTapped) {
      orders = served;
    } else if (_tabDetails[1].isTapped) {
      orders = completed;
    } else if (_tabDetails[2].isTapped) {
      orders = cancelled;
    }
  }

  void filterOrders() {
    pendingOrders.clear();
    served.clear();
    completed.clear();
    cancelled.clear();

    final List<Orders> nonEptyOrders = [];

    for (var order in orders) {
      if (order.salesInvoiceLines != null &&
          order.salesInvoiceLines!.isNotEmpty) {
        nonEptyOrders.add(order);
      }
    }

    for (final Orders element in nonEptyOrders) {
      if (element.vflag == null ||
          element.vflag == "null" ||
          element.vflag == "20" ||
          element.vflag?.trim() == "0" ||
          element.vflag?.trim() == "1") {
        pendingOrders.add(element);
        served.add(element);
      } else if (element.vflag?.trim() == "2") {
        completed.add(element);
      } else {
        if (element.vflag?.trim() == "5") {
          cancelled.add(element);
        }
      }
    }

    int getKotOrderStatusRank(String? vflag) {
      switch (vflag) {
        case null:
        case "null":
          return 1; // Start
        case '20':
          return 2; // Preparing
        case '0':
          return 3; // Serve
        case '1':
          return 4; // Served
        default:
          return 5;
      }
    }

    int getRunnerOrderStatusRank(String? vflag) {
      switch (vflag) {
        case '0':
          return 1; // Serve
        case '1':
          return 2; // Served
        case null:
        case "null":
          return 3; // Start
        case '20':
          return 4; // Preparing
        default:
          return 5;
      }
    }

    pendingOrders.sort((a, b) => getKotOrderStatusRank(a.vflag)
        .compareTo(getKotOrderStatusRank(b.vflag)),);

    served.sort((a, b) => getRunnerOrderStatusRank(a.vflag)
        .compareTo(getRunnerOrderStatusRank(b.vflag)),);
  }

  void setItemPrepared(int index, int itemIndex, context) {

    if (pendingOrders.isNotEmpty && pendingOrders[index].salesInvoiceLines!.isNotEmpty) {
      if (pendingOrders[index].vflag == "0" &&
          (pendingOrders[index].salesInvoiceLines![itemIndex].vflag == null ||
           pendingOrders[index].salesInvoiceLines![itemIndex].vflag == "null")) {
        pendingOrders[index].salesInvoiceLines![itemIndex].vflag = '0';
      } else if (pendingOrders[index].vflag == "1" &&
          pendingOrders[index].salesInvoiceLines![itemIndex].vflag == '0') {
        pendingOrders[index].salesInvoiceLines![itemIndex].vflag = '1';
      }

    }
  }

  bool firstTime = true;

  Future<List<Orders>> fetchKOTifFirstTime(BuildContext context, int check,
      {bool fromRunner = false,}) async {
    if (firstTime) {
      firstTime = false;
      return fetchKOTFromDB(context, check, fromRunner: fromRunner);
    } else {
      return fetchKOTFromDB(context, check, fromRunner: fromRunner);
    }
  }

  Future<List<Orders>> fetchKOTFromDB(BuildContext context, int check,
      {bool fromRunner = false,}) async {
    final currentContext = context;
    final ordersProvider = Provider.of<OrdersProvider>(currentContext, listen: false);
    double tItems = 0;
    _tabDetails[0].quantity = 0;
    _tabDetails[1].quantity = 0;
    _tabDetails[2].quantity = 0;

    final List<Orders> nonEptyOrders = [];

    orders = await OrdersDao().queryAllRows();
    if (orders.isNotEmpty) {
      for (var i = 0; i < orders.length; i++) {
        orders[i].salesInvoiceLines =
            await OrderLineDao().queryOrderRows(orders[i].salesInvoiceId?.toString() ?? '');
        tItems = 0;
        if (orders[i].salesInvoiceLines != null) {
          if (orders[i].salesInvoiceLines!.isNotEmpty) {

            nonEptyOrders.add(orders[i]);

            for (var j = 0; j < orders[i].salesInvoiceLines!.length; j++) {
              tItems += double.parse(orders[i].salesInvoiceLines![j].qty!);
              orders[i].salesInvoiceLines![j].addOn = await PosAddOnsDao()
                  .queryAllRowsByOrderLine(orders[i].salesInvoiceId.toString(),
                      orders[i].salesInvoiceLines![j].id.toString(),);
            }

            await ordersProvider.setCustomizations(
                    orderLines: orders[i].salesInvoiceLines!,
                    orderId: orders[i].invoiceNo?.toString(),);

            orders[i].floorNo = tItems.toString();
          }
        }
      }
    }

    orders = nonEptyOrders;

    orders = orders
        .where((order) =>
            order.invoiceTypeId == "10" ||
            order.invoiceTypeId == "20" ||
            order.invoiceTypeId == "30",)
        .toList();

    _tabDetails[0].quantity = 0;
    _tabDetails[1].quantity = 0;
    _tabDetails[2].quantity = 0;

    for (var order in orders) {
      if ((order.vflag == null ||
          order.vflag == "null" ||
          order.vflag == '0' ||
          order.vflag == '1')) {
        _tabDetails[0].quantity += 1;
      } else if (order.vflag == '2') {
        _tabDetails[1].quantity += 1;
      } else if (order.vflag == '5') {
        _tabDetails[2].quantity += 1;
      }
    }

    filterOrders();
    if (check == 4) {
      toggleKotTab(0);
      toggleRunnerTab(0);
    } else if (check == 1) {
      toggleKotTab(0);
    } else {
      toggleRunnerTab(0);
    }
    notifyListeners();
    return orders;
  }

  Future<Response> kotUpdates(String? status, String? salesinvoicelineid,
      String? salesinvoiceid, BuildContext context, int check,
      {String? mode,
      String? disc,
      String? value1,
      String? value2,
      String? value3,
      String? value4,
      String? value5,
      String? value6,
      String? value7,
      String? value8,
      String? value9,
      String? value10,
      String? value11,
      String? value12,
      String? value13,
      String? value15,}) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final user = uProvider.userData;

    final String companyId = user.companyid.toString();
    final String userId = user.userId.toString();
    DateTime.now().toIso8601String();
    final Response res;
    value1 = value1 == "null" || value1 == "0" || value1 == null ? "0" : value1;
    value2 = value2 == "null" || value2 == "0" || value2 == null ? "0" : value2;
    value3 = value3 == "null" || value3 == "0" || value3 == null ? "0" : value3;
    value11 =
        value11 == "null" || value11 == "0" || value11 == null ? "0" : value11;
    value4 = value4 == "null" || value4 == "0" || value4 == null ? "0" : value4;
    value5 = value5 == "null" || value5 == "0" || value5 == null ? "" : value5;
    value6 = value6 == "null" || value6 == "0" || value6 == null ? "" : value6;
    value8 = value8 == "null" || value8 == "0" || value8 == null ? "0" : value8;
    value9 = value9 == "null" || value9 == "0" || value9 == null ? "" : value9;
    value10 =
        value10 == "null" || value10 == "0" || value10 == null ? "" : value10;
    value12 =
        value12 == "null" || value12 == "0" || value12 == null ? "" : value12;
    value13 =
        value13 == "null" || value13 == "0" || value13 == null ? "" : value13;
    value15 =
        value15 == "null" || value15 == "0" || value15 == null ? "" : value15;
    if (salesinvoicelineid != null) {
      if (status == null || status == "null") {
        status = "20";
      } else if (status == "20") {
        status = "0";
      } else if (status == "0") {
        status = "1";
      }
      final body = {
        "id": int.parse(salesinvoicelineid), // orderid
        "salesInvoiceId": int.parse(salesinvoiceid ?? "0"), //ordernumber
        "companyId": int.parse(companyId),
        "status": int.parse(status), // int
        "userId": int.parse(userId), //int
        "value1": value1,
        "value2": value2,
        "value3": value3,
        "value4": value4,
        "value5": value5,
        "value6": value6,
        "value7": value7,
        "value8": value8,
        "value9": value9,
        "value10": value10,
        "value11": value11,
        "value12": value12,
        "value13": value13,
        "value14": "",
        "value15": value15,
        "value16": "",
      };

      res = await _provider
          .post('/SalesInvoiceAPI/UpdateStatus', jsonEncode(body), headers: {
        'Content-Type': 'application/json',
        'Accept': '*/*',
        'Authorization': 'Bearer ${uProvider.userData.token}',
        'userid': '${uProvider.userData.userId}',
      },) as Response;
    } else {
      if (status == null || status == "null") {
        status = "20";
      } else if (status == '20') {
        status = "0";
      } else if (status == "0") {
        status = "1";
      } else if (status == "1") {
        status = "2";
      } else if (status == "2") {
        status = "3";
      } else if (status == "3") {
        status = "4";
      }

      final body = {
        "id": 0,
        "salesInvoiceId": int.parse(salesinvoiceid ?? "0"),
        "companyId": int.parse(companyId),
        "status": int.parse(status),
        "userId": int.parse(userId),
        "value1": value1,
        "value2": value2,
        "value3": value3,
        "value4": value4,
        "value5": value5,
        "value6": value6,
        "value7": value7,
        "value8": value8,
        "value9": value9,
        "value10": value10,
        "value11": value11,
        "value12": value12,
        "value13": value13,
        "value14": "",
        "value15": value15,
        "value16": "",
      };

      res = await _provider
          .post('/SalesInvoiceAPI/UpdateStatus', jsonEncode(body), headers: {
        'Content-Type': 'application/json',
        'Accept': '*/*',
        'Authorization': 'Bearer ${uProvider.userData.token}',
        'userid': '${uProvider.userData.userId}',
      },) as Response;
    }

    if (res.statusCode == 200) {
      final List<Orders> orders = ordersFromJsonWithData(res.body);
      final Orders? firstOrder = orders.isNotEmpty ? orders[0] : null;
      if (firstOrder?.messageId == "20") {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: firstOrder?.message as String? ?? 'Error',
            duration: const Duration(seconds: 2),);
        return res;
      } else {
        if (status == "4" || status == "6") {
          notifyListeners();
          return res;
        }

        if (salesinvoicelineid != null) {
          await OrderLineDao()
              .updateStatus(salesinvoiceid!, status, salesinvoicelineid);
        } else {
          await OrdersDao().updateStatus(salesinvoiceid!, status);
        }
        final order = Orders.fromMapFromServer(jsonDecode(res.body) as Map<String, dynamic>);
        final vflag = order.vflag;
        if (vflag != null) {
          await OrdersDao().updateStatus(order.invoiceNo! as String, vflag);
        }
        if (!currentContext.mounted) return Response("Context not mounted", 400);

        await fetchKOTFromDB(currentContext, check);
        notifyListeners();
        return res;
      }
    } else {
      notifyListeners();
      return Response("Some error", 400);
    }
  }

  @override
  void disposeValues() {
    orders.clear();
    pendingOrders.clear();
    served.clear();
    completed.clear();
    cancelled.clear();
    notifyListeners();
  }
}
