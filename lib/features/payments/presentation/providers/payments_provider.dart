import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart'
    show formatMoney;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/auth/data/models/devices_model.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart'
    show
        CompleteOrderData,
        OrderLine,
        Orders,
        PosAddOns,
        completeOrderDataFromJson,
        ordersFromJsonWithData;
import 'package:f2cflutter/features/payments/data/models/cash_registry_model.dart';
import 'package:f2cflutter/features/payments/payments.dart'
    show
        PaymentTabs,
        PaymentOrderModel,
        BankModel,
        DynamicPaymentModel,
        bankModelFromJson;
import 'package:f2cflutter/features/products/products.dart'
    show ProductsProvider;
import 'package:f2cflutter/features/reports/reports.dart' show CompleteReport;
import 'package:f2cflutter/shared/providers/providers.dart'
    show DisposableProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PaymentProvider extends ChangeNotifier implements DisposableProvider {
  final ApiService _provider = ApiService();

  final List<PaymentTabs> _paymentTabs = [
    PaymentTabs(status: 'Ongoing', quantity: 0, isTapped: true),
    PaymentTabs(status: 'Completed', quantity: 0, isTapped: false),
    PaymentTabs(status: 'Credit Sale', quantity: 0, isTapped: false),
    PaymentTabs(status: 'Cancelled', quantity: 0, isTapped: false),
  ];

  List<List<PaymentOrderModel>> totalOrder = [];

  List<Orders> dineIn = [];
  List<Orders> takeAway = [];
  List<Orders> delivery = [];
  List<Orders> refreshorders = [];
  List<Orders> filteredRefreshorders = [];
  bool _discountTap = false;
  double _discount = 0.0;
  List<BankModel> cardType = [];
  List<Orders> completedPayments = [];
  List<Orders> cancelledPayments = [];
  List<Orders> creditSalePayments = [];
  List<Orders> filteredCompletedPayments = [];
  List<Orders> filteredCancelledPayments = [];
  List<Orders> filteredCreditSalePayments = [];
  double netAmount = 0;
  double netAmountExcludingTip = 0;
  double subAmount = 0;
  double taxAmount = 0;
  double discAmt = 0;
  String? paymentMode;
  String cash = "0.0";
  String terminal1 = "0.0";
  String terminal2 = "0.0";
  String terminal3 = "0.0";
  String terminal4 = "0.0";
  String balance = "0.0";
  String tip = "0";
  String? terminal1CardValue;
  String? terminal2CardValue;
  String? terminal3CardValue;
  String? terminal4CardValue;
  CompleteReport? completeReport;
  CompleteReport? completeReportForPage;
  bool isReportApiLoading = false;
  bool isReportPageLoading = false;
  bool isCompletedOrdersApiLoading = false;
  bool isPaymentScreenLoading = false;
  double taxableAmountExcludingTip = 0;
  List<dynamic> priceDetails = [];
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  DateTime startDateForPayment = DateTime.now();
  DateTime endDateForPayment = DateTime.now();
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();
  TextEditingController startDateControllerForPayment = TextEditingController();
  TextEditingController endDateControllerForPayment = TextEditingController();
  bool editAfterComplete = false;
  Map<String, dynamic> tempPaymentFields = <String, dynamic>{};
  Map<dynamic, dynamic> selectedMap = <dynamic, dynamic>{};
  bool checkValue = false;
  String paymentMessage = "";
  String loaderMessageOnReportsScreen = "";
  String balc = '0';
  List<PaymentTabs> get paymentTabs {
    return _paymentTabs;
  }

  bool get getdiscountTap {
    return _discountTap;
  }

  TextEditingController cashController = TextEditingController();
  TextEditingController terminal1Controller = TextEditingController();
  TextEditingController terminal2Controller = TextEditingController();
  TextEditingController terminal3Controller = TextEditingController();
  TextEditingController terminal4Controller = TextEditingController();
  TextEditingController balanceController = TextEditingController();
  CompleteOrderData? completeSpecificData;
  List<Orders> completeSpecificServerOrders = [];
  List<OrderLine> completeSpecificServerOrderLines = [];
  List<PosAddOns> completeSpecificServerPosAddOns = [];

  Map<int, DynamicPaymentModel> paymentFields = {};
  List<BankModel> bankList = [];
  bool isBankListLoading = false;

  List<TextEditingController> bankAmountControllers = [];
  List<TextEditingController> bankCardNumberControllers = [];

  void initializeBankControllers() {
    bankAmountControllers.clear();
    bankCardNumberControllers.clear();

    for (int i = 0; i < bankList.length; i++) {
      bankAmountControllers.add(TextEditingController());
      bankCardNumberControllers.add(TextEditingController());
    }
    notifyListeners();
  }

  Future<void> fetchBankList(BuildContext context) async {
    if (isBankListLoading) return; // Prevent multiple simultaneous calls

    try {
      isBankListLoading = true;

      notifyListeners();

      final uProvider = Provider.of<UserProvider>(context, listen: false);

      final body = {
        "compid": uProvider.userData.companyid,
        "pageNumber": 1,
        "rowsPerPage": 80000,
        "startDate": null,
        "endDate": null,
        "filterValue": "",
        "flag": 0,
      };

      final Response response = await _provider.post(
        '/BankAPI/GetBankList',
        jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization': 'Bearer ${uProvider.userData.token}',
          'userid': '${uProvider.userData.userId}',
        },
      ) as Response;

      if (response.statusCode == 200) {
        bankList = bankModelFromJson(response.body)
            .where((bank) => bank.isActive == true && bank.showInPOS == true)
            .toList();

        initializeBankControllers();
      }
    } catch (e) {
      if (kDebugMode) {
        log('Error in payments provider: $e', name: 'PaymentsProvider');
      }
    } finally {
      isBankListLoading = false;
      notifyListeners();
    }
  }

  void updateAmount(int bankId, String amount) {
    if (paymentFields.containsKey(bankId)) {
      paymentFields[bankId]!.amount = amount;
      notifyListeners();
    }
  }

  void updateCardNumber(int bankId, String cardNumber) {
    if (paymentFields.containsKey(bankId)) {
      paymentFields[bankId]!.cardNumber = cardNumber;
      notifyListeners();
    }
  }

  double getTotalPaymentAmount() {
    double total = 0;
    paymentFields.forEach((_, payment) {
      total += double.tryParse(payment.amount) ?? 0;
    });
    return total;
  }

  void clearPaymentFields() {
    paymentFields.forEach((_, payment) {
      payment.amountController.clear();
      payment.cardNumberController.clear();
      payment.amount = "0.0";
      payment.cardNumber = "";
    });
    notifyListeners();
  }

  void changeLoaderOnReportPage({bool status = false}) {
    isReportPageLoading = status;
    notifyListeners();
  }

  void changeLoaderOnFetchingCompletedOrders({bool status = false}) {
    isCompletedOrdersApiLoading = status;
    notifyListeners();
  }

  void changeLoaderOnPaymentScreen({bool status = false}) {
    isPaymentScreenLoading = status;
    notifyListeners();
  }

  void discountTap() {
    _discountTap = true;
    notifyListeners();
  }

  void setDiscount(
    String? val, {
    bool viewMode = false,
    Orders? order,
    double? originalNetAmount,
    double? subAmount,
    BuildContext? context,
    String? tips,
  }) {
    tip = "0.0";
    tip = tips == ""
        ? "0.0"
        : tips ?? "0.0"; //to set tips to default or passed parameter

    _discount = val == "" || val == "0"
        ? 0
        : (double.parse(
            val.toString(),
          )); //to set discount to default or passed parameter

    // discAmount calculated but not used - kept for potential future use
    // final double discAmount = generateDoublePrecised(
    //   (double.parse(order!.amount ?? "0") * (_discount / 100)),
    //   decimalPoints,
    // );
    double finalAmt = 0;
    double finalTax = 0;
    final productsProvider =
        Provider.of<ProductsProvider>(context!, listen: false);
    final productMap = {
      for (var p in productsProvider.productsFromServer)
        p.productId.toString(): p,
    };

    for (OrderLine line in order?.salesInvoiceLines ?? []) {
      double taxRate = 0.0;
      if (line.taxPerc != null &&
          line.taxPerc!.isNotEmpty &&
          line.taxPerc != "0.0") {
        taxRate = double.tryParse(line.taxPerc!) ?? 0.0;
      } else {
        final product = productMap[line.productId.toString()];
        if (product != null && product.taxRate != null) {
          taxRate = double.parse(product.taxRate.toString());
        }
      }

      final double rate = double.parse(line.amount!);
      final double discRate =
          generateDoublePrecised((_discount / 100) * rate, decimalPoints);

      final double taxableRate =
          generateDoublePrecised(rate - discRate, decimalPoints);

      final double finaltaxableRate = taxRate > 0
          ? generateDoublePrecised(taxableRate * (taxRate / 100), decimalPoints)
          : taxableRate;

      finalTax += generateDoublePrecised(finaltaxableRate, decimalPoints);
      finalAmt += generateDoublePrecised(discRate, decimalPoints);
    }

    final double amtAfterDisc = finalAmt;
    final double tax = finalTax;
    final double res = amtAfterDisc + tax;

    setBalc((res + double.parse(tip)).toString());

    notifyListeners();
  }

  void setEmptyDiscount() {
    _discount = 0;
    notifyListeners();
  }

  String discount() {
    return _discount.toString();
  }

  String subtotal(double netAmounts) {
    subAmount = 0;
    subAmount = netAmounts;
    return generateDoublePrecised(subAmount, decimalPoints).toString();
  }

  String discountamt(double netAmounts) {
    discAmt = 0;
    discAmt = ((_discount / 100) * netAmounts);
    return generateDoublePrecised(discAmt, decimalPoints).toString();
  }

  double calculateTaxDiscounted(Orders order, BuildContext context) {
    double finalTax = 0;
    final productsProvider =
        Provider.of<ProductsProvider>(context, listen: false);
    final productMap = {
      for (var p in productsProvider.productsFromServer)
        p.productId.toString(): p,
    };

    for (OrderLine line in order.salesInvoiceLines!) {
      double taxRate = 0.0;
      if (line.taxPerc != null &&
          line.taxPerc!.isNotEmpty &&
          line.taxPerc != "0.0") {
        taxRate = double.tryParse(line.taxPerc!) ?? 0.0;
      } else {
        final product = productMap[line.productId.toString()];
        if (product != null && product.taxRate != null) {
          taxRate = double.tryParse(product.taxRate.toString()) ?? 0.0;
        }
      }

      final double rate = double.parse(line.amount!);
      final double discRate =
          generateDoublePrecised((_discount / 100) * rate, decimalPoints);
      final double taxableRate =
          generateDoublePrecised(rate - discRate, decimalPoints);
      final double finaltaxableRate = taxRate > 0
          ? generateDoublePrecised(taxableRate * (taxRate / 100), decimalPoints)
          : taxableRate;
      finalTax += generateDoublePrecised(finaltaxableRate, decimalPoints);
    }
    return finalTax;
  }

  String taxamounts(String netAmountss, Orders order, BuildContext context) {
    taxAmount = 0;

    if (_discount != 0.0) {
      final double finalTax = calculateTaxDiscounted(order, context);
      taxAmount = generateDoublePrecised(finalTax, decimalPoints);
    } else {
      final double calcTax = generateDoublePrecised(
        ((_discount / 100) * double.parse(netAmountss)),
        decimalPoints,
      );

      taxAmount = generateDoublePrecised(
        double.parse(netAmountss) - (calcTax),
        decimalPoints,
      );
    }
    return taxAmount.toString();
  }

  String discountCalc({String? netsAmount}) {
    netAmount = 0;
    final double subAmt = generateDoublePrecised(subAmount, decimalPoints);
    final double discountedAmt = generateDoublePrecised(discAmt, decimalPoints);
    final double taxedAmt = generateDoublePrecised(taxAmount, decimalPoints);
    netAmount = subAmt -
        discountedAmt +
        taxedAmt +
        double.parse(tip == "" || tip == "null" ? "0" : tip);
    balance = generateDoublePrecised(netAmount, decimalPoints).toString();

    return generateDoublePrecised(netAmount, decimalPoints).toString();
  }

  String taxableAmtCalcExcludingTip(String netAmounts) {
    taxableAmountExcludingTip = 0;

    taxableAmountExcludingTip =
        subAmount - generateDoublePrecised(discAmt, decimalPoints);
    return generateDoublePrecised(taxableAmountExcludingTip, decimalPoints)
        .toString();
  }

  void togglePMTTab(int index) {
    for (var tab in _paymentTabs) {
      tab.isTapped = false;
    }
    _paymentTabs[index].isTapped = true;
    notifyListeners();
  }

  Future<void> refreshOrders() async {
    refreshorders = [];
    refreshorders = await OrdersDao().queryCompletedOrders("3");

    for (Orders order in refreshorders) {
      order.salesInvoiceLines = await OrderLineDao()
          .queryOrderRows(order.salesInvoiceId?.toString() ?? '');

      order.salesInvoiceLines!
          .removeWhere((element) => double.parse(element.qty!) == 0.0);
    }

    filterOrders();

    notifyListeners();
  }

  void filterOrders() {
    dineIn = [];
    takeAway = [];
    delivery = [];
    final finalOngoingOrders = filteredRefreshorders.isNotEmpty
        ? filteredRefreshorders
        : refreshorders;

    for (var element in finalOngoingOrders) {
      if (element.invoiceTypeId == "100") {
        continue;
      } else if (element.invoiceTypeId == "10") {
        dineIn.add(element);
      } else if (element.invoiceTypeId == "20") {
        takeAway.add(element);
      } else if (element.invoiceTypeId!.trim() == "30") {
        delivery.add(element);
      }
    }
  }

  void sortOrders(List<Orders> orders) {
    orders.sort((a, b) {
      final adate = DateTime.parse(a.createdOn! as String);
      final bdate = DateTime.parse(b.createdOn! as String);
      return bdate.compareTo(
        adate,
      ); //to get the order other way just switch `adate & bdate`
    });
  }

  CompleteOrderData? completeData;
  List<Orders> completeServerOrders = [];

  Future<void> fetchCompletedPaymentsFromServer(
    BuildContext context, {
    String? startDate,
    String? endDate,
    String? filterValue,
  }) async {
    final uProvider = Provider.of<UserProvider>(context, listen: false);
    final String companyId = uProvider.userData.companyid.toString();

    final body = {
      "compid": companyId,
      "pageNumber": 1,
      "rowsPerPage": 80000,
      "startDate": startDate ??
          DateFormat('yyyy-MM-dd')
              .format(DateTime.now().subtract(const Duration(days: 1))),
      "endDate": endDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
      "filterValue": filterValue,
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
      if (filterValue == "pos-completed") {
        completeData = completeOrderDataFromJson(response.body);
        completedPayments = completeData!.orders ?? [];
      } else if (filterValue == "pos-cancelled") {
        completeData = completeOrderDataFromJson(response.body);
        cancelledPayments = completeData!.orders ?? [];
      } else if (filterValue == "pos-creditsale") {
        completeData = completeOrderDataFromJson(response.body);
        creditSalePayments = completeData!.orders ?? [];
      }
    }

    notifyListeners();
  }

  void setTerminalOneCardNo(String? val) {
    terminal1CardValue = val;
    notifyListeners();
  }

  void setTerminalTwoCardNo(String? val) {
    terminal2CardValue = val;
    notifyListeners();
  }

  void setTerminalThreeCardNo(String? val) {
    terminal3CardValue = val;
    notifyListeners();
  }

  void setTerminalFourCardNo(String? val) {
    terminal4CardValue = val;
    notifyListeners();
  }

  void setTips() {
    tip = "0.0";
    notifyListeners();
  }

  void changeAllControllerValues({
    String? val1,
    String? val2,
    String? val3,
    String? val4,
    String? val13,
    String? t2Value,
    required String bal,
    String? tips,
    String? t1val,
    String? t2val,
  }) {
    cash = val1 ?? "0.0";
    terminal1 = val2 ?? "0.0";
    terminal2 = val3 ?? "0.0";
    terminal3 = val4 ?? "0.0";
    terminal4 = val13 ?? "0.0";
    tip = tips == "null" ? "0.0" : tips ?? "0.0";
    balance = bal;
    balc = generateDoublePrecised(double.parse(bal), decimalPoints).toString();
    notifyListeners();
  }

  void changeTerminalValues({
    String? val1,
    String? val2,
    String? val3,
    String? val4,
    String? val13,
    String? t2Value,
    String? t1val,
    String? t2val,
  }) {
    cash = val1 ?? "0.0";
    terminal1 = val2 ?? "0.0";
    terminal2 = val3 ?? "0.0";
    terminal3 = val4 ?? "0.0";
    terminal4 = val13 ?? "0.0";
    notifyListeners();
  }

  void changeAmountValues() {
    netAmount = 0;
    taxAmount = 0;
    subAmount = 0;

    notifyListeners();
  }

  void setBalance(String bal) {
    balance = bal;
    notifyListeners();
  }

  void setBalc(String bal, {bool fromView = false}) {
    final double cash = double.parse(
      cashController.text.trim() == "" || cashController.text.trim() == "null"
          ? "0"
          : cashController.text,
    );
    final double visa = double.parse(
      terminal1Controller.text.trim() == "null" ||
              terminal1Controller.text.trim() == ""
          ? "0"
          : terminal1Controller.text,
    );
    final double master = double.parse(
      terminal2Controller.text.trim() == "null" ||
              terminal2Controller.text.trim() == ""
          ? "0"
          : terminal2Controller.text,
    );
    final double amex = double.parse(
      terminal3Controller.text.trim() == "null" ||
              terminal3Controller.text.trim() == ""
          ? "0"
          : terminal3Controller.text,
    );

    final double union = double.parse(
      terminal4Controller.text.trim() == "null" ||
              terminal4Controller.text.trim() == ""
          ? "0"
          : terminal4Controller.text,
    );

    balc = fromView //--> if orders other than ongoing
        ? bal
        : generateDoublePrecised(
            double.parse(bal) - (cash + visa + master + amex + union),
            decimalPoints,
          ).toString();

    notifyListeners();
  }

  void setAllTerminalValuesToEmpty() {
    cashController = TextEditingController(text: "");
    terminal1Controller = TextEditingController(text: "");
    terminal2Controller = TextEditingController(text: "");
    terminal3Controller = TextEditingController(text: "");
    terminal4Controller = TextEditingController(text: "");
    notifyListeners();
  }

  void displayTitleWithPricesOnly(
    NetworkPrinter printer, {
    String? title,
    String? value,
  }) {
    printer.row([
      PosColumn(text: title ?? "", width: 8),
      PosColumn(text: value ?? "", width: 4),
    ]);
  }

  void displayTitleOnly(NetworkPrinter printer, {String? title}) {
    printer.row([
      PosColumn(
        text: title ?? "",
        width: 12,
        styles: const PosStyles(bold: true),
      ),
    ]);
  }

  void displayTitleWithQuantityAndPricesWithoutSplitting(
    NetworkPrinter printer, {
    String? title,
    String? value1,
    String? value2,
  }) {
    printer.row([
      PosColumn(text: title!, width: 6),
      PosColumn(text: value1!, width: 2),
      PosColumn(text: value2!, width: 4),
    ]);
  }

  void displayTitleWithQuantityAndPrices(
    NetworkPrinter printer, {
    String? title,
    String? value1,
    String? value2,
    bool fromPrice = false,
    required String? preference,
  }) {
    final int fullLength = title!.length;

    final int splittedLength = (fullLength / 18).ceil();
    for (var k = 0; k < splittedLength; k++) {
      var str = "";
      if (k == 0 && splittedLength == 1) {
        str = title;

        fromPrice
            ? printer.row([
                PosColumn(text: " ", width: 1),
                PosColumn(text: str, width: 5),
                PosColumn(text: value1!, width: 2),
                PosColumn(text: value2!, width: 4),
              ])
            : printer.row([
                PosColumn(text: str, width: 6), //7

                PosColumn(text: value1!, width: 2),
                PosColumn(text: value2!, width: 4),
              ]);

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      } else if (k == 0) {
        str = title.substring(0, 18);
        fromPrice
            ? printer.row([
                PosColumn(text: " ", width: 1),
                PosColumn(text: str, width: 5),
                PosColumn(text: value1!, width: 2),
                PosColumn(text: value2!, width: 4),
              ])
            : printer.row([
                PosColumn(text: str, width: 6), //7

                PosColumn(text: value1!, width: 2),
                PosColumn(text: value2!, width: 4),
              ]);
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      } else {
        if (k == splittedLength - 1) {
          str = title.substring(k * 18);
          fromPrice
              ? printer.row([
                  PosColumn(text: "", width: 1),
                  PosColumn(text: str, width: 5),
                  PosColumn(text: "", width: 2),
                  PosColumn(text: "", width: 4),
                ])
              : printer.row([
                  PosColumn(text: str, width: 6), //7

                  PosColumn(text: "", width: 2),
                  PosColumn(text: "", width: 4),
                ]);

          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        } else {
          str = title.substring(k * 18, (k * 18) + 18);
          fromPrice
              ? printer.row([
                  PosColumn(text: "", width: 1),
                  PosColumn(text: str, width: 5),
                  PosColumn(text: "", width: 2),
                  PosColumn(text: "", width: 4),
                ])
              : printer.row([
                  PosColumn(text: str, width: 6), //7

                  PosColumn(text: "", width: 2),
                  PosColumn(text: "", width: 4),
                ]);
          if (preference != null && preference != Strings.defaultPreference) {
            printer.feed(1);
          }
        }
      }
    }
  }

  Future<void> printCompleteFinalReport(
    NetworkPrinter printer,
    CompleteReport completeReport, {
    required String? preference,
    String? company,
    String? name,
  }) async {
    final currentDateWithTimeParser = DateFormat('dd/MM/yyyy hh:mm a');
    final currentDateWithoutTimeParser = DateFormat('dd/MM/yyyy');

    final String yesterday = currentDateWithoutTimeParser.format(startDate);
    final String today = currentDateWithoutTimeParser.format(endDate);
    printer.text(
      "Company: ${company ?? ""} ",
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );
    printer.feed(1);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text(
      'Revenue Center Financial Report',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    printer.feed(1);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text(
      currentDateWithTimeParser.format(DateTime.now()),
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.feed(1);
    printer.hr();
    printer.feed(1);
    printer.row([
      PosColumn(text: "Date Range:", width: 3),
      PosColumn(text: "", width: 3),
      PosColumn(text: "$yesterday-$today", width: 6),
    ]);
    printer.feed(1);
    printer.hr();
    printer.feed(1);

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Gross Sales",
      value1: completeReport.salesCount.toString(),
      value2: formatMoney(completeReport.salesAmount.toString()),
    );

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Credit Sales",
      value1: completeReport.creditSaleQuantity.toString(),
      value2: formatMoney(completeReport.creditSaleAmount.toString()),
    );

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Sales Return",
      value1: completeReport.salesReturnQuantity.toString(),
      value2: formatMoney(completeReport.salesReturnAmount.toString()),
    );

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithPricesOnly(printer, title: "Allowances", value: "");

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Discount",
      value1: completeReport.discountCount.toString(),
      value2: formatMoney(completeReport.discountTotal.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithPricesOnly(
      printer,
      title: "Net Sales",
      value: formatMoney(completeReport.netSales.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Tips",
      value1: completeReport.tipsQuantity.toString(),
      value2: formatMoney(completeReport.tipsAmount.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithPricesOnly(printer, title: "Other Income", value: "");

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.feed(1);

    displayTitleOnly(
      printer,
      title: "SALES",
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithPricesOnly(
      printer,
      title: "Sales Excluding Tax",
      value: formatMoney(completeReport.salesExcludingTax.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithPricesOnly(
      printer,
      title: "Tax 5%",
      value: formatMoney(completeReport.tax5Perc.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithPricesOnly(
      printer,
      title: "Average Net Sales",
      value: completeReport.salesCount == 0
          ? "AED 0.00"
          : formatMoney(
              ((double.parse(
                        completeReport.netSales.toString(),
                      ) /
                      double.parse(completeReport.salesCount.toString()))
                  .toString()),
            ),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithPricesOnly(
      printer,
      title: "Average Gross Sales",
      value: completeReport.salesCount == 0
          ? "AED 0.00"
          : formatMoney(
              ((double.parse(
                        completeReport.salesAmount.toString(),
                      ) /
                      double.parse(completeReport.salesCount.toString()))
                  .toString()),
            ),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.feed(1);

    displayTitleOnly(
      printer,
      title: "DISCOUNTS",
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithQuantityAndPrices(
      printer,
      title: "${completeReport.discountCount}%",
      value1: completeReport.discountCount.toString(),
      value2: formatMoney(completeReport.discountTotal.toString()),
      preference: preference ?? "1",
    );

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.feed(1);

    if (completeReport.orderDineIn != null) {
      displayTitleOnly(
        printer,
        title: "DINE IN DETAILS",
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      if (completeReport.orderDineIn!.isNotEmpty) {
        for (int j = 0; j < completeReport.orderDineIn!.length; j++) {
          displayTitleWithQuantityAndPrices(
            printer,
            title:
                "${completeReport.orderDineIn![j].orderNo} - TN:${completeReport.orderDineIn![j].tableNo}",
            value1: completeReport.orderDineIn![j].noOfPersons.toString(),
            value2: formatMoney(
              completeReport.orderDineIn![j].billAmount.toString(),
            ),
            preference: preference ?? "1",
          );
        }
      }

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.feed(1);
    }

    if (completeReport.creditSaleAmount != null) {
      displayTitleOnly(
        printer,
        title: "CREDIT SALES DETAILS",
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      displayTitleWithQuantityAndPrices(
        printer,
        title: "${completeReport.customer}",
        value1: completeReport.creditSaleQuantity.toString(),
        value2: formatMoney(completeReport.creditTotal.toString()),
        preference: preference ?? "1",
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.feed(1);
    }

    displayTitleOnly(printer, title: "PAYMENT DETAILS");

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Cash",
      value1: completeReport.cashCount.toString(),
      value2: formatMoney(completeReport.cashAmount.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Returned Cash",
      value1: completeReport.returnedCashQuantity.toString(),
      value2: formatMoney(completeReport.returnedCashAmount.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Visa",
      value1: completeReport.visaCount.toString(),
      value2: formatMoney(completeReport.visaAmount.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Master",
      value1: completeReport.masterCount.toString(),
      value2: formatMoney(completeReport.masterAmount.toString()),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "AMEX",
      value1: completeReport.amexCount.toString(),
      value2: formatMoney(completeReport.amexValue?.toString() ?? "0"),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    displayTitleWithQuantityAndPricesWithoutSplitting(
      printer,
      title: "Union",
      value1: completeReport.unionCount.toString(),
      value2: formatMoney(completeReport.unionAmount.toString()),
    );

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.feed(1);

    displayTitleOnly(printer, title: "VOID ITEMS DETAILS");

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    if (completeReport.damage != null) {
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Damaged Void Items",
        value1: (completeReport.damage as String?),
        value2: formatMoney((completeReport.damageAmount as String?) ?? "0"),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }

    if (completeReport.inventory != null) {
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Inventory Void Items",
        value1: completeReport.inventory.toString(),
        value2: formatMoney(completeReport.inventoryAmount.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }

    printer.feed(1);

    displayTitleOnly(printer, title: "ORDER TYPE DETAILS");
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    if (completeReport.orderDineIn != null) {
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Dine-In Orders",
        value1: completeReport.orderDineIn!.length.toString(),
        value2: formatMoney(
          completeReport.orderDineIn!.length.toString(),
        ),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }

    if (completeReport.cancelledTotal != null) {
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Total Cancelled Orders",
        value1: completeReport.cancelledQuantity.toString(),
        value2: formatMoney(completeReport.cancelledTotal.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }

    printer.feed(1);

    displayTitleOnly(printer, title: "SALES BY CATEGORY");
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    if (completeReport.price != null) {
      completeReport.price!.forEach(
        ((dynamic element) {
          if (element.categoryType == "Main Category") {
            displayTitleWithQuantityAndPricesWithoutSplitting(
              printer,
              title: (element.categoryname as String?) ?? "",
              value1: element.quantity.toString(),
              value2: formatMoney(
                (element.netamount.toString() as String?) ?? "0.0",
              ),
            );
            if (preference != null && preference != Strings.defaultPreference) {
              printer.feed(1);
            }
          } else {
            displayTitleWithQuantityAndPrices(
              printer,
              title: (element.categoryname as String?) ?? "",
              value1: element.quantity.toString(),
              value2: formatMoney(element.netamount.toString()),
              fromPrice: true,
              preference: preference ?? "1",
            );
          }
        }),
      );
    }

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.feed(1);

    printer.text("TOP SELLING ITEMS", styles: const PosStyles(bold: true));
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    if (completeReport.topSelling != null) {
      if (completeReport.topSelling!.isNotEmpty) {
        for (int j = 0; j < completeReport.topSelling!.length; j++) {
          displayTitleWithQuantityAndPrices(
            printer,
            title: completeReport.topSelling![j].itemName ?? "",
            value1: completeReport.topSelling![j].quantity.toString(),
            value2: formatMoney(
              completeReport.topSelling![j].price.toString(),
            ),
            preference: preference ?? "1",
          );
        }
      }

      displayTitleWithQuantityAndPrices(
        printer,
        title: "TOTAL ITEMS",
        value1: completeReport.totalQuantity.toString(),
        value2: formatMoney(completeReport.totalAmount.toString()),
        preference: preference ?? "1",
      );
    }

    printer.feed(1);
    printer.hr();
    printer.feed(1);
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
      'Printed by ${name ?? ""} ',
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );
    printer.feed(2);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(2);
    }

    printer.feed(2);

    printer.cut();
    if (Platform.isWindows) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> selectStartDate(
    BuildContext context, {
    bool fromPayment = false,
  }) async {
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
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null && pickedDate != startDate) {
      if (!fromPayment) {
        startDate = pickedDate;
        startDateController.text = dateFormat.format(startDate);
      } else {
        startDateForPayment = pickedDate;
        startDateControllerForPayment.text =
            dateFormat.format(startDateForPayment);
      }
    }
    notifyListeners();
  }

  Future<void> selectEndDate(
    BuildContext context, {
    bool fromPayment = false,
  }) async {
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
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedEndDate != null && pickedEndDate != endDate) {
      if (!fromPayment) {
        endDate = pickedEndDate;
        endDateController.text = dateFormat.format(endDate);
      } else {
        endDateForPayment = pickedEndDate;
        endDateControllerForPayment.text = dateFormat.format(endDateForPayment);
      }
    }
    notifyListeners();
  }

  Future<void> generateFinalReport({required BuildContext context}) async {
    try {
      isReportPageLoading = true;
      notifyListeners();
      loaderMessageOnReportsScreen = "Generating Report...";

      final userprovider = Provider.of<UserProvider>(context, listen: false);

      final DateFormat apiDateFormat = DateFormat("yyyy-MM-dd");
      final String fromDate = apiDateFormat.format(startDate);
      final String toDate = apiDateFormat.format(endDate);

      final companyId = userprovider.userData.companyid.toString();

      final String url =
          '/ReportsAPI/GetDailySalesReport?from=$fromDate&to=$toDate&companyId=$companyId';

      debugPrint('Hitting GET API ${Uri.parse(baseFullUrl + apiUrl + url)}');

      final response = await _provider.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${userprovider.userData.token}',
          'userid': userprovider.userData.userId.toString(),
        },
      );

      if ((response.body as String).toLowerCase().contains('<!doctype html>')) {
        throw Exception(
          'Received HTML response instead of JSON. API endpoint might be incorrect or authentication failed.',
        );
      }

      if (response.statusCode == 200) {
        final responseData =
            jsonDecode(response.body as String) as Map<String, dynamic>?;

        if (responseData != null) {
          completeReportForPage = CompleteReport.fromJson(responseData);
          isReportPageLoading = false;
          notifyListeners();
        } else {
          throw Exception('No data received from server');
        }
      } else {
        debugPrint('Response status: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to load report: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error in generateFinalReport: $e');
      isReportPageLoading = false;
      notifyListeners();

      if (context.mounted) {
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Failed to generate report: ${e.toString()}',
          duration: const Duration(seconds: 2),);
      }
    }
  }

  Future<void> printAllBillFromReportsPage(
    BuildContext context,
  ) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final productsProvider =
        Provider.of<ProductsProvider>(currentContext, listen: false);
    final timeString = uProvider.timeString;
    productsProvider.changeLoaderOnUpdateAndComplete(true);
    final List<String> str = [];

    changeLoaderOnReportPage(status: true);

    try {
      const PaperSize paper = PaperSize.mm80;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);
      for (var i = 0; i < uProvider.filterdDevices.length; i++) {
        final bool deviceExists = productsProvider.deviceBillIds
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
          printCompleteFinalReport(
            printer,
            completeReportForPage!,
            company: uProvider.selectedCompany.companyName ?? "",
            name: uProvider.user.firstName,
            preference:
                (uProvider.filterdDevices[i].printPreference as String?) ?? "1",
          );
          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          printer.disconnect();
          changeLoaderOnReportPage(status: false);
        } else {
          List<DeviceStatus> deviceList = productsProvider.deviceList;
          deviceList = deviceList.map((device) {
            productsProvider.deviceList.insert(
              0,
              DeviceStatus(
                id: device.id,
                time: timeString,
                status: false,
              ),
            );
            return device;
          }).toList();
        }
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: res.msg,
          duration: const Duration(seconds: 2),);
        changeLoaderOnReportPage(status: false);
        productsProvider.changeLoaderOnUpdateAndComplete(false);
      }
      changeLoaderOnReportPage(status: false);
      productsProvider.changeLoaderOnUpdateAndComplete(false);
      if (str.isNotEmpty) {
        final String resp = str.join(",");
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Not connected devices : $resp",
          duration: const Duration(seconds: 3),);
      }
    } catch (e) {
      changeLoaderOnReportPage(status: false);
      productsProvider.changeLoaderOnUpdateAndComplete(false);
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: "Printer Connection Failed",
        duration: const Duration(seconds: 2),);
    }
  }

  Future<void> printBillFromReportsPage(
    BuildContext context, {
    required List<String> selectedData,
  }) async {
    final currentContext = context;
    final uProvider = Provider.of<UserProvider>(currentContext, listen: false);
    final productsProvider =
        Provider.of<ProductsProvider>(currentContext, listen: false);
    final timeString = uProvider.timeString;
    productsProvider.changeLoaderOnUpdateAndComplete(true);
    final List<String> str = [];

    changeLoaderOnReportPage(status: true);

    try {
      const PaperSize paper = PaperSize.mm80;
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(paper, profile);
      for (var i = 0; i < uProvider.filterdDevices.length; i++) {
        final bool deviceExists = productsProvider.deviceBillIds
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
          printSectionFinalReport(
            printer,
            selectedData,
            completeReportForPage!,
            company: uProvider.selectedCompany.companyName ?? "",
            preference:
                (uProvider.filterdDevices[i].printPreference as String?) ?? "1",
            name: uProvider.user.firstName,
          );
          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          if (Platform.isWindows) {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
          printer.disconnect();
          changeLoaderOnReportPage(status: false);
        } else {
          List<DeviceStatus> deviceList = productsProvider.deviceList;
          deviceList = deviceList.map((device) {
            productsProvider.deviceList.insert(
              0,
              DeviceStatus(
                id: device.id,
                time: timeString,
                status: false,
              ),
            );
            return device;
          }).toList();
        }
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: res.msg,
          duration: const Duration(seconds: 2),);
        changeLoaderOnReportPage(status: false);
        productsProvider.changeLoaderOnUpdateAndComplete(false);
      }
      changeLoaderOnReportPage(status: false);
      productsProvider.changeLoaderOnUpdateAndComplete(false);
      if (str.isNotEmpty) {
        final String resp = str.join(",");
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Not connected devices : $resp",
          duration: const Duration(seconds: 3),);
      }
    } catch (e) {
      changeLoaderOnReportPage(status: false);
      productsProvider.changeLoaderOnUpdateAndComplete(false);
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: "Printer Connection Failed",
        duration: const Duration(seconds: 2),);
    }
  }

  void onOrderSearch(String query, int index) {
    if (index == 0) {
      filteredRefreshorders = refreshorders
          .where(
            (e) => ((e.invoiceNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.tableNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.customerName.toString().toLowerCase())
                    .contains(query.toLowerCase())),
          )
          .toList();
    }

    if (index == 1) {
      filteredCompletedPayments = completedPayments
          .where(
            (e) => ((e.invoiceNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.tableNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.customerName.toString().toLowerCase())
                    .contains(query.toLowerCase())),
          )
          .toList();
    }

    if (index == 2) {
      filteredCreditSalePayments = creditSalePayments
          .where(
            (e) => ((e.invoiceNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.tableNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.customerName.toString().toLowerCase())
                    .contains(query.toLowerCase())),
          )
          .toList();
    }

    if (index == 3) {
      filteredCancelledPayments = cancelledPayments
          .where(
            (e) => ((e.invoiceNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.tableNo.toString().toLowerCase())
                    .contains(query.toLowerCase()) ||
                (e.customerName.toString().toLowerCase())
                    .contains(query.toLowerCase())),
          )
          .toList();
    }
    notifyListeners();
  }

  void add(
    String parentKey, {
    String? cashvalue,
    String? visavalue,
    String? mastervalue,
    String? amexvalue,
    String? unionvalue,
    String? visaNumbervalue,
    String? masterNumbervalue,
    String? amexNumbervalue,
    String? unionNumbervalue,
    String? discount,
    String? tip,
  }) {
    if (tempPaymentFields[parentKey] != null) {
      if (cashvalue != null) {
        tempPaymentFields[parentKey]["cash"] = cashvalue;
      }
      if (visavalue != null) {
        tempPaymentFields[parentKey]["visa"] = visavalue;
      }
      if (mastervalue != null) {
        tempPaymentFields[parentKey]["master"] = mastervalue;
      }
      if (amexvalue != null) {
        tempPaymentFields[parentKey]["amex"] = amexvalue;
      }
      if (unionvalue != null) {
        tempPaymentFields[parentKey]["union"] = unionvalue;
      }
      if (visaNumbervalue != null) {
        tempPaymentFields[parentKey]["visaNo"] = visaNumbervalue;
      }
      if (masterNumbervalue != null) {
        tempPaymentFields[parentKey]["masterNo"] = masterNumbervalue;
      }
      if (amexNumbervalue != null) {
        tempPaymentFields[parentKey]["amexNo"] = amexNumbervalue;
      }
      if (unionNumbervalue != null) {
        tempPaymentFields[parentKey]["unionNo"] = unionNumbervalue;
      }
      if (discount != null) {
        tempPaymentFields[parentKey]["discount"] = discount;
      }
      if (tip != null) {
        tempPaymentFields[parentKey]["tip"] = tip;
      }
    } else {
      tempPaymentFields[parentKey] = {
        "cash": cashvalue ?? "",
        "visa": visavalue ?? "",
        "master": mastervalue ?? "",
        "amex": amexvalue ?? "",
        "union": unionvalue ?? "",
        "visaNo": visaNumbervalue ?? "",
        "masterNo": masterNumbervalue ?? "",
        "amexNo": amexNumbervalue ?? "",
        "unionNo": unionNumbervalue ?? "",
        "discount": discount ?? "",
        "tip": tip ?? "",
      };
    }
  }

  void changeCheckValue(bool val) {
    checkValue = val;
    notifyListeners();
  }

  void changePaymentMessage(String str) {
    paymentMessage = str;
    notifyListeners();
  }

  void changeLoaderMessageOnReportScreen(String str) {
    loaderMessageOnReportsScreen = str;
    notifyListeners();
  }

  Future<void> printSectionFinalReport(
    NetworkPrinter printer,
    List<String> selectionData,
    CompleteReport completeReport, {
    required String? preference,
    String? company,
    String? name,
  }) async {
    final currentDateWithTimeParser = DateFormat('dd/MM/yyyy hh:mm a');
    final currentDateWithoutTimeParser = DateFormat('dd/MM/yyyy');

    final String yesterday = currentDateWithoutTimeParser.format(startDate);
    final String today = currentDateWithoutTimeParser.format(endDate);

    printer.text(
      "Company: ${company ?? ""} ",
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );
    printer.feed(1);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.text(
      'Revenue Center Financial Report',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    printer.feed(1);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.text(
      currentDateWithTimeParser.format(DateTime.now()),
      styles: const PosStyles(
        align: PosAlign.center,
      ),
    );
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }
    printer.feed(1);
    printer.row([
      PosColumn(text: "Date Range:", width: 3),
      PosColumn(text: "", width: 3),
      PosColumn(text: "$yesterday-$today", width: 6),
    ]);
    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    printer.feed(1);

    if (selectionData.contains("isGross")) {
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Gross Sales",
        value1: completeReport.salesCount.toString(),
        value2: formatMoney(completeReport.salesAmount.toString()),
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Credit Sales",
        value1: completeReport.creditSaleQuantity.toString(),
        value2: formatMoney(completeReport.creditTotal.toString()),
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Sales Return",
        value1: completeReport.salesReturnQuantity.toString(),
        value2: completeReport.salesReturnAmount.toString(),
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithPricesOnly(printer, title: "Allowances", value: "");

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Discount",
        value1: completeReport.discountCount.toString(),
        value2: formatMoney(completeReport.discountTotal.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      displayTitleWithPricesOnly(
        printer,
        title: "Net Sales",
        value: formatMoney(completeReport.netSales.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Tips",
        value1: completeReport.tipsQuantity.toString(),
        value2: formatMoney(completeReport.tipsAmount.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithPricesOnly(printer, title: "Other Income", value: "");

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.feed(1);
    }

    if (selectionData.contains("isSales")) {
      displayTitleOnly(
        printer,
        title: "SALES",
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      displayTitleWithPricesOnly(
        printer,
        title: "Sales Excluding Tax",
        value: formatMoney(completeReport.salesExcludingTax.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      displayTitleWithPricesOnly(
        printer,
        title: "Tax 5%",
        value: formatMoney(completeReport.tax5Perc.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      displayTitleWithPricesOnly(
        printer,
        title: "Average Net Sales",
        value: completeReport.salesCount == 0
            ? "AED 0.00"
            : formatMoney(
                ((double.parse(
                          completeReport.netSales.toString(),
                        ) /
                        double.parse(completeReport.salesCount.toString()))
                    .toString()),
              ),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithPricesOnly(
        printer,
        title: "Average Gross Sales",
        value: completeReport.salesCount == 0
            ? "AED 0.00"
            : formatMoney(
                ((double.parse(
                          completeReport.salesAmount.toString(),
                        ) /
                        double.parse(completeReport.salesCount.toString()))
                    .toString()),
              ),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.feed(1);
    }

    if (selectionData.contains("isDiscount")) {
      displayTitleOnly(
        printer,
        title: "DISCOUNTS",
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      if (completeReport.discount != null) {
        if ((completeReport.discount!.isNotEmpty) as bool) {
          for (int j = 0; j < (completeReport.discount!.length as num); j++) {
            if ((completeReport.discount![j].discount!) != "0") {
              displayTitleWithQuantityAndPrices(
                printer,
                title: "${completeReport.discount![j].discount}%",
                value1:
                    (completeReport.discount![j].quantity as String? ?? '0'),
                value2: formatMoney(
                    (completeReport.discount![j].total as String? ?? "0"),),
                preference: preference ?? "1",
              );
            }
          }
        }

        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
        printer.feed(1);
      }
    }

    if (selectionData.contains("isDineIn")) {
      displayTitleOnly(
        printer,
        title: "DINE IN DETAILS",
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      if (completeReport.orderDineIn!.isNotEmpty) {
        for (int j = 0; j < completeReport.orderDineIn!.length; j++) {
          displayTitleWithQuantityAndPrices(
            printer,
            title:
                "${completeReport.orderDineIn![j].orderNo} - TN:${completeReport.orderDineIn![j].tableNo}",
            value1: completeReport.orderDineIn![j].noOfPersons.toString(),
            value2: formatMoney(
              completeReport.orderDineIn![j].billAmount.toString(),
            ),
            preference: preference ?? "1",
          );
          printer.feed(1);
        }
      }

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.feed(1);
    }

    /*********************  CREDIT SALES DETAILS STARTS *********************/
    if (selectionData.contains("isCreditSales")) {
      displayTitleOnly(
        printer,
        title: "CREDIT SALES DETAILS",
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      if ((completeReport.customer!.isNotEmpty) as bool) {
        for (int j = 0; j < (completeReport.customer!.length as num); j++) {
          displayTitleWithQuantityAndPrices(
            printer,
            title: "${completeReport.customer![j].customerName}",
            value1: completeReport.customer![j].quantity.toString(),
            value2: formatMoney(
              completeReport.customer![j].total.toString(),
            ),
            preference: preference ?? "1",
          );
        }
      }

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.feed(1);
    }

    if (selectionData.contains("isPayment")) {
      displayTitleOnly(printer, title: "PAYMENT DETAILS");

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Cash",
        value1: completeReport.cash.toString(),
        value2: formatMoney(completeReport.cash.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Returned Cash",
        value1: completeReport.returnedCashQuantity.toString(),
        value2: formatMoney(completeReport.returnedCashAmount.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Visa",
        value1: completeReport.visaCount.toString(),
        value2: formatMoney(completeReport.visaAmount.toString()),
      );
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Master",
        value1: completeReport.masterCount.toString(),
        value2: formatMoney(completeReport.masterAmount.toString()),
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "AMEX",
        value1: completeReport.amexCount.toString(),
        value2: formatMoney(completeReport.amexValue.toString()),
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      displayTitleWithQuantityAndPricesWithoutSplitting(
        printer,
        title: "Union",
        value1: completeReport.unionCount.toString(),
        value2: formatMoney(completeReport.unionAmount.toString()),
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
    }

    printer.feed(1);

    if (selectionData.contains("isDamage")) {
      displayTitleOnly(printer, title: "VOID ITEMS DETAILS");

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      if (completeReport.damage != null) {
        displayTitleWithQuantityAndPricesWithoutSplitting(
          printer,
          title: "Damaged Void Items",
          value1: completeReport.damage.toString(),
          value2: formatMoney(completeReport.damageAmount.toString()),
        );
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }

      if (completeReport.inventory != null) {
        displayTitleWithQuantityAndPricesWithoutSplitting(
          printer,
          title: "Inventory Void Items",
          value1: completeReport.inventory.toString(),
          value2: formatMoney(completeReport.inventoryAmount.toString()),
        );
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
    }

    printer.feed(1);

    if (selectionData.contains("isOrdertype")) {
      displayTitleOnly(printer, title: "ORDER TYPE DETAILS");
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      if (completeReport.dineIn != null) {
        displayTitleWithQuantityAndPricesWithoutSplitting(
          printer,
          title: "Dine-In Orders",
          value1: completeReport.dineIn.toString(),
          value2: formatMoney(completeReport.dineInAmount.toString()),
        );
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
      if (completeReport.takeAway != null) {
        displayTitleWithQuantityAndPricesWithoutSplitting(
          printer,
          title: "Take Away Orders",
          value1: completeReport.takeAway.toString(),
          value2: formatMoney(completeReport.takeAwayAmount.toString()),
        );
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
      if (completeReport.delivery != null) {
        displayTitleWithQuantityAndPricesWithoutSplitting(
          printer,
          title: "Delivery Orders",
          value1: completeReport.delivery.toString(),
          value2: formatMoney(completeReport.deliveryAmount.toString()),
        );
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }

      if (completeReport.cancelledTotal != null) {
        displayTitleWithQuantityAndPricesWithoutSplitting(
          printer,
          title: "Total Cancelled Orders",
          value1: "0",
          value2: formatMoney(completeReport.cancelledTotal.toString()),
        );
        if (preference != null && preference != Strings.defaultPreference) {
          printer.feed(1);
        }
      }
    }

    printer.feed(1);

    if (selectionData.contains("isCategory")) {
      displayTitleOnly(printer, title: "SALES BY CATEGORY");
      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }

      if (completeReport.price != null) {
        completeReport.price!.forEach(
          ((dynamic element) {
            if (element.categoryType == "Main Category") {
              displayTitleWithQuantityAndPricesWithoutSplitting(
                printer,
                title: (element.categoryname as String?) ?? "",
                value1: (element.quantity.toString()),
                value2: formatMoney((element.netamount.toString())),
              );
              if (preference != null &&
                  preference != Strings.defaultPreference) {
                printer.feed(1);
              }
            } else {
              displayTitleWithQuantityAndPrices(
                printer,
                title: (element.categoryname as String?) ?? "",
                value1: (element.quantity as String?) ?? "0",
                value2: formatMoney((element.netamount as String?) ?? "0.0"),
                fromPrice: true,
                preference: preference ?? "1",
              );
            }
          }),
        );
      }

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(1);
      }
      printer.feed(1);
    }

    if (preference != null && preference != Strings.defaultPreference) {
      printer.feed(1);
    }

    if (selectionData.contains("isTopselling")) {
      printer.text("TOP SELLING ITEMS", styles: const PosStyles(bold: true));
      if (completeReport.topSelling!.isNotEmpty) {
        for (int j = 0; j < completeReport.topSelling!.length; j++) {
          displayTitleWithQuantityAndPrices(
            printer,
            title: completeReport.topSelling![j].itemName ?? "",
            value1: completeReport.topSelling![j].quantity.toString(),
            value2: formatMoney(
              completeReport.topSelling![j].price.toString(),
            ),
            preference: preference ?? "1",
          );
        }
      }

      displayTitleWithQuantityAndPrices(
        printer,
        title: "TOTAL ITEMS",
        value1: completeReport.totalQuantity.toString(),
        value2: formatMoney(completeReport.totalAmount.toString()),
        preference: preference ?? "1",
      );

      if (preference != null && preference != Strings.defaultPreference) {
        printer.feed(2);
      }

      printer.feed(2);
    }

    printer.feed(2);

    printer.cut();
    if (Platform.isWindows) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    printer.disconnect();
  }

  Future<void> openDrawerForSpecificRegistry(
    Devices device,
    String companyId,
    String userId,
    String userName,
  ) async {
    const PaperSize paper = PaperSize.mm80;
    final profile = await CapabilityProfile.load();
    final printer = NetworkPrinter(paper, profile);
    try {
      final PosPrintResult res = await printer.connect(
        device.deviceIp!,
        port: int.parse(device.devicePort!),
      );
      if (res == PosPrintResult.success) {
        final CashRegistry cashRegistry = CashRegistry(
          companyId: companyId,
          registerId: device.devicesId.toString(),
          postedDate: DateTime.now().toIso8601String(),
          postedUserId: userId,
          postedUserName: userName,
        );
        await _provider.post(
          '/POSOrder/SaveCashRegisterLog',
          cashRegistry.toJson(),
        ) as Response;

        printer.drawer();

        printer.disconnect();
      } else {
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: "Connection Failed",
          duration: const Duration(seconds: 2),
        );

        printer.disconnect();
      }
    } catch (e) {
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: "Connection Failed",
        duration: const Duration(seconds: 2),
      );

      printer.disconnect();
    }
  }

  @override
  void disposeValues() {
    cashController.dispose();
    balanceController.dispose();
    startDateController.dispose();
    endDateController.dispose();
    startDateControllerForPayment.dispose();
    endDateControllerForPayment.dispose();
    terminal1Controller.dispose();
    terminal2Controller.dispose();
    terminal3Controller.dispose();
    terminal4Controller.dispose();

    for (var controller in bankAmountControllers) {
      controller.dispose();
    }
    for (var controller in bankCardNumberControllers) {
      controller.dispose();
    }
  }

  Future<Response> savePaymentCollection(
    BuildContext context,
    Orders order,
    String notes,
  ) async {
    try {
      final uProvider = Provider.of<UserProvider>(context, listen: false);

      final List<Map<String, dynamic>> collectedBanks = [];

      if (double.parse(cash) > 0) {
        collectedBanks.add({
          "salesInvoiceId": order.salesInvoiceId,
          "bankId": 1, // Assuming 1 is cash bankId
          "amount": double.parse(cash),
          "cardNo": "",
        });
      }

      for (int i = 0; i < bankList.length; i++) {
        final String amount = bankAmountControllers[i].text.trim();
        final String cardNo = bankCardNumberControllers[i].text.trim();

        if (amount.isNotEmpty && double.parse(amount) > 0) {
          collectedBanks.add({
            "salesInvoiceId": order.salesInvoiceId,
            "bankId": bankList[i].bankId, // Get bankId from bankList
            "amount": double.parse(amount),
            "cardNo": cardNo,
          });
        }
      }

      final Map<String, dynamic> body = {
        "salesInvoiceId": order.salesInvoiceId,
        "companyId": uProvider.userData.companyid,
        "createdBy": uProvider.userData.userId,
        "notes": notes,
        "isCredit": checkValue,
        "collectionDate": DateTime.now().toIso8601String(),
        "discountedAmount": generateDoublePrecised(discAmt, decimalPoints),
        "discountAmount": generateDoublePrecised(discAmt, decimalPoints),
        "discountPerc": double.parse(discount()),
        "amount": generateDoublePrecised(subAmount, decimalPoints),
        "taxAmount": generateDoublePrecised(taxAmount, decimalPoints),
        "netAmount": generateDoublePrecised(netAmount, decimalPoints),
        "tipAmount": double.parse(tip == "" ? "0" : tip),
        "collectedBanks": collectedBanks,
      };

      final Response response = await _provider.post(
        '/SalesInvoiceAPI/SaveSalesInvoiceCollect',
        jsonEncode(body),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
          'Authorization': 'Bearer ${uProvider.userData.token}',
          'userid': '${uProvider.userData.userId}',
        },
      ) as Response;

      if (response.statusCode == 200) {
        final List<Orders> orders = ordersFromJsonWithData(response.body);
        if (orders.isNotEmpty && orders[0].messageId != "20") {
          try {
            await OrdersDao().updateStatus(order.invoiceNo.toString(), "4");

            await refreshOrders();
          } catch (e) {
            if (kDebugMode) {
              print("Error updating local DB after payment collection: $e");
            }
          }
          return response;
        }
        throw Exception('Invalid response messageId');
      } else {
        throw Exception('Failed to save payment collection');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving payment collection: $e');
      }
      rethrow;
    }
  }

  void reinitializeControllers() {
    cashController = TextEditingController();
    terminal1Controller = TextEditingController();
    terminal2Controller = TextEditingController();
    terminal3Controller = TextEditingController();
    terminal4Controller = TextEditingController();
    balanceController = TextEditingController();

    initializeBankControllers();

    notifyListeners();
  }
}
