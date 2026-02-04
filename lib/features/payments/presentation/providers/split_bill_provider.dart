import 'dart:convert';
import 'dart:developer';

import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/orders/orders.dart' show PosAddOns, ordersFromJson;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:f2cflutter/shared/services/navigation_service.dart';

import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/core/utils/random_number.dart';

class SplitBillProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  int splitDefaultCount = 2;
  int maximumCount = 2;
  List<OrderLine> initialLines = [];
  List<OrderLine> selectedLines = [];
  List<List<OrderLine>> dynamicArrays = [];
  int selectedIndex = 0;
  bool isSplitApiLoading = false;
  String loaderMessageOnSplitScreen = "";
  double finalTotal = 0;
  double finalTax = 0;
  double finalAmount = 0;

  void changeSplitDefaultCount(int count) {
    splitDefaultCount = count;
    notifyListeners();
  }

  void assignInitialLines(Orders passedOrder) {
    selectedLines = [];
    dynamicArrays = [];
    selectedIndex = 0;
    initialLines = passedOrder.salesInvoiceLines!;
    notifyListeners();
  }

  void generateDynamicArrays() {
    if (dynamicArrays.length < splitDefaultCount) {
      for (int i = dynamicArrays.length; i < splitDefaultCount; i++) {
        dynamicArrays.insert(dynamicArrays.length, []);
        if (i == 0) {
          dynamicArrays[i] = initialLines;
        }
      }
    }
  }

  void reduceDynamicArrays() {
    final List<List<OrderLine>> filteredArray =
        dynamicArrays.where((element) => element.isEmpty).toList();

    if (filteredArray.isNotEmpty) {
      dynamicArrays.remove(filteredArray.first);
    } else {
      final List<OrderLine> lastArray = dynamicArrays.last;
      final List<OrderLine> firstArray = dynamicArrays.first;
      final List<OrderLine> newOne = [...firstArray, ...lastArray];
      dynamicArrays[0] = newOne;
      dynamicArrays.removeLast();
    }
    notifyListeners();
  }

  void insertSelectedLinesToArray(
      {required int index, required BuildContext context,}) {
    if (selectedLines.isNotEmpty) {
      final List<OrderLine> cloneList = [...dynamicArrays[index]];
      for (int i = 0; i < selectedLines.length; i++) {
        cloneList.add(selectedLines[i]);
      }

      for (OrderLine line in cloneList) {
        line.selectedLine = false;
      }
      dynamicArrays[index] = cloneList.toSet().toList();
      for (var orderlines in dynamicArrays) {
        for (OrderLine line in orderlines) {
          final product = Provider.of<ProductsProvider>(context, listen: false)
              .productsFromServer
              .firstWhere(
                (p) => p.productId.toString() == line.productId,
              );

          product.taxRate.toString();
          line.salesInvoiceId = null;

          line.amount = generateDoublePrecised(
                  double.parse(line.amount ?? "0.0"), decimalPoints,)
              .toString();
          line.taxAmount =
              generateDoublePrecised(line.taxAmount ?? 0.0, decimalPoints);
          line.netAmount =
              generateDoublePrecised(line.netAmount ?? 0.0, decimalPoints);
          if (line.addOn!.isNotEmpty) {
            for (PosAddOns addons in line.addOn!) {
              addons.ids = null;
              addons.orderNo = "";
            }
          }
        }
      }
    }

    removeFromAllArrays(selectedLines, index);
    selectedLines = [];
    notifyListeners();
  }

  void removeFromAllArrays(List<OrderLine> selectedLines, int index) {
    for (int i = 0; i < dynamicArrays.length; i++) {
      if (i != index) {
        for (int j = 0; j < selectedLines.length; j++) {
          dynamicArrays[i].removeWhere((element) =>
              element.salesInvoiceLineId ==
              selectedLines[j].salesInvoiceLineId,);
        }
      }
    }
  }

  void removeSpecificArray(int index) {
    if (dynamicArrays[index].isEmpty) {
      dynamicArrays.removeAt(index);
      splitDefaultCount = splitDefaultCount - 1;
      notifyListeners();
      return;
    }
    final List<OrderLine> specificArray = dynamicArrays[index];
    final List<OrderLine> firstArray = dynamicArrays.first;
    final List<OrderLine> newOne = [...firstArray, ...specificArray];
    dynamicArrays[0] = newOne.toSet().toList();
    dynamicArrays.removeAt(index);
    splitDefaultCount = splitDefaultCount - 1;
    notifyListeners();
  }

  void changeSelectedIndex(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  void changeActive(OrderLine line) {
    line.selectedLine = !line.selectedLine;
    if (line.selectedLine == true) {
      selectedLines.add(line);
    } else {
      selectedLines.remove(line);
    }
    notifyListeners();
  }

  String calculateTotal(List<OrderLine> lines) {
    finalTotal = 0;
    finalAmount = 0;
    finalTax = 0;
    for (OrderLine line in lines) {
      finalTotal += line.netAmount ?? 0.0;
      finalAmount += double.parse(line.amount ?? "0.0");
      finalTax += line.taxAmount ?? 0.0;
    }
    finalTotal = generateDoublePrecised(finalTotal, decimalPoints);
    finalAmount = generateDoublePrecised(finalAmount, decimalPoints);
    finalTotal = generateDoublePrecised(finalTotal, decimalPoints);

    return finalTotal.toString();
  }

  Future<Response> generateFinalOrder(Orders currentOrder, BuildContext context) async {
    final currentContext = context;
    final Orders? order = await OrdersDao().queryAllRowsByIds(currentOrder.invoiceNo as String?);
    if (!currentContext.mounted) return Response('', 400);
    if (order!.invoiceNo == null) {
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Unable to Split, Try Again',
        duration: const Duration(seconds: 2),);
      NavigationService().pop();
      return Response('', 400);
    }

    dynamicArrays.removeWhere((lineList) => lineList.isEmpty);

    if (dynamicArrays.length == 1) {
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Unable to Split, Try Again',
        duration: const Duration(seconds: 2),);
      NavigationService().pop();
      return Response('', 400);
    }

    final List<Map<String, dynamic>> splitRequest = [];
    if (!currentContext.mounted) return Response('', 400);
    final uProviderForRequest = Provider.of<UserProvider>(currentContext, listen: false);

    for (List<OrderLine> splitSection in dynamicArrays) {
      if (splitSection.isNotEmpty) {

        final List<int> invoiceLineList = splitSection
            .map((line) => int.parse(line.salesInvoiceLineId.toString()))
            .toList();

        splitRequest.add({
          "invoiceLineList": invoiceLineList,
          "salesInvoiceId": int.parse(currentOrder.salesInvoiceId.toString()),
          "companyId": uProviderForRequest.userData.companyid,
        });
      }
    }

    changeLoaderOnSplitOrder(status: true);
    changeLoaderMessageOnSplitScreen("Splitting invoice");

    try {
      if (!currentContext.mounted) return Response('', 400);
      final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
      final Response res = await _provider.post(
          '/SalesInvoiceAPI/SaveSalesInvoiceSplit', jsonEncode(splitRequest),
          headers: {
            'Content-Type': 'application/json',
            'Accept': '*/*',
            'Authorization':
                'Bearer ${uProvider.userData.token}',
            'userid': uProvider.userData.userId.toString(),
          },) as Response;

      if (res.statusCode == 200) {

        await OrdersDao()
            .deleteSingleOrder(currentOrder.salesInvoiceId.toString());

        final List<Orders> splitOrders = ordersFromJson(res.body);

        for (Orders order in splitOrders) {
          if (!currentContext.mounted) return Response("Context not mounted", 400);
          await OrdersDao().insertOrUpdateForFetching(order, currentContext);

          if (order.salesInvoiceLines != null) {
            for (OrderLine line in order.salesInvoiceLines!) {
              await OrderLineDao().insertOrUpdateForFetching(line);

              if (line.addOn != null && line.addOn!.isNotEmpty) {
                for (PosAddOns addon in line.addOn!) {
                  await PosAddOnsDao().insertOrUpdateForFetching(addon);
                }
              }
            }
          }
        }
        log("Split orders inserted successfully");

        changeLoaderMessageOnSplitScreen("");
        changeLoaderOnSplitOrder(status: false);
        NavigationService().pop();
        return res;
      }

      throw Exception('Failed to split bill');
    } catch (e) {
      changeLoaderMessageOnSplitScreen("");
      changeLoaderOnSplitOrder(status: false);
      return Response('', 400);
    }
  }

  void changeLoaderOnSplitOrder({bool? status = false}) {
    isSplitApiLoading = status!;
    notifyListeners();
  }

  void changeLoaderMessageOnSplitScreen(String str) {
    loaderMessageOnSplitScreen = str;
    notifyListeners();
  }

  @override
  void disposeValues() {
    isSplitApiLoading = false;

  }
}
