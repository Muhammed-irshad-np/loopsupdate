import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/status_codes.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney, formatNum, numInWords;
import 'package:f2cflutter/features/auth/data/models/company_model.dart';
import 'package:f2cflutter/features/auth/data/models/devices_model.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/auth/auth.dart' show UserModel;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:f2cflutter/shared/services/navigation_service.dart';
import 'package:intl/intl.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show Orders, ordersFromJsonWithData;
import 'package:f2cflutter/features/products/data/models/category_model.dart' show Categories, SubCategoryItemsBasedOnCategory;
import 'package:f2cflutter/features/products/data/models/pos_enabled_products_model.dart' show Products, posEnabledProductsFromJson;
import 'package:f2cflutter/features/tables/data/models/tables_model.dart' show TableModel;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart' hide Image;
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:collection/collection.dart';

import 'package:f2cflutter/core/utils/random_number.dart';

class ProductsProvider extends DisposableProvider {
  final ApiService _provider = ApiService();
  List<TableModel> tablesFromServer = [];
  List<TableModel> floorsFromServer = [];
  List<Products> productsFromServer = [];
  List<Products> fav = [];
  List<Products> productsFromServerjson = [];
  List<Products> products = [];
  List<SubCategoryItemsBasedOnCategory> filteredProducts = [];
  List<Categories> categories = [];
  String? selectedTable;
  Orders? gorder;
  double? totalnet = 0, totalamt = 0, totalqty = 0, totaltax = 0;
  int quantity = 1;
  DateFormat formatType = DateFormat('dd/MM/yyyy');
  bool completeAndUpdateLoader = false;
  String message = "";
  String statusButton = "Check Status";
  String loaderMessageOnOrderScreen = "";
  List<DeviceStatus> deviceList = [];
  List<String> deviceIds = [];
  List<String> deviceKotIds = [];
  List<String> deviceBillIds = [];
  List<OrderLine> orderLinesUnique = [];
  List<OrderLine> orderLines = [];
  int syncVersion = 0;

  void incrementSyncVersion() {
    syncVersion++;
    notifyListeners();
  }

  Future<void> fetchProductsFromServer(BuildContext context) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final String companyId = uProvider.userData.companyid.toString();
    final token = uProvider.userData.token;
    final userId = uProvider.userData.userId.toString();
    final http.Response response = await _provider
        .get('/ProductAPI/getPOSProducts?companyId=$companyId', headers: {
      'accept': '*/*',
      'Authorization': 'Bearer $token',
      'userid': userId,
    },) as http.Response;

