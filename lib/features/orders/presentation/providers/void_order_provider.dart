
import 'dart:convert';
import 'dart:developer';

import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/credit_note/credit_note.dart' show CreditNoteProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;

import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';

import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';

class VoidOrderProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  bool lineValue = false;
  Orders? order;
  List<OrderLine> orderLines = [];
  bool globalCheck = false;
  bool checkValue = false;
  String loaderMessageOnVoidScreen = "";

  void setGlobalCheck(List<OrderLine> passedLines) {

    checkValue = !checkValue;
    globalCheck = !globalCheck;
    if (globalCheck) {
      for (var i = 0; i < passedLines.length; i++) {
        passedLines[i].voidQuantity = passedLines[i].qty?.toString();
        passedLines[i].selectedLine = true;
      }
      changeCheckValue(true);
      changeGlobalCheckValue(true);
    } else {
      for (var i = 0; i < passedLines.length; i++) {
        passedLines[i].voidQuantity = passedLines[i].qty?.toString();
        passedLines[i].selectedLine = false;
      }
      changeCheckValue(false);
      changeGlobalCheckValue(false);
    }
    notifyListeners();
  }

  void checkForCheckValue(List<OrderLine> passedLines) {
    final bool matchedOrNot = passedLines
        .any((element) => element.qty?.toString() != element.voidQuantity);
    if (!matchedOrNot) {
      changeCheckValue(true);
      changeGlobalCheckValue(true);
    } else {
      changeCheckValue(false);
      changeGlobalCheckValue(false);
    }
  }

  void changeCheckValue(bool val) {
    checkValue =
        val; //variable to check/uncheckk cancel order or cancel invoice
    notifyListeners();
  }

  void changeGlobalCheckValue(bool val) {
    globalCheck = val; //variable to check/uncheckk top header checkbox
    notifyListeners();
  }

  void setAllCheckboxForLine(List<OrderLine> passedLines,
      {bool select = false, bool globalCheck = false,}) {
    globalCheck = globalCheck;
    for (var i = 0; i < passedLines.length; i++) {
      passedLines[i].voidQuantity = passedLines[i].qty?.toString();
      passedLines[i].selectedLine = select ? true : false;
    }
    notifyListeners();
  }

  void setSelectedLine(OrderLine passedLine, List<OrderLine> passedLines) {
    passedLine.selectedLine = !passedLine.selectedLine;
    final bool isExists =
        passedLines.any((OrderLine element) => element.selectedLine == false);
    if (isExists) {
      checkValue = false;
      globalCheck = false;
    } else {
      final bool isExists = passedLines
          .every((OrderLine element) => element.selectedLine == true);
      final bool quantityCheck = passedLines.every((OrderLine element) =>
          element.qty?.toString() == element.voidQuantity,);
      if (isExists && quantityCheck) {
        changeGlobalCheckValue(true);
        checkValue = true;
      }
    }

    notifyListeners();
  }

  Future<Response> saveVoidOrder(BuildContext context,
      {required Orders order,
      bool fromPayment = false,
      bool isCancelledOrder = false,}) async {
    final currentContext = context;
    changeLoaderMessageOnVoidScreen("Processing...");
    final uProvider = currentContext.read<UserProvider>().userData;
    final uProvider1 = currentContext.read<UserProvider>().companyDetails;
    List<OrderLine> filteredLines = [];

    if (order.salesInvoiceLines!.isNotEmpty) {
      filteredLines = order.salesInvoiceLines!
          .where((line) => line.selectedLine == true)
          .toList();
    }

    final List<Map<String, dynamic>> voidLineModels = filteredLines.map((line) {
      return {
        "id": 0,
        "voidSalesId": 0,
        "salesInvoiceId": int.tryParse(order.salesInvoiceId.toString()),
        "salesinvoicelineId": int.tryParse(line.salesInvoiceLineId.toString()),
        "companyId": uProvider1.companyId,
        "voidNo": "0",
        "amount":
            int.parse(double.parse(order.amount.toString()).toStringAsFixed(0)),
        "qty": double.parse(line.voidQuantity.toString()),
        "isDamage": line.damage == "1", // true if damage is selected
        "reason": order.reason,
        "createdby": uProvider.userId,
      };
    }).toList();

    final Map<String, dynamic> requestBody = {
      "voidSalesId": 0,
      "salesInvoiceId": int.tryParse(order.salesInvoiceId.toString()),
      "companyId": uProvider1.companyId,
      "voidNo": "0",
      "amount":
          int.parse(double.parse(order.amount.toString()).toStringAsFixed(0)),
      "reason": order.reason,
      "createdby": uProvider.userId,
      "voidLineModels": voidLineModels,
    };

    try {
      final Response res = await _provider.post(
        '/SalesInvoiceAPI/SaveVoid',
        jsonEncode(requestBody),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization': 'Bearer ${uProvider.token}',
          'userid': '${uProvider.userId}',
        },
      ) as Response;

      if (res.statusCode == 200) {

        final Orders updatedOrder = Orders.fromMapFromServer(jsonDecode(res.body) as Map<String, dynamic>);

        await OrdersDao().deleteSingleOrder(updatedOrder.salesInvoiceId);
        await OrderLineDao()
            .deleteCompleteRowsbyOrderId(updatedOrder.salesInvoiceId);
        await PosAddOnsDao()
            .deleteCompletePosRowsbyOrderId(updatedOrder.salesInvoiceId);
        if (updatedOrder.salesInvoiceId != null) {
          if (!currentContext.mounted) return Response("Context not mounted", 400);
          OrdersDao().insertOrUpdateForFetching(updatedOrder, currentContext);
        }

        if (updatedOrder.salesInvoiceLines != null) {
          for (var line in updatedOrder.salesInvoiceLines!) {
            await OrderLineDao().insertOrUpdateForFetching(line);

            if (line.addOn != null && line.addOn!.isNotEmpty) {
              for (var addon in line.addOn!) {
                await PosAddOnsDao().insertOrUpdateForFetching(addon);
              }
            }
          }
        }

        if (fromPayment) {
          if (!currentContext.mounted) return Response("Context not mounted", 400);
          await currentContext.read<CreditNoteProvider>().printOrder(currentContext, order,
              returnedOrder: updatedOrder,
              fromReturned: false,
              isCancelledOrderFromPopup: isCancelledOrder,
              fromPayment: true,);
        } else {
          if (!currentContext.mounted) return Response("Context not mounted", 400);
          await currentContext.read<ProductsProvider>().kotPrintWithoutStatus(
              currentContext, order,
              fromVoid: true,
              fromPopUp: true,
              isCancelledOrderFromPopup: isCancelledOrder,);
        }

        changeLoaderMessageOnVoidScreen("..");
        return res;
      }

      changeLoaderMessageOnVoidScreen("");
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Something Went Wrong, Try Again',
        duration: const Duration(seconds: 2),);
      return Response('', 400);
    } catch (e) {
      log('Error saving void order: $e');
      changeLoaderMessageOnVoidScreen("");
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Error: ${e.toString()}',
        duration: const Duration(seconds: 2),);
      return Response('', 500);
    }
  }

  void changeLoaderMessageOnVoidScreen(String str) {
    loaderMessageOnVoidScreen = str;
    notifyListeners();
  }

  @override
  void disposeValues() {
    globalCheck = false;
  }
}
