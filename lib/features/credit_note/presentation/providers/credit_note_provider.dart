
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney, formatNum, numInWords;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentTabs;
import 'package:f2cflutter/features/auth/data/models/company_model.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine, Orders, PosAddOns, ordersFromJson, CompleteOrderData, completeOrderDataFromJson;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';

import 'package:flutter/material.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/core/utils/random_number.dart';

class CreditNoteProvider extends DisposableProvider {

  final ApiService _provider = ApiService();

  bool isOrderApiLoading = false;
  List<Orders> filteredOrders = [];
  List<Orders> filteredOrdersAfterReturn = [];
  Orders? finalOrder;
  bool selectedOrder = false;
  bool onLoad = false;
  CompleteOrderData? completeSpecificData;
  List<Orders> completeSpecificServerOrders = [];
  List<OrderLine> completeSpecificServerOrderLines = [];
  List<PosAddOns> completeSpecificServerPosAddOns = [];
  List<Orders> completedOrders = [];
  List<Orders> completedOrdersAfterReturn = [];
  TextEditingController startDateControllerForCreditNote =
      TextEditingController();
  TextEditingController endDateControllerForCreditNote =
      TextEditingController();
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  List<PaymentTabs> creditNoteTabs = [
    PaymentTabs(status: "Invoices"),
    PaymentTabs(status: "Returned"),
  ];
  int initialIndex = 0;
  List<String> modes = [
    "Cash",
    "Adjustment",
  ];
  String selectedMode = "";
  String loaderMessageOnCreditScreen = "";

  void changed(
      {String? query,
      bool? isInitial,
      BuildContext? context,
      required int index,}) {
    if (isInitial == true) {
      filteredOrders = [];
      filteredOrdersAfterReturn = [];
      changeLoader(false, isInitial: true);
      notifyListeners();
      return;
    }
    if (query == "") {
      if (index == 1) {
        filteredOrdersAfterReturn = completedOrdersAfterReturn;
      } else {
        filteredOrders = Provider.of<PaymentProvider>(context!, listen: false)
            .completedPayments;
      }
      return notifyListeners();
    }
    if (index == 1) {
      filteredOrdersAfterReturn = completedOrdersAfterReturn
          .where((e) => e.invoiceNo
              .toString()
              .toLowerCase()
              .contains(query!.toLowerCase()),)
          .toList();
      filteredOrdersAfterReturn = filteredOrdersAfterReturn.isNotEmpty
          ? filteredOrdersAfterReturn
          : completedOrdersAfterReturn;
    } else {
      filteredOrders = completedOrders
          .where((e) => e.invoiceNo
              .toString()
              .toLowerCase()
              .contains(query!.toLowerCase()),)
          .toList();
      filteredOrders =
          filteredOrders.isNotEmpty ? filteredOrders : completedOrders;
    }
    notifyListeners();
  }

  void changeLoader(bool status, {bool isInitial = false}) {
    onLoad = status;
    if (!isInitial) {
      notifyListeners();
    }
  }