    if (response.statusCode == 200) {
      productsFromServerjson = posEnabledProductsFromJson(response.body);
      productsFromServer = productsFromServerjson;
      fav = productsFromServerjson
          .where((product) => product.isFav == true)
          .toList();
      notifyListeners();
    }
  }
  Future<void> fetchAndStoreProductsToDao() async {
    debugPrint(
        "PRODUCT SYNC: Storing ${productsFromServer.length} products to DAO",);
    for (Products data in productsFromServer) {
      await ProductsDao().insertOrUpdateForFetching(data);
    }
    await refreshProductsAndCategories();
    debugPrint(
        "PRODUCT SYNC: Finished storing products to DAO and refreshed local state",);
  }
  Future<List<Products>> fetchProductsFromDb() async {
    final response = await ProductsDao().queryAllRows();
    if (response.isNotEmpty) {
      products = response;
      notifyListeners();
      return products;
    } else {
      return [];
    }
  }

  /// Get all products from database
  Future<List<Products>> getAllProducts() async {
    return fetchProductsFromDb();
  }

  /// Delete all product tables from database
  Future<void> deleteAllProductTables() async {
    try {
      await ProductsDao().deleteAllTables();
      await ProductsDao().deleteTable();
    } catch (e) {
      log('Error deleting all product tables: $e');
      rethrow;
    }
  }

  Future<List<Categories>> fetchCategories() async {
    final response = await ProductsDao().queryAllCategories();
    if (response.isNotEmpty) {
      categories.clear();
      for (var e in response) {
        final prodList = await ProductsDao().queryCategoryWiseSubCategories(
            categoryName: e.categoryName, subCategoryName: "All",);

        categories.add(Categories(
            categoryName: e.categoryName,
            categoryId: e.categoryId.toString(),
            count: prodList.length,),);
      }

      categories.insert(
          0, Categories(categoryId: CategoryIds.category0, categoryName: "Frequent", count: 0),);
      categories.insert(
          1,
          Categories(
              categoryId: CategoryIds.category1, categoryName: "Today's special", count: 0,),);

      return categories;
    } else {
      return [];
    }
  }

  Future<List<Products>> fetchSubCategories(context, String category) async {
    if (category == CategoryIds.category1) {
      notifyListeners();
      return fav;
    }
    final response = await ProductsDao().querySubCategories(category);
    if (response.isNotEmpty) {
      notifyListeners();
      return response;
    } else {
      return [];
    }
  }

  Future<List<Products>> fetchCategoryWiseSubCategories(
      context, String category, String subCategory,) async {
    if (category == "Today's special") {
      notifyListeners();
      return fav;
    }
    final response = await ProductsDao().queryCategoryWiseSubCategories(
        categoryName: category, subCategoryName: subCategory,);
    if (response.isNotEmpty) {
      notifyListeners();
      log("fetchCategoryWiseSubCategories");
      log(response.toString());
      return response;
    } else {
      return [];
    }
  }

  void changeQuantity(int qty) {
    quantity = qty;
    notifyListeners();
  }

  Future<void> kotPrintFromPopup(BuildContext context, Orders finalOrder) async {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final List<String> str = [];
    for (var i = 0; i < uProvider.filterdDevices.length; i++) {
      try {
        final bool deviceExists = deviceBillIds
            .contains(uProvider.filterdDevices[i].devicesId.toString());

        if (!deviceExists) {
          str.insert(0, uProvider.filterdDevices[i].deviceName ?? "");
          continue;
        }

        const PaperSize paper = PaperSize.mm80;
        final profile = await CapabilityProfile.load();
        final printer = NetworkPrinter(paper, profile);
        final PosPrintResult res = await printer.connect(
          uProvider.filterdDevices[i].deviceIp!,
          port: int.parse(
            uProvider.filterdDevices[i].devicePort!,
          ),
        );

        if (res == PosPrintResult.success) {
          await printKOT(printer, finalOrder,
              preference: (uProvider.filterdDevices[i].printPreference as String?) ?? "1",
              companyID: uProvider.userData.companyid.toString(),
              company: uProvider.selectedCompany,
              userName: uProvider.user.firstName,
              fromVoid: false,
              fromReprintKotPopUp: true,
              fromPopUp: true,);

          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          printer.disconnect();
        }
      } catch (e) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: "Printer Connection Failed",
            duration: const Duration(seconds: 2),);
      }
    }
    if (str.isNotEmpty) {
      final String resp = str.join(",");
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Not connected devices : $resp",
          duration: const Duration(seconds: 3),);
    }
  }

  Future<void> kotPrintWithoutStatus(BuildContext context, Orders finalOrder1,
      {      bool fromPopUp = false,
      bool fromVoid = false,
      bool isCancelledOrderFromPopup = false,}) async {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final pProvider = Provider.of<ProductsProvider>(context, listen: false);
    final List<String> str = [];
    final Orders finalOrder = finalOrder1;
    final List<OrderLine> olist = [];

    if (finalOrder1.salesInvoiceLines!.isNotEmpty) {
      for (OrderLine line in finalOrder1.salesInvoiceLines!) {
        if (line.salesInvoiceLineId == null && fromPopUp == false) {
          olist.add(line);
        }
      }
    }

    if (fromPopUp == false) {
      finalOrder.salesInvoiceLines = olist;
    }

    final List<List<OrderLine>> seperatedLines = finalOrder.salesInvoiceLines!
        .groupListsBy((line) => line.deviceId)
        .values
        .toList();
    var z = 0;
    for (var i = 0; i < uProvider.filterdKOTDevices.length; i++) {
      try {
        final bool deviceExists = pProvider.deviceKotIds
            .contains(uProvider.filterdKOTDevices[i].devicesId.toString());

        if (!deviceExists) {
          str.insert(
            0,
            uProvider.filterdKOTDevices[i].deviceName ?? "",
          );

          continue;
        }

        const PaperSize paper = PaperSize.mm80;
        final profile = await CapabilityProfile.load();
        final printer = NetworkPrinter(paper, profile);
        final PosPrintResult res = await printer.connect(
          uProvider.filterdKOTDevices[i].deviceIp!,
          port: int.parse(
            uProvider.filterdKOTDevices[i].devicePort!,
          ),
        );

        if (res == PosPrintResult.success) {
          if (z == 0) {
            z = 1;
          }
          for (var j = 0; j < seperatedLines.length; j++) {
            var checkprint = 0;
            if (uProvider.filterdKOTDevices[i].devicesId.toString() ==
                seperatedLines[j].first.deviceId) {
              final forder = finalOrder;
              forder.salesInvoiceLines = seperatedLines[j];

              await printKOT(printer, forder,
                  preference:
                      (uProvider.filterdKOTDevices[i].printPreference as String?) ?? "1",
                  companyID: uProvider.userData.companyid.toString(),
                  company: uProvider.selectedCompany,
                  fromVoid: fromVoid,
                  fromPopUp: fromPopUp,
                  userName: uProvider.user.firstName,
                  isCancelledOrderFromPopup: isCancelledOrderFromPopup,);
              checkprint = 1;
            } else if (seperatedLines[j].first.deviceId == null && z == 1) {
              z = 2;
              final forder = finalOrder;
              forder.salesInvoiceLines = seperatedLines[j];

              await printKOT(printer, forder,
                  preference:
                      (uProvider.filterdKOTDevices[i].printPreference as String?) ?? "1",
                  companyID: uProvider.userData.companyid.toString(),
                  company: uProvider.selectedCompany,
                  fromVoid: fromVoid,
                  fromPopUp: fromPopUp,
                  userName: uProvider.user.firstName,
                  isCancelledOrderFromPopup: isCancelledOrderFromPopup,);
              checkprint = 1;
            }
            if (checkprint == 1) {
              break;
            }
          }
          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          printer.disconnect();
        } else {
          pProvider.deviceKotIds.every((element) {
            if (element ==
                uProvider.filterdKOTDevices[i].devicesId.toString()) {
              pProvider.deviceKotIds.remove(element);
            }
            return true;
          });
          pProvider.deviceList.every((element) {
            if (element.id ==
                uProvider.filterdKOTDevices[i].devicesId.toString()) {
              element.status = false;
              element.time = uProvider.timeString;
            }
            return true;
          });
        }
        SnackbarService.rawSnackbar(
            backgroundColor:
                res.msg.contains("Success") ? Colors.green : Colors.red,
            message: res.msg,
            duration: const Duration(seconds: 3),);
      } catch (e) {
        debugPrint("entered catch statement");
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: "Printer Connection Failed",
            duration: const Duration(seconds: 2),);
      }
    }
    log("check str is empty or not${str.isNotEmpty}");
    if (str.isNotEmpty) {
      final String resp = str.join(",");
      if (!fromVoid) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: "Not connected devices : $resp",
            duration: const Duration(seconds: 3),);
      } else {
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Not connected devices : $resp",
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  Future<void> receiptPrintWithoutStatus(BuildContext context, Orders finalOrder,
      {String? taxAmount = "0.0",
      String? taxableAmt = "0.0",
      String? netAmount = "0.0",
      bool viewMode = false,
      bool isCreditNote = false,
      bool omitOptions = true,}) async {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final pProvider = Provider.of<ProductsProvider>(context, listen: false);
    final user = uProvider.userData;
    final List<String> str = [];
    final String companyId = user.companyid.toString();
    try {
      const PaperSize paper = PaperSize.mm80;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);
      for (var i = 0; i < uProvider.filterdDevices.length; i++) {
        final bool deviceExists = pProvider.deviceBillIds
            .contains(uProvider.filterdDevices[i].devicesId.toString());

        if (!deviceExists) {
          str.insert(0, uProvider.filterdDevices[i].deviceName ?? "");
          continue;
        }
        final PosPrintResult res = await printer.connect(
          uProvider.filterdDevices[i].deviceIp!,
          port: int.parse(
            uProvider.filterdDevices[i].devicePort!,
          ),
        );

        if (res == PosPrintResult.success) {
          try {
            if (!context.mounted) return;
            await printFinalReceipt(printer, finalOrder, companyId, context,
                taxAmount: taxAmount,
                taxableAmt: taxableAmt,
                netAmount: netAmount,
                viewMode: viewMode,
                isCreditNote: isCreditNote,
                omitOptions: omitOptions,
                company: uProvider.selectedCompany,
                preference: (uProvider.filterdDevices[i].printPreference as String?) ?? "1",);
            if (Platform.isWindows) {
              await Future<void>.delayed(const Duration(milliseconds: 100));
            }
            printer.disconnect();
          } catch (e) {
            log('Error in printer operation: $e');
            SnackbarService.rawSnackbar(
              backgroundColor: Colors.red,
              message: 'Printer error. Please check your printer connection.',
              duration: const Duration(seconds: 2),
            );
            printer.disconnect();
            NavigationService().pop();
          }
        }
        SnackbarService.rawSnackbar(
            backgroundColor:
                res.msg.contains("Success") ? Colors.green : Colors.red,
            message: res.msg,
            duration: const Duration(seconds: 2),);
      }
    } catch (e) {
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: "Printer Connection Failed",
        duration: const Duration(seconds: 2),);
    }
    if (str.isNotEmpty) {
      final String resp = str.join(",");
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Not connected devices : $resp",
          duration: const Duration(seconds: 3),);
    }
  }

  Future<void> receiptPrint(BuildContext context, Orders finalOrder,
      {bool fromComplete = false,}) async {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final pProvider = Provider.of<ProductsProvider>(context, listen: false);
    final user = uProvider.userData;
    final String companyId = user.companyid.toString();
    final String userId = user.userId.toString();
    final List<String> str = [];

    final body = {
      "id": 0,
      "salesInvoiceId": int.parse(finalOrder.salesInvoiceId ?? "0"),
      "companyId": int.parse(companyId),
      "status": 3, // Status 3 for completed orders
      "userId": int.parse(userId),
      "value1": "0",
      "value2": "0",
      "value3": "0",
      "value4": "0",
      "value5": "",
      "value6": "",
      "value7": "",
      "value8": "0",
      "value9": "",
      "value10": "",
      "value11": "0",
      "value12": "",
      "value13": "",
      "value14": "",
      "value15": "",
      "value16": "",
    };

    final res2 = await _provider
        .post('/SalesInvoiceAPI/UpdateStatus', jsonEncode(body), headers: {
      'Content-Type': 'application/json',
      'Accept': '*/*',
      'Authorization': 'Bearer ${uProvider.userData.token}',
      'userid': '${uProvider.userData.userId}',
    },);

    if (res2.statusCode == 200) {
      final List<Orders> orders = ordersFromJsonWithData(res2.body as String);
      final Orders? firstOrder = orders.isNotEmpty ? orders[0] : null;

      if (firstOrder != null) {
        await OrdersDao().updateStatus(firstOrder.invoiceNo?.toString() ?? '', firstOrder.vflag?.toString() ?? '');
      }

      if (firstOrder?.invoiceNo != null) {
        finalOrder.invoiceNo = firstOrder?.invoiceNo;
        finalOrder.orderCompletedDate = firstOrder?.orderCompletedDate;
        finalOrder.orderCompletedUserName = firstOrder?.orderCompletedUserName;
        await OrdersDao().updateSalesInvoiceNoAndCompletedUserDetails(
            (finalOrder.invoiceNo as String?) ?? "",
            finalOrder.orderCompletedDate ?? "",
            finalOrder.orderCompletedUserName ?? "",
            (finalOrder.invoiceNo as String?) ?? "",);
      }

      if (firstOrder?.messageId == "20") {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: firstOrder?.message as String?,
            duration: const Duration(seconds: 3),);
      } else {
        try {
          const PaperSize paper = PaperSize.mm80;
          final profile = await CapabilityProfile.load();
          final printer = NetworkPrinter(paper, profile);
          for (var i = 0; i < uProvider.filterdDevices.length; i++) {
            final bool deviceExists = pProvider.deviceIds
                .contains(uProvider.filterdDevices[i].devicesId.toString());

            if (!deviceExists) {
              str.insert(0, uProvider.filterdDevices[i].deviceName ?? "");
              continue;
            }

            final PosPrintResult res = await printer.connect(
              uProvider.filterdDevices[i].deviceIp!,
              port: int.parse(
                uProvider.filterdDevices[i].devicePort!,
              ),
            );

            if (res == PosPrintResult.success) {
              if (!context.mounted) return;
              await printFinalReceipt(
                printer,
                finalOrder,
                companyId,
                context,
                fromComplete: fromComplete,
                company: uProvider.selectedCompany,
                preference: (uProvider.filterdDevices[i].printPreference as String?) ?? "1",
              );
              if (Platform.isWindows) {
                await Future<void>.delayed(const Duration(milliseconds: 100));
              }
              printer.disconnect();
            }
          }
          if (str.isNotEmpty) {
            final String resp = str.join(",");
            SnackbarService.rawSnackbar(
                backgroundColor: Colors.red,
                message: "Not connected devices : $resp",
                duration: const Duration(seconds: 3),);
          }
        } catch (e) {
          SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: "Printer Connection Failed",
            duration: const Duration(seconds: 2),);
          uProvider.changeIndex(0);
        }
        uProvider.changeIndex(0);
      }
    }
  }

  Future<int> printKOT(NetworkPrinter printer, Orders finalOrder,
      {required String? preference,
      required CompanyDetails company,
      required String companyID,
      String? userName,
      bool? fromVoid = false,
      bool? fromPopUp = false,
      bool fromReprintKotPopUp = false,
      bool isCancelledOrderFromPopup = false,}) async {
    printer.text(
      company.companyName ?? "Montauk Boutique Cafe` & Restaurant LLC",
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text('KOT',
        styles: const PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
        linesAfter: 1,);

    if (fromReprintKotPopUp == true) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.text('Reprint',
          styles: const PosStyles(
            align: PosAlign.center,
            height: PosTextSize.size2,
            width: PosTextSize.size2,
          ),
          linesAfter: 1,);
    }
    if (fromVoid == true) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.text(
        isCancelledOrderFromPopup ? 'Cancelled Order' : 'Void Items',
        styles: const PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
      );
    }

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    fromReprintKotPopUp == true
        ? printer.row([
            PosColumn(text: finalOrder.postedUserName ?? "", width: 6),
            PosColumn(
                text: finalOrder.pOsSale!.kotNo != null
                    ? "KOT:${finalOrder.pOsSale!.kotNo! as String}"
                    : "",
                width: 6,
                styles: const PosStyles(align: PosAlign.right),),
          ])
        : printer.row([
            PosColumn(text: userName ?? "", width: 6),
            PosColumn(
                text: "  ${formatType.format(DateTime.now())}",
                width: 6,
                styles: const PosStyles(align: PosAlign.right),),
          ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    if (fromVoid == true) {
      printer.row([
        PosColumn(
            text: isCancelledOrderFromPopup
                ? 'Cancelled Order: ${finalOrder.cancelNo ?? ""}'
                : 'Void Order: ${finalOrder.pOsSale!.voidNo ?? ""}',
            width: 6,
            styles: const PosStyles(
              align: PosAlign.left,
            ),),
        PosColumn(
            text: DateFormat('hh:mm a').format(DateTime.now()),
            width: 6,
            styles: const PosStyles(align: PosAlign.right),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }

    if (fromPopUp == false) {
      printer.row([
        PosColumn(
            text: 'KOT:${finalOrder.pOsSale!.kotNo ?? ""}',
            width: 6,
            styles: const PosStyles(
              align: PosAlign.left,
            ),),
        PosColumn(
            text: DateFormat('hh:mm a').format(DateTime.now()),
            width: 6,
            styles: const PosStyles(align: PosAlign.right),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(
          text: 'Order No: ${finalOrder.invoiceNo!}',
          width: 6,
          styles: const PosStyles(
            align: PosAlign.left,
          ),),
      PosColumn(
          text: formatType.format(DateTime.parse(finalOrder.invoiceDate! as String)),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
          text: (finalOrder.invoiceTypeId == '10')
              ? 'Dine-in ${'${finalOrder.pOsSale!.paxCount!}P/T${finalOrder.tableNo}'}'
              : finalOrder.invoiceTypeId == '20'
                  ? 'Take Away'
                  : 'Delivery',
          width: 6,
          styles: const PosStyles(align: PosAlign.left),),
      PosColumn(
          text: finalOrder.orderTime,
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(text: '  Qty', width: 2),
      PosColumn(text: 'Item', width: 10),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    if (finalOrder.salesInvoiceLines != null) {
      for (var i = 0; i < finalOrder.salesInvoiceLines!.length; i++) {
        if (finalOrder.salesInvoiceLines![i].salesInvoiceLineId == null ||
            fromPopUp == true) {
          splitNames(printer,
              productName: finalOrder.salesInvoiceLines![i].productName ?? "",
              quantity: finalOrder.salesInvoiceLines![i].qty ?? "0",
              preference: preference ?? "1",
              fromKot: true,);

          if (finalOrder.salesInvoiceLines![i].customized == "1") {
            if (finalOrder.salesInvoiceLines![i].addOn != null) {
              for (var j = 0;
                  j < finalOrder.salesInvoiceLines![i].addOn!.length;
                  j++) {
                final bool containsDummy = (finalOrder.salesInvoiceLines![i].addOn![j].productName?.contains("dummy") ?? false) as bool;
                final bool containsTest = (finalOrder.salesInvoiceLines![i].addOn![j].productName?.contains("test") ?? false) as bool;
                if (!containsDummy && !containsTest) {
                  splitNames(printer,
                      productName: finalOrder
                              .salesInvoiceLines![i].addOn![j].productName as String? ??
                          "",
                      preference: preference ?? "1",
                      fromKotPos: true,);
                }
              }
            }

            if (finalOrder.salesInvoiceLines![i].remarks != null) {
              printer.row([
                PosColumn(
                  text: " ",
                  width: 2,
                ),
                PosColumn(
                  text:
                      "Preference : ${finalOrder.salesInvoiceLines![i].remarks ?? ""}",
                  width: 10,
                ),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
            }
          }
          if (fromVoid == true) {
            if (finalOrder.salesInvoiceLines![i].damage != null) {
              printer.row([
                PosColumn(
                  text: " ",
                  width: 2,
                ),
                PosColumn(
                  text:
                      " Action : ${finalOrder.salesInvoiceLines![i].damage == "1" ? "Damage" : finalOrder.salesInvoiceLines![i].damage == "0" ? "Resell" : "Not yet started"}",
                  width: 10,
                ),
              ]);
            }
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          }
          if (finalOrder.salesInvoiceLines![i].note != null) {
            splitNames(printer,
                productName: finalOrder.salesInvoiceLines![i].note ?? "",
                preference: preference ?? "1",
                fromKotPos: true,);
          }
        }
      }
    }

    if (finalOrder.notes != null &&
        finalOrder.notes != "" &&
        fromVoid == false) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      printer.hr();
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.text(
        'NOTE : ${finalOrder.notes} ',
        styles: const PosStyles(
          align: PosAlign.center,
        ),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }

    if (finalOrder.reason != null &&
        finalOrder.reason != "" &&
        fromVoid == true) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.text(
        'REASON : ${finalOrder.reason} ',
        styles: const PosStyles(
          align: PosAlign.center,
        ),
      );
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr(ch: '=', linesAfter: 1);
    if (fromReprintKotPopUp == true) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.text(
        DateFormat('dd/MM/yyyy hh:mm a').format(DateTime.now()),
        styles: const PosStyles(
          align: PosAlign.center,
        ),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.text(
        'Reprinted by ${userName ?? ""} ',
        styles: const PosStyles(
          align: PosAlign.center,
        ),
      );
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(3);
    }

    printer.feed(3);
    printer.cut();
    return 1;
  }

  void splitNames(NetworkPrinter printer,
      {String? quantity,
      String? productName,
      String? rate,
      bool fromPos = false,
      bool fromKotPos = false,
      bool fromKot = false,
      required String? preference,
      String? total,}) {
    final int fullLength = productName!.length;

    final int splittedLength = fromKot
        ? (fullLength / posLineLength).ceil()
        : fromKotPos
            ? (fullLength / kotLineLength).ceil()
            : (fullLength / normalLineLength).ceil();

    if (fromKot) {
      for (var k = 0; k < splittedLength; k++) {
        var str = "";
        if (k == 0 && splittedLength == 1) {
          str = productName;

          printer.row([
            PosColumn(
                text: "  ${generateDoublePrecised(
                            double.parse(quantity ?? "0"), decimalPoints,)
                        .toStringAsFixed(0)}",
                width: 2,), //1
            PosColumn(text: str, width: 10),
          ]);

          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else if (k == 0) {
          str = productName.substring(0, posLineLength);
          printer.row([
            PosColumn(
                text: "  ${generateDoublePrecised(
                            double.parse(quantity ?? "0"), decimalPoints,)
                        .toStringAsFixed(0)}",
                width: 2,),
            PosColumn(text: str, width: 10),
          ]);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else {
          if (k == splittedLength - 1) {
            str = productName.substring(k * posLineLength);

            printer.row([
              PosColumn(text: "  ", width: 2), //7
              PosColumn(text: str, width: 10), //1
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          } else {
            str = productName.substring(
                k * posLineLength, (k * posLineLength) + posLineLength,);
            printer.row([
              PosColumn(text: "  ", width: 2),
              PosColumn(text: str, width: 10), //7
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          }
        }
      }
    } else if (fromPos) {
      for (var k = 0; k < splittedLength; k++) {
        var str = "";
        if (k == 0 && splittedLength == 1) {
          str = productName;

          printer.row([
            PosColumn(text: "", width: 2),
            PosColumn(text: str, width: 4),
            PosColumn(
                text: generateDoublePrecised(
                        double.parse(rate ?? "0"), decimalPoints,)
                    .toString(),
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
            PosColumn(
                text: "",
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
          ]);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else if (k == 0) {
          str = productName.substring(0, normalLineLength);
          printer.row([
            PosColumn(text: "", width: 2), //1
            PosColumn(text: str, width: 4), //7
            PosColumn(
                text: generateDoublePrecised(
                        double.parse(rate ?? "0"), decimalPoints,)
                    .toString(),
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
            PosColumn(
                text: "",
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
          ]);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else {
          if (k == splittedLength - 1) {
            str = productName.substring(k * normalLineLength);

            printer.row([
              PosColumn(text: "", width: 2),
              PosColumn(text: str, width: 4),
              PosColumn(text: "", width: 6),
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          } else {
            str = productName.substring(k * normalLineLength,
                (k * normalLineLength) + normalLineLength,);
            printer.row([
              PosColumn(text: "", width: 2),
              PosColumn(text: str, width: 4),
              PosColumn(text: "", width: 6),
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          }
        }
      }
    } else if (fromKotPos) {
      for (var k = 0; k < splittedLength; k++) {
        var str = "";
        if (k == 0 && splittedLength == 1) {
          str = productName;

          printer.row(
              [PosColumn(text: "", width: 2), PosColumn(text: str, width: 10)],);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else if (k == 0) {
          str = productName.substring(0, kotLineLength);
          printer.row([
            PosColumn(text: "", width: 2), //1
            PosColumn(text: str, width: 10), //7
          ]);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else {
          if (k == splittedLength - 1) {
            str = productName.substring(k * kotLineLength);

            printer.row([
              PosColumn(text: "", width: 2), //1
              PosColumn(text: str, width: 10), //7
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          } else {
            str = productName.substring(
                k * kotLineLength, (k * kotLineLength) + kotLineLength,);
            printer.row([
              PosColumn(text: "", width: 2), //1
              PosColumn(text: str, width: 10), //7
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          }
        }
      }
    } else {
      for (var k = 0; k < splittedLength; k++) {
        var str = "";
        if (k == 0 && splittedLength == 1) {
          str = productName;

          printer.row([
            PosColumn(
                text: double.parse(quantity ?? "0").toStringAsFixed(0),
                width: 1,), //1
            PosColumn(text: str, width: 5), //7

            PosColumn(
                text: generateDoublePrecised(
                        double.parse(rate ?? "0"), decimalPoints,)
                    .toString(),
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
            PosColumn(
                text: generateDoublePrecised(
                        double.parse(total ?? "0"), decimalPoints,)
                    .toString(),
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
          ]);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else if (k == 0) {
          str = productName.substring(0, normalLineLength);

          printer.row([
            PosColumn(
                text: double.parse(quantity ?? "0").toStringAsFixed(0),
                width: 1,), //1
            PosColumn(text: str, width: 5), //7

            PosColumn(
                text: " ",
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
            PosColumn(
                text: " ",
                width: 3,
                styles: const PosStyles(align: PosAlign.right),),
          ]);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else {
          if (k == splittedLength - 1) {
            str = productName.substring(k * normalLineLength);

            printer.row([
              PosColumn(text: "", width: 1),
              PosColumn(text: str, width: 5),
              PosColumn(
                  text: generateDoublePrecised(
                          double.parse(rate ?? "0"), decimalPoints,)
                      .toString(),
                  width: 3,
                  styles: const PosStyles(align: PosAlign.right),),
              PosColumn(
                  text: generateDoublePrecised(
                          double.parse(total ?? "0"), decimalPoints,)
                      .toString(),
                  width: 3,
                  styles: const PosStyles(align: PosAlign.right),),
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          } else {
            str = productName.substring(k * normalLineLength,
                (k * normalLineLength) + normalLineLength,);
            printer.row([
              PosColumn(text: "", width: 1), //1
              PosColumn(text: str, width: 5), //7

              PosColumn(text: "", width: 6),
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          }
        }
      }
    }
  }

  Future<void> printFinalReceipt(NetworkPrinter printer, Orders finalOrder,
      String companyId, BuildContext context,
      {String? taxAmount,
      String? taxableAmt,
      bool viewMode = false,
      bool isCreditNote = false,
      required CompanyDetails company,
      bool fromComplete = false,
      bool omitOptions = false,
      String? netAmount,
      required String? preference,}) async {
    final paymentProvider = context.read<PaymentProvider>();
    final userProvider = context.read<UserProvider>();
    printer.text(
        company.companyName ?? "Montauk Boutique Cafe` & Restaurant LLC",
        styles: const PosStyles(
          align: PosAlign.center,
        ),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text(finalOrder.vflag == "5" ? "Cancelled Invoice" : 'Tax Invoice',
        styles: const PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
        linesAfter: 1,);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text(company.state ?? "",
        styles: const PosStyles(align: PosAlign.center),);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text(company.city ?? "",
        styles: const PosStyles(align: PosAlign.center),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text('Tel : ${company.telePhoneNo ?? ""}',
        styles: const PosStyles(align: PosAlign.center),);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text('TRN : ${company.taxRegistrationNo ?? ""}',
        styles: const PosStyles(align: PosAlign.center),);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(
          text: finalOrder.orderCompletedUserName ?? "",
          width: 6,
          styles: const PosStyles(
            align: PosAlign.left,
          ),),
      PosColumn(
          text: DateFormat('dd/MM/yyyy').format(DateTime.parse(
              finalOrder.orderCompletedDate ??
                  DateTime.now().toIso8601String(),),),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(
          text: 'Invoice No: ${finalOrder.invoiceNo ?? ""}',
          width: 6,
          styles: const PosStyles(
            align: PosAlign.left,
          ),),
      PosColumn(
          text: DateFormat('hh:mm a').format(DateTime.parse(
              finalOrder.orderCompletedDate ??
                  DateTime.now().toIso8601String(),),),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.hr();

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
          text: 'Order No: ${finalOrder.invoiceNo!}',
          width: 6,
          styles: const PosStyles(
            align: PosAlign.left,
          ),),
      PosColumn(
          text: formatType.format(DateTime.parse(finalOrder.invoiceDate! as String)),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
          text: (finalOrder.invoiceTypeId == '10')
              ? "Dine-in ${finalOrder.pOsSale!.paxCount!}P/T${finalOrder.tableNo}"
              : (finalOrder.invoiceTypeId == '20')
                  ? 'Take Away'
                  : 'Delivery',
          width: 6,
          styles: const PosStyles(align: PosAlign.left),),
      PosColumn(
          text: (finalOrder.orderTime),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
          text: 'Qty', width: 1, styles: const PosStyles(align: PosAlign.left),),
      PosColumn(
          text: 'Item',
          width: 5,
          styles: const PosStyles(align: PosAlign.left),),
      PosColumn(
          text: 'Price',
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
      PosColumn(
          text: 'Total',
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    var net = 0.0;

    for (var i = 0; i < finalOrder.salesInvoiceLines!.length; i++) {
      if (double.parse(finalOrder.salesInvoiceLines![i].qty ?? "0.0") > 0.0) {
        splitNames(printer,
            quantity: finalOrder.salesInvoiceLines![i].qty,
            productName: finalOrder.salesInvoiceLines![i].productName,
          preference: preference ?? "1",
          rate: finalOrder.salesInvoiceLines![i].rate,
          total: finalOrder.salesInvoiceLines![i].netAmount.toString(),);

        if (finalOrder.salesInvoiceLines![i].customized == "1") {
          if (finalOrder.salesInvoiceLines![i].addOn != null) {
            for (var j = 0;
                j < finalOrder.salesInvoiceLines![i].addOn!.length;
                j++) {
              final bool containsDummy = (finalOrder.salesInvoiceLines![i].addOn![j].productName?.contains("dummy") ?? false) as bool;
              final bool containsTest = (finalOrder.salesInvoiceLines![i].addOn![j].productName?.contains("test") ?? false) as bool;
              if (!containsDummy && !containsTest) {
                splitNames(printer,
                    fromPos: true,
                    productName:
                        (finalOrder.salesInvoiceLines![i].addOn![j].productName! as String),
                    preference: preference ?? "1",
                  rate: finalOrder.salesInvoiceLines![i].addOn![j].amount ??
                      "0",);
              }
            }
          }
        }
        net = net +
            double.parse(finalOrder.salesInvoiceLines![i].netAmount.toString());
      }
    }

    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(text: 'Sub Total', width: 6),
      PosColumn(
          text: formatNum(
              finalOrder.amount == null ? '0' : finalOrder.amount.toString(),),
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
      PosColumn(
          text: formatNum(finalOrder.netAmount.toString(),),
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
    ]);

    if (double.parse(paymentProvider.discAmt.toString()).toInt() != 0 &&
        (!fromComplete)) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.row([
        paymentProvider.discount() == "0"
            ? PosColumn(text: 'Discount', width: 6)
            : PosColumn(
                text: 'Discount(${paymentProvider.discount()}%)', width: 6,),
        PosColumn(
            text: "-${formatNum(paymentProvider.discAmt.toString())}",
            width: 3,
            styles: const PosStyles(align: PosAlign.right),),
        PosColumn(
            text: "", width: 3, styles: const PosStyles(align: PosAlign.right),),
      ]);
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(text: 'Taxable Amount', width: 6),
      PosColumn(
          text: "", width: 3, styles: const PosStyles(align: PosAlign.right),),
      PosColumn(
          text: formatNum(
              fromComplete ? finalOrder.amount ?? "0" : taxableAmt ?? "0",),
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(text: 'Tax (5%)', width: 6),
      PosColumn(
          text: "", width: 3, styles: const PosStyles(align: PosAlign.right),),
      PosColumn(
          text: fromComplete
              ? formatNum(finalOrder.taxAmount.toString())
              : formatNum(taxAmount.toString()),
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
    ]);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    if (!fromComplete && double.parse(paymentProvider.tip) != 0) {
      printer.row([
        PosColumn(text: 'Tips', width: 3),
        PosColumn(
            text: formatNum(paymentProvider.tip),
            width: 9,
            styles: const PosStyles(align: PosAlign.right),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
          text: 'GRAND TOTAL', width: 4, styles: const PosStyles(bold: true),),
      PosColumn(
          text: viewMode == true
              ? formatMoney(netAmount.toString())
              : fromComplete == true
                  ? formatMoney(net.toString())
                  : formatMoney(paymentProvider.netAmount.toString()),
          width: 8,
          styles: const PosStyles(align: PosAlign.right, bold: true),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    if (!fromComplete && !omitOptions && !isCreditNote) {
      final colltotal = double.parse(
              paymentProvider.cash == "null" ? "0" : paymentProvider.cash,) +
          double.parse(paymentProvider.terminal1 == "null"
              ? "0"
              : paymentProvider.terminal1,) +
          double.parse(paymentProvider.terminal2 == "null"
              ? "0"
              : paymentProvider.terminal2,) +
          double.parse(paymentProvider.terminal3 == "null"
              ? "0"
              : paymentProvider.terminal3,) +
          double.parse(paymentProvider.terminal4 == "null"
              ? "0"
              : paymentProvider.terminal4,);

      printer.feed(1);
      printer.row([
        PosColumn(text: 'Payment', width: 4),
        PosColumn(
            text: formatMoney(colltotal.toString()),
            width: 8,
            styles: const PosStyles(align: PosAlign.right),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.row([
        PosColumn(text: 'Change Due', width: 3),
        PosColumn(
            text: formatMoney(paymentProvider.balc.toString()),
            width: 9,
            styles: const PosStyles(align: PosAlign.right),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      if (paymentProvider.cash != "null" &&
          double.parse(paymentProvider.cash) != 0) {
        printer.row([
          PosColumn(text: 'Cash', width: 3),
          PosColumn(
              text: formatMoney(paymentProvider.cash.toString()),
              width: 9,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
      if (paymentProvider.terminal1 != "null" &&
          double.parse(paymentProvider.terminal1) != 0) {
        printer.row([
          paymentProvider.terminal1CardValue != null &&
                  paymentProvider.terminal1CardValue != "null" &&
                  paymentProvider.terminal1CardValue != ""
              ? PosColumn(
                  text: "Visa (${paymentProvider.terminal1CardValue})",
                  width: 4,)
              : PosColumn(text: "Visa", width: 4),
          PosColumn(
              text: formatMoney(paymentProvider.terminal1.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
      if (paymentProvider.terminal2 != "null" &&
          double.parse(paymentProvider.terminal2) != 0) {
        printer.row([
          paymentProvider.terminal2CardValue != null &&
                  paymentProvider.terminal2CardValue != "null" &&
                  paymentProvider.terminal2CardValue != ""
              ? PosColumn(
                  text: "Master (${paymentProvider.terminal2CardValue})",
                  width: 4,)
              : PosColumn(text: "Master", width: 4),
          PosColumn(
              text: formatMoney(paymentProvider.terminal2.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }

      if (paymentProvider.terminal3 != "null" &&
          double.parse(paymentProvider.terminal3) != 0) {
        printer.row([
          paymentProvider.terminal3CardValue != null &&
                  paymentProvider.terminal3CardValue != "null" &&
                  paymentProvider.terminal3CardValue != ""
              ? PosColumn(
                  text: "AMEX (${paymentProvider.terminal3CardValue})",
                  width: 4,)
              : PosColumn(text: "AMEX", width: 4),
          PosColumn(
              text: formatMoney(paymentProvider.terminal3.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }

      if (paymentProvider.terminal4 != "null" &&
          double.parse(paymentProvider.terminal4) != 0) {
        printer.row([
          paymentProvider.terminal4CardValue != null &&
                  paymentProvider.terminal4CardValue != "null" &&
                  paymentProvider.terminal4CardValue != ""
              ? PosColumn(
                  text: "Union (${paymentProvider.terminal4CardValue})",
                  width: 4,)
              : PosColumn(text: "Union", width: 4),
          PosColumn(
              text: formatMoney(paymentProvider.terminal4.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }

      if (colltotal > 0) {
        printer.hr(ch: '=');
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
        printer.row([
          PosColumn(
            text: "Check Closed",
            width: 12,
            styles: const PosStyles(align: PosAlign.center),
          ),
        ]);
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
    }

    if (isCreditNote || finalOrder.vflag == "5") {
      printer.hr(ch: '=');
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.row([
        PosColumn(
            text: finalOrder.vflag == "5" ? "Cancelled" : "Credit Sale",
            width: 12,
            styles: const PosStyles(align: PosAlign.center),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }
    printer.hr(ch: '=');
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text("Amount in words: ",
        styles: const PosStyles(align: PosAlign.left),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text(
        viewMode == true
            ? numInWords(netAmount.toString())
            : fromComplete == true
                ? numInWords(net.toString())
                : numInWords(paymentProvider.netAmount.toString()),
        styles: const PosStyles(align: PosAlign.left),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    final now = DateTime.now();
    final formatter = DateFormat('dd/MM/yyyy hh:mm a');
    final String timestamp = formatter.format(now);

    printer.text(timestamp,
        styles: const PosStyles(align: PosAlign.center), linesAfter: 1,);

    if (!fromComplete) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.text(
        'Reprinted by ${userProvider.user.firstName ?? ""} ',
        styles: const PosStyles(
          align: PosAlign.center,
        ),
      );
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(2);
    }
    printer.text('Thank you',
        styles: const PosStyles(align: PosAlign.center, bold: true),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    if (true) {
      printer.text("Please follow us on Instagram",
          styles: const PosStyles(align: PosAlign.center),);
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text("Montaukabudhabi",
        styles: const PosStyles(align: PosAlign.center),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text("Share your experience with Us",
        styles: const PosStyles(align: PosAlign.center), linesAfter: 2,);
    printer.feed(1);

    printer.feed(2);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(3);
    }
    printer.feed(1);
    printer.cut();
  }

  Future<void> setPreference(
      {bool isEditMode = false,
      Products? customizedProduct,
      OrderLine? orderLine,
      bool normalTap = false,
      int? index,}) async {
    if (normalTap) {
      for (var i = 0; i < customizedProduct!.conditions!.length; i++) {
        if (i != index) {
          customizedProduct.conditions![i].selectedPreference = false;
        }
      }

      customizedProduct.conditions![index!].selectedPreference =
          !customizedProduct.conditions![index].selectedPreference;
    } else {
      if (isEditMode && orderLine!.remarks != null && orderLine.remarks != "") {
        for (var i = 0; i < customizedProduct!.conditions!.length; i++) {
          customizedProduct.conditions![i].selectedPreference = false;

          if (orderLine.remarks ==
              customizedProduct.conditions![i].description) {
            customizedProduct.conditions![i].selectedPreference = true;
          }
        }
      } else {
        for (var i = 0; i < customizedProduct!.conditions!.length; i++) {
          customizedProduct.conditions![i].selectedPreference = false;
        }
      }
    }
    notifyListeners();
  }

  Future<void> printFromPayment(
      {required Orders order,
      BuildContext? context,
      required UserModel? userData,
      List<Devices>? filterdDevices,
      required List<String>? deviceIdList,
      CompanyDetails? selectedCompany,
      String? balance,
      String? cash,
      String? terminal1,
      String? terminal1CardValue,
      String? terminal2,
      String? terminal2CardValue,
      String? terminal3,
      String? terminal3CardValue,
      String? ter4,
      String? ter4CardValue,
      String? discount,
      String? discountPercentage,
      required String? amtWithTax,
      required String? taxableAmt,
      required String? net,
      required String? tax,
      required String? amt,
      bool creditNote = false,
      String? tip,}) async {
    final String companyId = userData!.companyid.toString();
    final List<String> str = [];
    try {
      const PaperSize paper = PaperSize.mm80;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);
      for (var i = 0; i < filterdDevices!.length; i++) {
        final bool deviceExists =
            deviceIdList!.contains(filterdDevices[i].devicesId.toString());
        if (!deviceExists) {
          str.insert(0, filterdDevices[i].deviceName ?? "");
          continue;
        }
        final PosPrintResult res = await printer.connect(
          filterdDevices[i].deviceIp!,
          port: int.parse(
            filterdDevices[i].devicePort!,
          ),
        );

        if (res == PosPrintResult.success) {
          await printFinalReceiptwithDisc(
            printer, order, companyId,
            userdata: userData,
            balance: balance,
            cash: cash,
            terminal1: terminal1,
            terminal1CardValue: terminal1CardValue,
            terminal2: terminal2,
            terminal2CardValue: terminal2CardValue,
            terminal3: terminal3,
            terminal3CardValue: terminal3CardValue,
            terminal4: ter4,
            terminal4CardValue: ter4CardValue,
            discount: discount,
            discountPercentage: discountPercentage ?? "0%",
            net: net,
            tax: tax,
            amt: amt,
            amtWithTax: amtWithTax,
            taxableAmt: taxableAmt,
            preference: (filterdDevices[i].printPreference as String?) ?? "1",
            companyID: companyId,
            company: selectedCompany!,
            creditNote: creditNote,
            tip: tip,
          );
          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          printer.disconnect();
        }
      }
      if (str.isNotEmpty) {
        final String resp = str.join(",");
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: "Not connected devices : $resp",
            duration: const Duration(seconds: 3),
            );
      }
    } catch (e) {
      log('Error in device connection: $e');
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Device connection error. Please try again.',
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> printFinalReceiptwithDisc(
    NetworkPrinter printer,
    Orders finalOrder,
    String companyId, {
    String? balance,
    required UserModel userdata,
    String? cash,
    String? terminal1,
    String? terminal1CardValue,
    String? terminal2,
    String? terminal2CardValue,
    String? terminal3,
    String? terminal3CardValue,
    String? terminal4,
    String? terminal4CardValue,
    String? discount,
    String? discountPercentage,
    required String? net,
    required String? tax,
    required String? taxableAmt,
    required String? amt,
    required String? amtWithTax,
    required CompanyDetails company,
    required String companyID,
    required String? preference,
    bool creditNote = false,
    String? tip,
  }) async {
    printer.text(
      company.companyName ?? 'Montauk Boutique Cafe` & Restaurant LLC',
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text('Tax Invoice',
        styles: const PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text(company.state ?? "",
        styles: const PosStyles(align: PosAlign.center),);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text(company.city ?? "",
        styles: const PosStyles(align: PosAlign.center),);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text('Tel : ${company.telePhoneNo ?? ""}',
        styles: const PosStyles(align: PosAlign.center),);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text('TRN : ${company.taxRegistrationNo ?? ""}',
        styles: const PosStyles(align: PosAlign.center),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.hr();

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(
          text: finalOrder.postedUserName ?? "",
          width: 6,
          styles: const PosStyles(
            align: PosAlign.left,
          ),),
      PosColumn(
          text: DateFormat('dd/MM/yyyy').format(DateTime.parse(
              finalOrder.orderCompletedDate ??
                  DateTime.now().toIso8601String(),),),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(
          text: 'Invoice No: ${finalOrder.invoiceNo ?? ""}',
          width: 6,
          styles: const PosStyles(
            align: PosAlign.left,
          ),),
      PosColumn(
          text: DateFormat('hh:mm a').format(DateTime.parse(
              finalOrder.orderCompletedDate ??
                  DateTime.now().toIso8601String(),),),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.hr();

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(
          text: 'Order No: ${finalOrder.invoiceNo!}',
          width: 6,
          styles: const PosStyles(
            align: PosAlign.left,
          ),),
      PosColumn(
          text: formatType.format(DateTime.parse(finalOrder.invoiceDate! as String)),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
          text: (finalOrder.invoiceTypeId == '10')
              ? "Dine-in ${finalOrder.pOsSale!.paxCount!}P/T${finalOrder.tableNo}"
              : (finalOrder.invoiceTypeId == '20')
                  ? 'Take Away'
                  : 'Delivery',
          width: 6,
          styles: const PosStyles(align: PosAlign.left),),
      PosColumn(
          text: (finalOrder.orderTime),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.row([
      PosColumn(
          text: 'Qty', width: 1, styles: const PosStyles(align: PosAlign.left),),
      PosColumn(
          text: 'Item',
          width: 5,
          styles: const PosStyles(align: PosAlign.left),),
      PosColumn(
          text: 'Price',
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
      PosColumn(
          text: 'Total',
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    for (var i = 0; i < finalOrder.salesInvoiceLines!.length; i++) {
      splitNames(printer,
          quantity: finalOrder.salesInvoiceLines![i].qty,
          productName: finalOrder.salesInvoiceLines![i].productName,
          preference: preference ?? "1",
          rate: finalOrder.salesInvoiceLines![i].rate.toString(),
          total: finalOrder.salesInvoiceLines![i].netAmount.toString(),);

      if (finalOrder.salesInvoiceLines![i].customized == "1") {
        if (finalOrder.salesInvoiceLines![i].addOn != null) {
          for (var j = 0;
              j < finalOrder.salesInvoiceLines![i].addOn!.length;
              j++) {
              final bool containsDummy = (finalOrder.salesInvoiceLines![i].addOn![j].productName?.contains("dummy") ?? false) as bool;
              final bool containsTest = (finalOrder.salesInvoiceLines![i].addOn![j].productName?.contains("test") ?? false) as bool;
              if (!containsDummy && !containsTest) {
              splitNames(printer,
                  fromPos: true,
                  productName:
                      (finalOrder.salesInvoiceLines![i].addOn![j].productName! as String),
                  preference: preference ?? "1",
                  rate:
                      finalOrder.salesInvoiceLines![i].addOn![j].amount ?? "0",);
            }
          }
        }
      }
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(text: 'SubTotal', width: 6),
      PosColumn(
          text: formatNum(amt.toString()),
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
      PosColumn(
          text: formatNum(amtWithTax.toString()),
          width: 3,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (double.parse(discount ?? "0") != 0.0) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.row([
        PosColumn(text: 'Discount(${discountPercentage ?? "0"}%)', width: 6),
        PosColumn(
            text: "-${formatNum(discount.toString())}",
            width: 3,
            styles: const PosStyles(align: PosAlign.right),),
        PosColumn(
            text: "", width: 3, styles: const PosStyles(align: PosAlign.right),),
      ]);
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(text: 'Taxable Amount', width: 4),
      PosColumn(
          text: formatNum(taxableAmt.toString()),
          width: 8,
          styles: const PosStyles(align: PosAlign.right),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(text: 'Tax(5%)', width: 3),
      PosColumn(
          text: formatNum(tax.toString()),
          width: 9,
          styles: const PosStyles(align: PosAlign.right),),
    ]);

    if (double.parse(tip ?? "0") != 0) {
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      if (double.parse(tip ?? "0") != 0) {
        printer.row([
          PosColumn(text: 'Tips', width: 3),
          PosColumn(
              text: formatNum(tip ?? "0"),
              width: 9,
              styles: const PosStyles(align: PosAlign.right),),
        ]);
      }
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
          text: 'GRAND TOTAL', width: 4, styles: const PosStyles(bold: true),),
      PosColumn(
          text: formatMoney(net.toString()),
          width: 8,
          styles: const PosStyles(align: PosAlign.right, bold: true),),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    if (!creditNote) {
      final colltotal =
          double.parse(cash == null || cash == "null" ? "0" : cash) +
              double.parse(
                  terminal1 == null || terminal1 == "null" ? "0" : terminal1,) +
              double.parse(
                  terminal2 == null || terminal2 == "null" ? "0" : terminal2,) +
              double.parse(
                  terminal3 == null || terminal3 == "null" ? "0" : terminal3,) +
              double.parse(
                  terminal4 == null || terminal4 == "null" ? "0" : terminal4,);

      printer.feed(1);

      printer.row([
        PosColumn(text: 'Payment', width: 3),
        PosColumn(
            text: formatMoney(colltotal.toString()),
            width: 9,
            styles: const PosStyles(align: PosAlign.right),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.row([
        PosColumn(text: 'Change Due', width: 3),
        PosColumn(
            text: formatMoney(balance.toString()),
            width: 9,
            styles: const PosStyles(align: PosAlign.right),),
      ]);
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      if (double.parse(cash ?? "0") != 0) {
        printer.row([
          PosColumn(text: 'Cash', width: 3),
          PosColumn(
              text: formatMoney(cash.toString()),
              width: 9,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
      if (double.parse(terminal1 ?? "0") != 0) {
        printer.row([
          terminal1CardValue != null && terminal1CardValue != ""
              ? PosColumn(text: "Visa ($terminal1CardValue)", width: 4)
              : PosColumn(text: "Visa", width: 4),
          PosColumn(
              text: formatMoney(terminal1.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
      if (double.parse(terminal2 ?? "0") != 0) {
        printer.row([
          terminal2CardValue != null && terminal2CardValue != ""
              ? PosColumn(text: "Master ($terminal2CardValue)", width: 4)
              : PosColumn(text: "Master", width: 4),
          PosColumn(
              text: formatMoney(terminal2.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }

      if (double.parse(terminal3 ?? "0") != 0) {
        printer.row([
          terminal3CardValue != null && terminal3CardValue != ""
              ? PosColumn(text: "AMEX ($terminal3CardValue)", width: 4)
              : PosColumn(text: "AMEX", width: 4),
          PosColumn(
              text: formatMoney(terminal3.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }

      if (double.parse(terminal4 ?? "0") != 0) {
        printer.row([
          terminal4CardValue != null && terminal4CardValue != ""
              ? PosColumn(text: "Union ($terminal4CardValue)", width: 4)
              : PosColumn(text: "Union", width: 4),
          PosColumn(
              text: formatMoney(terminal4.toString()),
              width: 8,
              styles: const PosStyles(align: PosAlign.right),),
        ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
    }

    printer.hr(ch: '=');
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.row([
      PosColumn(
        text: creditNote == true ? "Credit Sale" : "Check Closed",
        width: 12,
        styles: const PosStyles(align: PosAlign.center),
      ),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr(ch: '=');
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text("Amount in words: ",
        styles: const PosStyles(align: PosAlign.left),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text(numInWords(net.toString()),
        styles: const PosStyles(align: PosAlign.left),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.hr();
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    final now = DateTime.now();
    final formatter = DateFormat('dd/MM/yyyy hh:mm a');
    final String timestamp = formatter.format(now);

    printer.text(timestamp,
        styles: const PosStyles(align: PosAlign.center), linesAfter: 1,);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text('Done by ${userdata.firstName}',
        styles: const PosStyles(align: PosAlign.center),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(2);
    }
    printer.text('Thank you',
        styles: const PosStyles(align: PosAlign.center, bold: true),);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    if (true) {
      printer.text("Please follow us on Instagram",
          styles: const PosStyles(align: PosAlign.center),);
    }
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text(
      "Montaukabudhabi",
      styles: const PosStyles(align: PosAlign.center),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text("Share your experience with Us",
        styles: const PosStyles(align: PosAlign.center), linesAfter: 2,);
    printer.feed(1);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(3);
    }
    printer.feed(1);
    printer.cut();
  }

  void changed(String query) {
    final List<SubCategoryItemsBasedOnCategory> pp = [];
    for (var item in products) {
      pp.add(SubCategoryItemsBasedOnCategory(
          id: item.productId.toString(),
          productId: item.productId.toString(),
          categoryId: item.categoryId.toString(),
          categoryName: item.categoryName,
          subCategoryId: item.subCategoryId.toString(),
          subCategoryName: item.subCategoryName,
          productAddOn: item.haveAddon == true ? '1' : '0',
          productCondition: item.productCondition as String?,
          name: item.productName,
          code: item.productId.toString(),
          tax: item.tax,
          description: item.productDescription,
          rate: item.rate.toString(),
          deviceId: item.deviceId.toString(),
          taxId: item.taxId.toString(),),);
    }

    filteredProducts = pp
        .where((e) =>
            e.name.toString().toLowerCase().contains(query.toLowerCase()),)
        .toList();
    notifyListeners();
  }

  void changeLoaderOnUpdateAndComplete(bool status) {
    completeAndUpdateLoader = status;
    notifyListeners();
  }

  void changeLoaderMessageOnOrderScreen(String str) {
    loaderMessageOnOrderScreen = str;
    notifyListeners();
  }

  void changeMessage(String str) {
    message = str;
    notifyListeners();
  }

  Future<void> fullSyncProductsFromServer(BuildContext context) async {
    final currentContext = context;
    debugPrint("PRODUCT SYNC: Starting FULL sync from server");
    try {
      debugPrint("PRODUCT SYNC: Clearing local products table");
      await ProductsDao().deleteTable();

      debugPrint("PRODUCT SYNC: Fetching all products from server");
      if (!currentContext.mounted) return;
      await fetchProductsFromServer(currentContext);
      if (productsFromServer.isNotEmpty) {
        await fetchAndStoreProductsToDao();
        syncVersion++;
        notifyListeners();
        debugPrint(
            "PRODUCT SYNC: FULL sync completed successfully. Version: $syncVersion",);
      } else {
        debugPrint(
            "PRODUCT SYNC: FULL sync failed - no products received from server",);
      }
    } catch (e) {
      log('PRODUCT SYNC: Error during FULL sync: $e', name: 'ProductsProvider');
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Failed to sync products. Please try again.',
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> fetchProductFromServer(
    BuildContext context,
    String productId,
  ) async {
    final currentContext = context;
    debugPrint(
        "PRODUCT SYNC: fetchProductFromServer called for $productId - Redirecting to fullSyncProductsFromServer",);
    await fullSyncProductsFromServer(currentContext);
    return;
  }

  Future<void> refreshProductsAndCategories() async {
    debugPrint("PRODUCT SYNC: Refreshing products and categories from DB");
    await fetchProductsFromDb();
    await fetchCategories();
    notifyListeners();
    debugPrint(
        "PRODUCT SYNC: notifyListeners() called. products count: ${products.length}",);
  }

  @override
  void disposeValues() {
    tablesFromServer = [];
    floorsFromServer = [];
    productsFromServer = [];
    fav = [];
    productsFromServerjson = [];
    products = [];
    categories = [];
    totalnet = 0;
    totalamt = 0;
    totalqty = 0;
    totaltax = 0;
    deviceIds = [];
    deviceKotIds = [];
    deviceBillIds = [];
    deviceList = [];
    orderLinesUnique = [];
    changeLoaderOnUpdateAndComplete(false);
  }
}
