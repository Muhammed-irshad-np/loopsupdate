import 'dart:convert';
import 'dart:developer';

import 'package:collection/collection.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine, Orders, PosAddOns, ordersFromJsonWithData;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:f2cflutter/shared/services/navigation_service.dart';

class MergeBillProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  List<Orders> dineIn = [];
  List<Orders> takeAway = [];
  List<Orders> delivery = [];
  Orders? initialOrder;
  List<Orders> selectedOrders = [];
  List<Orders> completeOrders = [];
  List<OrderLine> lines = [];
  List<Orders> totalOrders = [];
  bool isMergeApiLoading = false;
  List<Orders> mergedOrderNos = [];
  String loaderMessageOnMergeScreen = "";
  double finalAmount = 0;
  double finalTaxAmount = 0;
  double finalNetAmount = 0;

  void setTypes(List<Orders> totalOrders, Orders orderPassed) {
    dineIn = [];
    takeAway = [];
    delivery = [];
    lines = [];
    selectedOrders = [];

    for (Orders order in totalOrders) {
      if (order.invoiceTypeId.toString() == "10") {
        dineIn.add(order);
      } else if (order.invoiceTypeId.toString() == "20") {
        takeAway.add(order);
      } else if (order.invoiceTypeId.toString() == "30") {
        delivery.add(order);
      }

      if (order.invoiceNo == orderPassed.invoiceNo) {
        selectedOrders = [];
        initialOrder = order;
        selectedOrders.add(order);

        setLines(selectedOrders);
      }
    }

    completeOrders = [...totalOrders];
    notifyListeners();
  }

  bool activeOrNot(Orders currentOrder) {
    final bool exists = selectedOrders
        .any((element) => element.invoiceNo == currentOrder.invoiceNo);
    return exists;
  }

  Future<void> addToSelected(Orders currentOrder) async {
    currentOrder.selectedOrder = !currentOrder.selectedOrder;

    if (currentOrder.selectedOrder == true) {
      selectedOrders.add(currentOrder);
      for (var j = 0; j < selectedOrders.length; j++) {
        selectedOrders[j].salesInvoiceLines = await OrderLineDao()
            .queryOrderRows(selectedOrders[j].salesInvoiceId?.toString() ?? '');
        for (var k = 0; k < selectedOrders[j].salesInvoiceLines!.length; k++) {
          selectedOrders[j].salesInvoiceLines![k].addOn = await PosAddOnsDao()
              .queryAllRowsByOrderLine(selectedOrders[j].salesInvoiceId,
                  selectedOrders[j].salesInvoiceLines![k].id,);
        }
      }
    } else {

      selectedOrders.remove(currentOrder);
      selectedOrders.removeAt(0);
      initialOrder!.salesInvoiceLines =
          await OrderLineDao().queryOrderRows(initialOrder!.salesInvoiceId?.toString() ?? '');

      for (var j = 0; j < initialOrder!.salesInvoiceLines!.length; j++) {
        initialOrder!.salesInvoiceLines![j].addOn = await PosAddOnsDao()
            .queryAllRowsByOrderLine(initialOrder!.salesInvoiceId,
                initialOrder!.salesInvoiceLines![j].id,);
      }
      selectedOrders.insert(0, initialOrder!);

    }
    for (Orders order in selectedOrders) {
      for (OrderLine line in order.salesInvoiceLines!) {
        final List<PosAddOns> adds = [];

        for (PosAddOns addOns in line.addOn!) {
          final bool exists = adds.any((element) => element.ids == addOns.ids);
          if (!exists && addOns.ids != null) {
            adds.add(addOns);
          }
        }
        line.addOn = adds;
      }
    }

    setLines(selectedOrders);

    notifyListeners();
  }

  Future<void> setLines(List<Orders> passedOrders) async {
    lines = [];
    for (OrderLine line in passedOrders.first.salesInvoiceLines!) {
      lines.add(line);
    }
    final List<Orders> temp = [...passedOrders];
    temp.removeAt(0); //-->segregate orders other than initial order to a list
    for (Orders order in temp) {
      order.salesInvoiceLines =
          await OrderLineDao().queryOrderRows(order.salesInvoiceId?.toString() ?? '');

      for (var j = 0; j < order.salesInvoiceLines!.length; j++) {
        order.salesInvoiceLines![j].addOn = await PosAddOnsDao()
            .queryAllRowsByOrderLine(
                order.salesInvoiceId, order.salesInvoiceLines![j].id,);

        final List<PosAddOns> adds = [];

        for (PosAddOns addOns in order.salesInvoiceLines![j].addOn!) {
          final bool exists = adds.any((element) => element.ids == addOns.ids);
          if (!exists && addOns.ids != null) {
            adds.add(addOns);
          }
        }
        order.salesInvoiceLines![j].addOn = adds;

      }
    }
    findMatchedLines(temp);
    notifyListeners();
  }

  void findMatchedLines(List<Orders> selectedArrays) {
    for (Orders corder in selectedArrays) {
      final List<OrderLine> corderLines = corder.salesInvoiceLines!;
      for (OrderLine childLine in corderLines) {
        final List<OrderLine> productIdMatchingLines =
            lines.where((x) => x.code == childLine.code).toList();

        if (productIdMatchingLines.isEmpty) {
          final List<PosAddOns> addonList = [];
          for (PosAddOns addOns in childLine.addOn!) {
            if (addonList.isEmpty) {
              addonList.add(addOns);
            } else {
              final bool exists =
                  addonList.any((element) => element.ids == addOns.ids);
              if (!exists && addOns.ids != null) {
                addonList.add(addOns);
              }
            }
          }
          childLine.addOn = addonList;
          lines.add(childLine);
        } else {

          if (childLine.addOn!.isEmpty) {
            productIdMatchingLines[0].qty = generateDoublePrecised(
                    double.parse(
                            productIdMatchingLines[0].qty?.toString() ?? "0",) +
                        double.parse(childLine.qty?.toString() ?? "0"),
                    decimalPoints,)
                .toString();
          } else if ((childLine.addOn!.length == 1) &&
              (((childLine.addOn![0].productName?.contains("dummy") ?? false) as bool) ||
                  ((childLine.addOn![0].productName?.contains("test") ?? false) as bool))) {
            if (childLine.remarks == null) {
              final List<OrderLine> x = productIdMatchingLines
                  .where((element) => element.remarks == null)
                  .toList();
              final OrderLine? matched = x.firstWhereOrNull((element) =>
                  (((element.addOn![0].productName?.contains("test") ?? false) as bool) ||
                      ((element.addOn![0].productName?.contains("dummy") ?? false) as bool)),);

              if (matched != null) {
                matched.qty = generateDoublePrecised(
                        (double.parse(matched.qty?.toString() ?? "0") +
                            double.parse(childLine.qty?.toString() ?? "0")),
                        decimalPoints,)
                    .round()
                    .toString(); // Convert to int by rounding
              } else {
                lines.add(childLine);
              }
            } else {
              final List<OrderLine> x = productIdMatchingLines
                  .where((element) => element.remarks != null)
                  .toList();

              final OrderLine matched = x.firstWhere(
                  (element) =>
                      (element.remarks == childLine.remarks) &&
                      (((element.addOn![0].productName?.contains("test") ?? false) as bool) ||
                          ((element.addOn![0].productName?.contains("dummy") ?? false) as bool)),
                  orElse: () => OrderLine(),);

              if (matched.qty != null && childLine.qty != null) {
                matched.qty = generateDoublePrecised(
                        (double.parse(matched.qty!.toString()) +
                            double.parse(childLine.qty!.toString())),
                        decimalPoints,)
                    .round()
                    .toString(); // Convert to int by rounding
              } else {
                lines.add(childLine);
              }
            }
          } else {

            final List<String> childAddOns = [];

            for (final element in childLine.addOn!) {
              childAddOns.add(element.productCode ?? "");
            }

            int check = 0;
            for (var parentLine in productIdMatchingLines) {
              final List<String> parentAddOns = [];

              if ((parentLine.remarks == null) && childLine.remarks == null) {
                final bool containsTest = (parentLine.addOn![0].productName?.contains("test") ?? false) as bool;
                final bool containsDummy = (parentLine.addOn![0].productName?.contains("dummy") ?? false) as bool;
                if (!containsTest || !containsDummy) {
                  for (final element in parentLine.addOn!) {
                    parentAddOns.add(element.productCode.toString());
                  }
                }
              } else if (childLine.remarks != null) {
                if (parentLine.remarks != null) {
                  final bool containsTest = (parentLine.addOn![0].productName?.contains("test") ?? false) as bool;
                  final bool containsDummy = (parentLine.addOn![0].productName?.contains("dummy") ?? false) as bool;
                  if (!containsTest || !containsDummy) {
                    for (var addOn in parentLine.addOn!) {
                      parentAddOns.add(addOn.productCode.toString());
                    }
                  }
                }

              }

              final condition1 =
                  parentAddOns.toSet().difference(childAddOns.toSet()).isEmpty;
              final condition2 = parentAddOns.length == childAddOns.length;
              final isEqual = condition1 && condition2;
              if (isEqual) {
                check = 1;
                parentLine.qty = generateDoublePrecised(
                        (double.parse(parentLine.qty?.toString() ?? "0") +
                            double.parse(childLine.qty?.toString() ?? "0")),
                        decimalPoints,)
                    .round()
                    .toString(); // Convert to int by rounding
              }
            }

            if (check == 0) {
              lines.add(childLine);
            }
          }
        }
      }
    }
  }

  String calculateTotal(BuildContext context) {
    double total = 0;
    for (OrderLine line in lines) {
      final product = Provider.of<ProductsProvider>(context, listen: false)
          .productsFromServer
          .firstWhere(
            (p) => p.productId.toString() == line.productId,
          );
      final taxperc1 = product.taxRate.toString();
      line.salesInvoiceId = null;
      line.salesInvoiceLineId = null;
      line.unPostedUserID = taxperc1.toString();
      double addonAmt = 0;
      if (line.addOn!.isNotEmpty) {
        for (PosAddOns addons in line.addOn!) {
          addons.ids = null;
          addons.invoiceNo = "";
          addonAmt += double.parse(addons.amount?.toString() ?? '0');
        }
      }

      final amt = (double.parse(line.qty?.toString() ?? '1') *
          (double.parse(line.rate?.toString() ?? '0') + addonAmt));
      line.amount =
          generateDoublePrecised(amt, decimalPoints).round().toString();
      line.taxAmount = generateDoublePrecised(
          amt * (int.parse(line.unPostedUserID ?? "0") / 100), decimalPoints,);
      line.netAmount = generateDoublePrecised(
          (amt * (int.parse(line.unPostedUserID ?? "0") / 100)) + (amt),
          decimalPoints,);

      total += double.parse(line.netAmount?.toString() ?? "1");
    }
    return generateDoublePrecised(total, decimalPoints).toString();
  }

  void calculateFinalAmount() {
    finalAmount = 0;
    finalTaxAmount = 0;
    finalNetAmount = 0;
    for (OrderLine line in lines) {
      finalAmount += double.parse(line.amount?.toString() ?? "0");
      finalTaxAmount += double.parse(line.taxAmount?.toString() ?? "0");
      finalNetAmount += double.parse(line.netAmount?.toString() ?? "0");
    }
    finalAmount = generateDoublePrecised(finalAmount, decimalPoints);
    finalTaxAmount = generateDoublePrecised(finalTaxAmount, decimalPoints);
    finalNetAmount = generateDoublePrecised(finalNetAmount, decimalPoints);
  }

  void changeLoaderOnMergeOrder({bool? status = false}) {
    isMergeApiLoading = status!;
    notifyListeners();
  }

  Future<void> saveMergedOrder(BuildContext context) async {
    final currentContext = context;
    calculateFinalAmount();
    if (selectedOrders.length == 1) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Merge more than 1 order to continue!',
          duration: const Duration(seconds: 2),);
      return;
    }

    try {
      changeLoaderOnMergeOrder(status: true);
      changeLoaderMessageOnMergeScreen("Merging invoices");

      final Map<String, dynamic> mergeRequest = {
        "invoiceList": selectedOrders
            .map((order) => int.parse(order.salesInvoiceId.toString()))
            .toList(),
        "salesInvoiceId": int.parse(initialOrder!.salesInvoiceId.toString()),
        "companyId":
            Provider.of<UserProvider>(currentContext, listen: false).userData.companyid,
      };

      final http.Response resp = await saveMergedOrderlines(mergeRequest, currentContext);

      if (resp.statusCode == 200) {

        for (Orders order in selectedOrders) {
          await OrdersDao().deleteSingleOrder(order.salesInvoiceId.toString());
        }

        final List<Orders> mergedOrders = ordersFromJsonWithData(resp.body);

        for (Orders order in mergedOrders) {
          if (!currentContext.mounted) return;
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
        log("Merged orders processed successfully");
        if (!currentContext.mounted) return;

        await Provider.of<PaymentProvider>(currentContext, listen: false)
            .refreshOrders();

        changeLoaderMessageOnMergeScreen("");
        changeLoaderOnMergeOrder(status: false);

        NavigationService().pop();

        NavigationService().pop();
      } else {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Try again',
            duration: const Duration(seconds: 2),);
        NavigationService().pop();
      }
    } catch (e) {
      changeLoaderOnMergeOrder(status: false);
      changeLoaderMessageOnMergeScreen("");
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Try again',
          duration: const Duration(seconds: 2),);
    }

    changeLoaderOnMergeOrder(status: false);
  }

  Future<http.Response> saveMergedOrderlines(
      Map<String, dynamic> mergeRequest, BuildContext context,) async {
    final http.Response res = await _provider.post(
        '/SalesInvoiceAPI/SaveSalesInvoiceMerge', jsonEncode(mergeRequest),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization':
              'Bearer ${Provider.of<UserProvider>(context, listen: false).userData.token}',
          'userid': Provider.of<UserProvider>(context, listen: false)
              .userData
              .userId
              .toString(),
        },) as http.Response;

    if (res.statusCode == 200) {
      return res;
    }

    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Contact Administration',
      duration: const Duration(seconds: 2),);

    return http.Response('', 400);
  }

  void changeLoaderMessageOnMergeScreen(String str) {
    loaderMessageOnMergeScreen = str;
    notifyListeners();
  }

  @override
  void disposeValues() {
    isMergeApiLoading = false;
    mergedOrderNos = [];

  }
}