  Future<void> fetchLines(Orders order, BuildContext context, {int? index}) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final companyId = uProvider.userData.companyid.toString();
    final token = uProvider.userData.token;
    final userId = uProvider.userData.userId.toString();
    try {
      changeLoader(true);
      final Response response = (index != null && index == 1
          ? await _provider.get(
              '/POSOrder/GetPOScreditnote?Id=${order.creditNoteNo}&OrderNo=${order.invoiceNo}&CompanyId=$companyId',
            )
          : await _provider.get(
              '/SalesInvoiceAPI/GetSalesInvoice?SalesInvoiceId=${order.salesInvoiceId}&CompanyId=$companyId',
              headers: {
                'Content-Type': 'application/json',
                'Accept': '*/*',
                'Authorization': 'Bearer $token',
                'userid': userId,
              },
            )) as Response;
      if (response.statusCode == 200) {
        if (index != null && index == 1) {
          final List<Orders> orders = ordersFromJson(response.body);
          finalOrder = orders[0];
          selectedMode = (finalOrder!.isCredit?.toString() == "1")
              ? modes[1]
              : modes[0];
        } else {

          final orders = Orders.fromMapFromServer(jsonDecode(response.body) as Map<String, dynamic>);
          final List<OrderLine> lines = orders.salesInvoiceLines ?? [];
          for (int i = 0; i < lines.length; i++) {
            lines[i].qty = lines[i].qty;
            lines[i].amount = lines[i].amount ?? lines[i].amount;
            lines[i].taxAmount = lines[i].taxAmount ?? lines[i].taxAmount;
            lines[i].netAmount = lines[i].netAmount ?? lines[i].netAmount;
            lines[i].productId = lines[i].code;
          }
          orders.salesInvoiceLines = lines;

          finalOrder = orders;
          selectedMode = (finalOrder!.isCredit?.toString() == "1")
              ? modes[1]
              : modes[0];
        }
      }
      changeLoader(false);

      notifyListeners();
    } catch (e) {
      log('Error fetching completed orders: $e');
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Failed to fetch completed orders. Please try again.',
        duration: const Duration(seconds: 2),
      );
      finalOrder = null;
      changeLoader(false);
    }
  }

  void setFalseForEveryOrder() {
    completedOrders.every((element) {
      if (element.selectedOrderCredit == true) {
        element.selectedOrderCredit = false;
      }
      return true;
    });
  }

  void setFalseForEveryOrderAfterReturn() {
    completedOrdersAfterReturn.every((element) {
      if (element.selectedOrderfterReturn == true) {
        element.selectedOrderfterReturn = false;
      }
      return true;
    });
  }

  Future<void> fetchCompletedOrders(BuildContext context,
      {DateTime? start, DateTime? end, bool isInitial = false,}) async {
    try {
      final uProvider = Provider.of<UserProvider>(context, listen: false);
      final String companyId = uProvider.userData.companyid.toString();

      final body = {
        "compid": companyId,
        "pageNumber": 1,
        "rowsPerPage": 80000,
        "startDate": isInitial
            ? DateFormat('yyyy-MM-dd').format(DateTime.now())
            : DateFormat('yyyy-MM-dd').format(startDate),
        "endDate": isInitial
            ? DateFormat('yyyy-MM-dd').format(DateTime.now())
            : DateFormat('yyyy-MM-dd').format(endDate),
        "filterValue": "pos-completed",
        "flag": 0,
      };

      final Response response = await _provider.post(
        '/SalesInvoiceAPI/GetSalesInvoiceCompleteList',
        jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization': 'Bearer ${uProvider.userData.token}',
          'userid': '${uProvider.userData.userId}',
        },
      ) as Response;

      if (response.statusCode == 200) {
        completeSpecificData = completeOrderDataFromJson(response.body);
        completedOrders = completeSpecificData?.orders ?? [];
        completedOrders =
            filteredOrders.isNotEmpty ? filteredOrders : completedOrders;
        sortOrders(completedOrders);
        finalOrder?.salesInvoiceLines = [];
      }
    } catch (e) {
      log("Error fetching completed orders: $e");
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Failed to fetch completed orders. Please try again.',
        duration: const Duration(seconds: 2),
      );
    }
  }

  Future<void> fetchCompletedOrdersForReturned(BuildContext context,
      {DateTime? start, DateTime? end, bool isInitial = false,}) async {
    try {
      final uProvider = Provider.of<UserProvider>(context, listen: false);
      final String companyId = uProvider.userData.companyid.toString();

      final body = {
        "compid": companyId,
        "pageNumber": 1,
        "rowsPerPage": 80000,
        "startDate": isInitial
            ? DateFormat('yyyy-MM-dd').format(DateTime.now())
            : DateFormat('yyyy-MM-dd').format(startDate),
        "endDate": isInitial
            ? DateFormat('yyyy-MM-dd').format(DateTime.now())
            : DateFormat('yyyy-MM-dd').format(endDate),
        "filterValue": "",
        "flag": 0,
      };

      final Response response = await _provider.post(
        '/CreditNoteAPI/GetCreditNoteList',
        jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization': 'Bearer ${uProvider.userData.token}',
          'userid': '${uProvider.userData.userId}',
        },
      ) as Response;

      if (response.statusCode == 200) {
        completedOrdersAfterReturn = ordersFromJson(response.body);
      }

      completedOrdersAfterReturn = filteredOrdersAfterReturn.isNotEmpty
          ? filteredOrdersAfterReturn
          : completedOrdersAfterReturn;

      completedOrdersAfterReturn.sort((a, b) {
        final aDate = a.invoiceDate?.toString() ?? '';
        final bDate = b.invoiceDate?.toString() ?? '';
        return bDate.compareTo(aDate);
      });

      finalOrder?.salesInvoiceLines = [];
    } catch (e) {
      log("Error fetching completed orders for returned: $e");
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: 'Failed to fetch returned orders. Please try again.',
        duration: const Duration(seconds: 2),
      );
    }
  }

  void sortOrders(List<Orders> orders, {bool fromReturned = false}) {
    orders.sort((a, b) {
      final adate = DateTime.parse(
          fromReturned ? (a.invoiceDate?.toString() ?? '') : (a.createdOn?.toString() ?? ''),);
      final bdate = DateTime.parse(
          fromReturned ? (b.invoiceDate?.toString() ?? '') : (b.createdOn?.toString() ?? ''),);
      return bdate.compareTo(adate);
    });
  }

  Future<void> onReturnedOrderPrint(BuildContext context) async {
    final currentContext = context;
    changeLoader(true);
    changeLoaderMessageOnCreditNoteScreen("Reprinting...");
    await printOrder(currentContext, finalOrder!, fromReturned: true);
    changeLoaderMessageOnCreditNoteScreen("");
    changeLoader(false);
  }

  Future<void> onReturnPressed(BuildContext context, String? selectedMode,
      {String? notes,}) async {
    final currentContext = context;
    final contextForFetch = context;
    final contextForPrint = context;
    final orderProvider = Provider.of<OrdersProvider>(currentContext, listen: false);
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    try {
      changeLoader(true);
      changeLoaderMessageOnCreditNoteScreen(
          "Saving and updating the return transaction...",);
      for (final OrderLine x in finalOrder!.salesInvoiceLines!) {
        if (x.displayRemaining != "0.0") {
          x.qty = x.displayRemaining;
        }
        if (x.qty.toString() == "0.00") {
          x.returnQuantity = "0.0";
        }
        x.postApprovedUserId = "1";
      }
      if (notes != null) {
        finalOrder!.notes = notes;
      }
      finalOrder!.returnMode = selectedMode;
      finalOrder!.postVerifiedDate = DateTime.now().toIso8601String();
      finalOrder!.modifiedUserID = uProvider.user.userId.toString();
      finalOrder!.modifiedUserName = uProvider.user.firstName;

      final realreturnorder = finalOrder!.copyWith();

      final selectedLines = realreturnorder.salesInvoiceLines
              ?.where((line) =>
                  double.tryParse(line.displayRemaining ?? "0") != 0.0 &&
                  line.displayRemaining != null,)
              .toList() ??
          [];
      realreturnorder.salesInvoiceLines = selectedLines;

      final Response response = await orderProvider
          .saveReturnOrderWithOrderLines(finalOrder!, currentContext);

      if (response.statusCode == 200) {
        if (!contextForFetch.mounted) return;
        await fetchLines(finalOrder!, contextForFetch);
        if (!contextForPrint.mounted) return;

        await printOrder(contextForPrint, finalOrder!,
            returnedOrder: realreturnorder, fromPayment: false,);
        changeLoaderMessageOnCreditNoteScreen("");
        changeLoader(false);
      } else {
        if (!contextForFetch.mounted) return;
        fetchLines(finalOrder!, contextForFetch);
        changeLoaderMessageOnCreditNoteScreen("");
        changeLoader(false);
      }
    } catch (e) {
      changeLoaderMessageOnCreditNoteScreen("");
      changeLoader(false);
    }
  }

  void toggleCreditNoteTab(int index) {
    for (var tab in creditNoteTabs) {
      tab.isTapped = false;
    }
    creditNoteTabs[index].isTapped = true;
    notifyListeners();
  }

  Future<void> selectStartDate(BuildContext context,
      {bool fromPayment = false,}) async {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    final DateFormat dateFormat = DateFormat("dd-MM-yyyy");
    final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: startDate,
        firstDate: DateTime(2015),
        lastDate: DateTime(2050),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
              primary: themeProvider.secondaryHeaderColor, // <-- SEE HERE
            ),),
            child: child!,
          );
        },);
    if (pickedDate != null && pickedDate != startDate) {
      startDate = pickedDate;
      startDateControllerForCreditNote.text = dateFormat.format(startDate);
    }
    notifyListeners();
  }

  Future<void> selectEndDate(BuildContext context,
      {bool fromPayment = false,}) async {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final DateFormat dateFormat = DateFormat("dd-MM-yyyy");
    final DateTime? pickedEndDate = await showDatePicker(
        context: context,
        initialDate: endDate,
        firstDate: DateTime(2015),
        lastDate: DateTime(2050),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
              primary: themeProvider.secondaryHeaderColor, // <-- SEE HERE
            ),),
            child: child!,
          );
        },);
    if (pickedEndDate != null && pickedEndDate != endDate) {
      endDate = pickedEndDate;
      endDateControllerForCreditNote.text = dateFormat.format(endDate);
    }
    notifyListeners();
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

    final int splittedLength = fromKotPos
        ? (fullLength / kotLineLength).ceil()
        : (fullLength / normalLineLength).ceil();

    if (fromKotPos) {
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
            PosColumn(text: quantity ?? "0", width: 1), //1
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
            PosColumn(text: quantity ?? "0", width: 1),
            PosColumn(text: str, width: 5),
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

  Future<void> printOrder(BuildContext context, Orders finalOrder,
      {Orders? returnedOrder,
      bool fromReturned = false,
      bool fromPayment = false,
      bool isCancelledOrderFromPopup = false,}) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final pProvider = Provider.of<ProductsProvider>(currentContext, listen: false);
    final List<String> str = [];
    final CompanyDetails company = uProvider.selectedCompany;
    const PaperSize paper = PaperSize.mm80;
    final profile = await CapabilityProfile.load();
    final printer = NetworkPrinter(paper, profile);
    try {
      for (var i = 0; i < uProvider.filterdDevices.length; i++) {
        final bool deviceExists = pProvider.deviceBillIds
            .contains(uProvider.filterdDevices[i].devicesId.toString());
        if (!deviceExists) {
          str.insert(0, uProvider.filterdDevices[i].deviceName ?? "");
          continue;
        }
        await printer
            .connect(uProvider.filterdDevices[i].deviceIp!,
                port: int.parse(uProvider.filterdDevices[i].devicePort!),)
            .then((res) async {
          final String? preference = uProvider.filterdDevices[i].printPreference?.toString();
          if (res == PosPrintResult.success) {
            printer.text(
              uProvider.selectedCompany.companyName ??
                  'Montauk Boutique Cafe` & Restaurant LLC',
              styles: const PosStyles(
                align: PosAlign.center,
              ),
            );
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }

            if (fromPayment) {
              printer.text(
                'Invoice',
                styles: const PosStyles(
                  align: PosAlign.center,

                  width: PosTextSize.size2,
                  height: PosTextSize.size2,
                ),
              );
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
            }
            printer.text(
                isCancelledOrderFromPopup
                    ? 'Cancelled Invoice'
                    : fromPayment
                        ? 'Void Items'
                        : 'Credit Note',
                styles: const PosStyles(
                    align: PosAlign.center,

                    height: PosTextSize.size2,
                    width: PosTextSize.size2,),);

            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }

            if (!fromPayment) {
              printer.text(company.state ?? "",
                  styles: const PosStyles(align: PosAlign.center),);

              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              printer.text(company.city ?? "",
                  styles: const PosStyles(align: PosAlign.center),);

              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              printer.text('Tel : ${company.telePhoneNo ?? ""}',
                  styles: const PosStyles(align: PosAlign.center),);

              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.text('TRN : ${company.taxRegistrationNo ?? ""}',
                  styles: const PosStyles(align: PosAlign.center),);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
            }

            printer.hr();

            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }

            printer.row([
              PosColumn(
                  text: fromReturned
                      ? finalOrder.postedUserName ?? ""
                      : uProvider.user.firstName!,
                  width: 6,
                  styles: const PosStyles(
                    align: PosAlign.left,
                  ),),
              PosColumn(
                  text: fromReturned
                      ? DateFormat('dd/MM/yyyy')
                          .format(DateTime.parse(finalOrder.invoiceDate?.toString() ?? DateTime.now().toIso8601String()))
                      : DateFormat('dd/MM/yyyy').format(DateTime.now()),
                  width: 6,
                  styles: const PosStyles(align: PosAlign.right),),
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }

            (!fromPayment)
                ? printer.row([
                    PosColumn(
                        text: returnedOrder != null
                            ? returnedOrder.creditNoteNo?.toString() != "" && returnedOrder.creditNoteNo?.toString() != null
                                ? "Credit Note: ${returnedOrder.creditNoteNo}"
                                : ""
                            : finalOrder.creditNoteNo?.toString() != "" && finalOrder.creditNoteNo?.toString() != null
                                ? "Credit Note: ${finalOrder.creditNoteNo}"
                                : "",
                        width: 6,
                        styles: const PosStyles(align: PosAlign.left),),
                    PosColumn(
                        text: DateFormat.jm().format(DateTime.parse(fromReturned
                            ? (finalOrder.invoiceDate?.toString() ?? DateTime.now().toIso8601String())
                            : (finalOrder.postVerifiedDate ?? DateTime.now().toIso8601String()),),),
                        width: 6,
                        styles: const PosStyles(align: PosAlign.right),),
                  ])
                : printer.row([
                    PosColumn(
                        text: isCancelledOrderFromPopup
                            ? 'Cancelled Invoice: ${finalOrder.cancelNo ?? ""}'
                            : 'Voided Invoice: ${finalOrder.pOsSale!.voidNo}',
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
                  text: 'Order No: ${finalOrder.invoiceNo ?? ""}',
                  width: 6,
                  styles: const PosStyles(
                    align: PosAlign.left,
                  ),),
              PosColumn(
                  text: fromReturned
                      ? DateFormat('dd/MM/yyyy')
                          .format(DateTime.parse(finalOrder.invoiceDate?.toString() ?? DateTime.now().toIso8601String()))
                      : DateFormat('dd/MM/yyyy').format(DateTime.parse(
                          fromPayment
                              ? (finalOrder.invoiceDate?.toString() ?? DateTime.now().toIso8601String())
                              : (returnedOrder!.postVerifiedDate ?? DateTime.now().toIso8601String()),),),
                  width: 6,
                  styles: const PosStyles(align: PosAlign.right),),
            ]);
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }

            printer.row([
              PosColumn(
                  text: (finalOrder.invoiceTypeId == '10')
                      ? 'Dine-in ${finalOrder.paxCount}P/T${finalOrder.tableMasterId?.toString() ?? ''}'
                      : (finalOrder.invoiceTypeId == '20')
                          ? 'Take Away'
                          : 'Delivery',
                  width: 6,
                  styles: const PosStyles(
                    align: PosAlign.left,
                  ),),
              PosColumn(
                  text: DateFormat.jm()
                      .format(DateTime.parse(finalOrder.invoiceDate?.toString() ?? DateTime.now().toIso8601String())),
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
                  text: 'Qty',
                  width: 1,
                  styles: const PosStyles(align: PosAlign.left),),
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
            if (fromPayment) {
              final List<OrderLine>? lines = finalOrder.salesInvoiceLines;
              for (var i = 0; i < lines!.length; i++) {
                if (double.parse(lines[i].qty?.toString() ?? "0.0") > 0.0) {
                  splitNames(printer,
                      quantity: lines[i].qty?.toString(),
                      productName: lines[i].productName,
                      preference: preference ?? "1",
                      rate: lines[i].rate.toString(),
                      total: (((double.parse(lines[i].rate?.toString() ?? "0") *
                                      double.parse(
                                          lines[i].qty?.toString() ?? "0",)) *
                                  (5 / 100)) +
                              ((double.parse(lines[i].rate?.toString() ?? "0") *
                                  double.parse(
                                      lines[i].qty?.toString() ?? "0",))))
                          .toString(),);
                  if (lines[i].damage != null) {
                    printer.row([
                      PosColumn(text: "", width: 2),
                      PosColumn(
                          text:
                              "Action : ${finalOrder.salesInvoiceLines![i].damage == "1" ? "Damage" : finalOrder.salesInvoiceLines![i].damage == "0" ? "Resell" : "Not yet started"}",
                          width: 10,),
                    ]);
                  }
                  if (preference != null &&
                      preference != Strings.defaultPreference) {
                    printer.feed(1);
                  }
                }
              }
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              if (finalOrder.reason != null) {
                printer.text('Reason: ${finalOrder.reason}',
                    styles: const PosStyles(align: PosAlign.center),);
              }
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
            } else if (returnedOrder != null) {
              final List<OrderLine>? lines =

                  returnedOrder.salesInvoiceLines;
              for (var i = 0; i < lines!.length; i++) {
                if (double.parse(lines[i].qty?.toString() ?? "0.0") > 0.0) {
                  splitNames(printer,
                      quantity: lines[i].qty?.toString(),
                      productName:
                          fromPayment ? lines[i].item : lines[i].productName,
                      preference: preference ?? "1",
                      rate: lines[i].rate?.toString(),
                      total: lines[i].netAmount?.toString(),);
                }
              }

              printer.hr();
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.row([
                PosColumn(text: 'Sub Total', width: 6),
                PosColumn(
                    text: formatNum(returnedOrder.amount.toString()),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
                PosColumn(
                    text: formatNum(returnedOrder.netAmount.toString()),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              if (finalOrder.value9 != null && finalOrder.value9 != "0") {

                printer.row([
                  PosColumn(
                      text: 'Discount ${finalOrder.value9}%',
                      width: 4,
                      styles: const PosStyles(
                        height: PosTextSize.size1,
                        width: PosTextSize.size1,
                      ),),
                  PosColumn(
                      text: "",
                      width: 8,
                      styles: const PosStyles(
                          align: PosAlign.right,
                          height: PosTextSize.size1,
                          width: PosTextSize.size1,
                          bold: true,),),
                ]);
                if (preference != null &&
                    preference != Strings.defaultPreference) {
                  printer.feed(1);
                }
              }
              printer.hr();
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              printer.row([
                PosColumn(text: 'Taxable Amount', width: 6),
                PosColumn(
                    text: "",
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
                PosColumn(
                    text: formatNum(returnedOrder.amount?.toString() ?? "0"),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              printer.row([
                PosColumn(text: 'Tax (5%)', width: 6),
                PosColumn(
                    text: "",
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
                PosColumn(
                    text: formatNum(returnedOrder.taxAmount.toString()),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.hr();
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.row([
                PosColumn(
                    text: 'GRAND TOTAL',
                    width: 4,
                    styles: const PosStyles(
                        height: PosTextSize.size1,
                        width: PosTextSize.size1,
                        bold: true,),),
                PosColumn(
                    text: formatMoney(returnedOrder.netAmount.toString()),
                    width: 8,
                    styles: const PosStyles(
                        align: PosAlign.right,
                        height: PosTextSize.size1,
                        width: PosTextSize.size1,
                        bold: true,),),
              ]);

              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(3);
              }

              printer.row([
                PosColumn(text: 'Payment Mode', width: 6),
                PosColumn(
                    text: "",
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
                PosColumn(
                    text:
                        returnedOrder.returnMode == "1" ? "Cash" : "Adjustment",
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
              ]);

              if (finalOrder.notes != null && finalOrder.notes != "") {
                if (preference != null &&
                    preference != Strings.defaultPreference) {
                  printer.feed(1);
                }
                printer.text(
                  'Notes : ${finalOrder.notes} ',
                  styles: const PosStyles(
                    align: PosAlign.center,
                    height: PosTextSize.size1,
                    width: PosTextSize.size1,
                  ),
                );

              }
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.hr(ch: '=');
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.row([
                PosColumn(
                    text: "Check Closed",
                    width: 12,
                    styles: const PosStyles(align: PosAlign.center),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.hr(ch: '=');
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.text("Amount in words: ",
                  styles: const PosStyles(align: PosAlign.left),);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.text(numInWords(returnedOrder.netAmount.toString()),
                  styles: const PosStyles(align: PosAlign.left),);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
            } else if (fromReturned == true) {
              for (var i = 0; i < finalOrder.salesInvoiceLines!.length; i++) {
                if (double.parse(
                        finalOrder.salesInvoiceLines![i].qty?.toString() ??
                            "0.0",) >
                    0.0) {
                  splitNames(printer,
                      quantity:
                          finalOrder.salesInvoiceLines![i].qty?.toString(),
                      productName: finalOrder.salesInvoiceLines![i].productName,
                      preference: preference ?? "1",
                      rate: finalOrder.salesInvoiceLines![i].rate.toString(),
                      total: finalOrder.salesInvoiceLines![i].netAmount
                          .toString(),);
                }
              }

              printer.hr();
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.row([
                PosColumn(text: 'Sub Total', width: 6),
                PosColumn(
                    text: formatNum(finalOrder.amount ?? "0"),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
                PosColumn(
                    text: formatNum(finalOrder.netAmount),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              if (finalOrder.value9 != null && finalOrder.value9 != "0") {
                printer.row([
                  PosColumn(
                      text: 'Discount ${finalOrder.value9}%',
                      width: 4,
                      styles: const PosStyles(
                        height: PosTextSize.size1,
                        width: PosTextSize.size1,
                      ),),
                  PosColumn(
                      text: "",
                      width: 8,
                      styles: const PosStyles(
                          align: PosAlign.right,
                          height: PosTextSize.size1,
                          width: PosTextSize.size1,
                          bold: true,),),
                ]);
                if (preference != null &&
                    preference != Strings.defaultPreference) {
                  printer.feed(1);
                }
              }
              printer.hr();
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              printer.row([
                PosColumn(text: 'Taxable Amount', width: 6),
                PosColumn(
                    text: "",
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
                PosColumn(
                    text: formatNum(finalOrder.amount ?? "0"),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.row([
                PosColumn(text: 'Tax (5%)', width: 6),
                PosColumn(
                    text: "",
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
                PosColumn(
                    text: formatNum(finalOrder.taxAmount.toString()),
                    width: 3,
                    styles: const PosStyles(align: PosAlign.right),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.hr();
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              printer.row([
                PosColumn(
                    text: 'GRAND TOTAL',
                    width: 4,
                    styles: const PosStyles(
                        height: PosTextSize.size1,
                        width: PosTextSize.size1,
                        bold: true,),),
                PosColumn(
                    text: formatMoney(finalOrder.netAmount),
                    width: 8,
                    styles: const PosStyles(
                        align: PosAlign.right,
                        height: PosTextSize.size1,
                        width: PosTextSize.size1,
                        bold: true,),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              if (finalOrder.returnMode != null) {
                printer.feed(1);
                if (preference != null &&
                    preference != Strings.defaultPreference) {
                  printer.feed(1);
                }
                printer.row([
                  PosColumn(text: 'Payment Mode', width: 6),
                  PosColumn(
                      text: "",
                      width: 3,
                      styles: const PosStyles(align: PosAlign.right),),
                  PosColumn(
                      text:
                          finalOrder.returnMode == "1" ? "Cash" : "Adjustment",
                      width: 3,
                      styles: const PosStyles(align: PosAlign.right),),
                ]);

              }

              if (finalOrder.notes != null && finalOrder.notes != "") {
                if (preference != null &&
                    preference != Strings.defaultPreference) {
                  printer.feed(1);
                }
                printer.text(
                  'Notes : ${finalOrder.notes} ',
                  styles: const PosStyles(
                    align: PosAlign.center,
                    height: PosTextSize.size1,
                    width: PosTextSize.size1,
                  ),
                );
                if (preference != null &&
                    preference != Strings.defaultPreference) {
                  printer.feed(1);
                }
              }
              printer.hr(ch: '=');
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.row([
                PosColumn(
                    text: "Check Closed",
                    width: 12,
                    styles: const PosStyles(align: PosAlign.center),),
              ]);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.hr(ch: '=');
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.text("Amount in words: ",
                  styles: const PosStyles(align: PosAlign.left),);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.text(numInWords(finalOrder.netAmount),
                  styles: const PosStyles(align: PosAlign.left),);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
            }
            fromPayment ? printer.hr(ch: '=', linesAfter: 1) : printer.hr();
            if (preference != null && preference != Strings.defaultPreference) {
              fromPayment ? printer.feed(3) : printer.feed(1);
            }
            if (!fromPayment) {
              final now = DateTime.now();

              final formatter = DateFormat('dd/MM/yyyy hh:mm a');
              final String timestamp = formatter.format(now);

              printer.text(timestamp,
                  styles: const PosStyles(align: PosAlign.center),
                  linesAfter: 1,);

              if (fromReturned) {
                if (preference != null &&
                    preference != Strings.defaultPreference) {
                  printer.feed(1);
                }
                printer.text(
                  'Reprinted by ${uProvider.user.firstName ?? ""} ',
                  styles: const PosStyles(
                    align: PosAlign.center,
                  ),
                );
              }
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(2);
              }

              printer.text('Thank you',
                  styles: const PosStyles(align: PosAlign.center, bold: true),);
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              if (true) {
                printer.text("Please follow us on Instagram",
                    styles: const PosStyles(align: PosAlign.center),);
              }
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
              printer.text(
                "Montaukabudhabi",
                styles: const PosStyles(align: PosAlign.center),
              );
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }

              printer.text(
                "Share your experience with Us",
                styles: const PosStyles(align: PosAlign.center),
              );

              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(2);
              }
            }
            printer.feed(1);
          }

          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
          printer.feed(2);
          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          printer.cut();
          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          printer.disconnect();
        });
      }
      if (str.isNotEmpty) {
        final String resp = str.join(",");
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: "Not connected devices : $resp",
            duration: const Duration(seconds: 3),);
      }
    } catch (e) {
      printer.disconnect();
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: "Printer Connection Failed",
        duration: const Duration(seconds: 2),);
    }
  }

  void changeLoaderMessageOnCreditNoteScreen(String str) {
    loaderMessageOnCreditScreen = str;
    notifyListeners();
  }

  @override
  void disposeValues() {
    finalOrder = null;
    setFalseForEveryOrder();
    setFalseForEveryOrderAfterReturn();
  }
}
