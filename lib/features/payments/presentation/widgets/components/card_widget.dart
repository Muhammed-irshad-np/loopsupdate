import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'package:provider/provider.dart';

class CardWidget extends StatefulWidget {
  const CardWidget(
      {super.key, required this.isCreditNote,
      required this.index,
      this.order,
      required this.i,
      required this.viewMode,});
  final bool isCreditNote;
  final int index;
  final int i;
  final Orders? order;
  final bool? viewMode;

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget> {

  late TextEditingController terminal1CardNoController;
  late TextEditingController terminal2CardNoController;
  late TextEditingController terminal3CardNoController;
  late TextEditingController terminal4CardNoController;
  late TextEditingController tipController;

  bool? viewMode = false;
  double received = 0;
  bool isCreditNote = false;
  double balance = 0;
  double cashAmount = 0.0;
  double terminal1 = 0.0;
  double terminal2 = 0.0;
  double terminal3 = 0.0;
  double terminal4 = 0.0;
  double tip = 0.0;
  String? terminal1CardNo;
  String? terminal2CardNo;
  String? terminal3CardNo;
  Orders? order;
  @override
  void initState() {
    super.initState();

    terminal1CardNoController = TextEditingController();
    terminal2CardNoController = TextEditingController();
    terminal3CardNoController = TextEditingController();
    terminal4CardNoController = TextEditingController();
    tipController = TextEditingController();

    order = widget.order;
    viewMode = widget.viewMode;
    isCreditNote = widget.isCreditNote;
    setControllerValues();
  }

  @override
  void dispose() {

    terminal1CardNoController.dispose();
    terminal2CardNoController.dispose();
    terminal3CardNoController.dispose();
    terminal4CardNoController.dispose();
    tipController.dispose();
    super.dispose();
  }

  Future<void> setControllerValues() async {
    final paymentProvider = context.read<PaymentProvider>();
    paymentProvider.selectedMap = {};

    paymentProvider.tempPaymentFields.forEach((key, value) {
      if (key == widget.order!.invoiceNo!) {
        paymentProvider.selectedMap = (paymentProvider.tempPaymentFields[key] as Map<dynamic, dynamic>?) ?? {};
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      paymentProvider.changeAmountValues();
      if (paymentProvider.selectedMap.isEmpty) {
        paymentProvider.changeTerminalValues(
            val1: "", val2: "", val3: "", val4: "", val13: "",);
      }
    });

    if (viewMode == true) {
      SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
        paymentProvider.editAfterComplete = false;
        paymentProvider.setBalc("0.0", fromView: true);
        paymentProvider.setDiscount((order!.value9 as String?) ?? "0.0",
            viewMode: true,
            order: order,
            originalNetAmount: double.parse((order!.netAmount as String?) ?? "0.0"),
            context: context,
            tips: (order!.value8 as String?) ?? "0.0",);

        paymentProvider.setBalc("0.0", fromView: true);
        paymentProvider.cashController.text =
            (order!.value1 as String?) == "0.0" || (order!.value1 as String?) == "null"
                ? "0"
                : (order!.value1 as String?) ?? "";
        paymentProvider.terminal1Controller.text =
            (order!.value2 as String?) == "0.0" || (order!.value2 as String?) == "null"
                ? "0"
                : (order!.value2 as String?) ?? "";
        paymentProvider.terminal2Controller.text =
            (order!.value3 as String?) == "0.0" || (order!.value3 as String?) == "null"
                ? "0"
                : (order!.value3 as String?) ?? "";
        paymentProvider.terminal3Controller.text =
            (order!.value11 as String?) == "0.0" || (order!.value11 as String?) == "null"
                ? "0"
                : (order!.value11 as String?) ?? "";
        paymentProvider.terminal4Controller.text =
            (order!.value13 as String?) == "0.0" || (order!.value13 as String?) == "null"
                ? "0"
                : (order!.value13 as String?) ?? "";
        if (isCreditNote) {
          paymentProvider.setBalc(
              generateDoublePrecised(paymentProvider.netAmount, decimalPoints)
                  .toString(),
              fromView: true,);
        } else {
          paymentProvider.balc = (order!.value10 as String?) ?? "0.0";
        }
        terminal1CardNoController.text =
            order!.value5 == null || order!.value5 == "null"
                ? ""
                : (order!.value5 as String?) ?? "";
        terminal2CardNoController.text =
            order!.value6 == null || order!.value6 == "null"
                ? ""
                : (order!.value6 as String?) ?? "";
        terminal3CardNoController.text =
            order!.value12 == null || order!.value12 == "null"
                ? ""
                : (order!.value12 as String?) ?? "";
        terminal4CardNoController.text =
            order!.value15 == null || order!.value15 == "null"
                ? ""
                : (order!.value15 as String?) ?? "";
        paymentProvider.setBalc((order!.value10 as String?) ?? "0", fromView: true);
        paymentProvider.changeAllControllerValues(
            val1: (order!.value1 as String?)?.toString() ?? "",
            val2: (order!.value2 as String?)?.toString() ?? "",
            val3: (order!.value3 as String?)?.toString() ?? "",
            val4: (order!.value11 as String?)?.toString() ?? "",
            val13: (order!.value13 as String?)?.toString() ?? "",
            tips: (order!.value8 as String?)?.toString() ?? "",
            bal: isCreditNote
                ? generateDoublePrecised(
                        paymentProvider.netAmount, decimalPoints,)
                    .toString()
                : (order!.value10 as String?) ?? "0",);

        paymentProvider.setTerminalOneCardNo(order!.value5 as String?);
        paymentProvider.setTerminalTwoCardNo(order!.value6 as String?);
        paymentProvider.setTerminalThreeCardNo(order!.value12 as String?);
        paymentProvider.editAfterComplete = true;

      });
    } else if (paymentProvider.selectedMap.isNotEmpty) {

      WidgetsBinding.instance.addPostFrameCallback((_) {
        paymentProvider.editAfterComplete = true;
        paymentProvider.cashController.text =
            (paymentProvider.selectedMap["cash"] as String?) ?? "";
        paymentProvider.terminal1Controller.text =
            (paymentProvider.selectedMap["visa"] as String?) ?? "";
        paymentProvider.terminal2Controller.text =
            (paymentProvider.selectedMap["master"] as String?) ?? "";
        paymentProvider.terminal3Controller.text =
            (paymentProvider.selectedMap["amex"] as String?) ?? "";
        paymentProvider.terminal4Controller.text =
            (paymentProvider.selectedMap["union"] as String?) ?? "";
        terminal1CardNoController.text =
            (paymentProvider.selectedMap["visaNo"] as String?) ?? "";
        terminal2CardNoController.text =
            (paymentProvider.selectedMap["masterNo"] as String?) ?? "";
        terminal3CardNoController.text =
            (paymentProvider.selectedMap["amexNo"] as String?) ?? "";
        terminal4CardNoController.text =
            (paymentProvider.selectedMap["unionNo"] as String?) ?? "";

        paymentProvider.setDiscount(
            (paymentProvider.selectedMap["discount"] as String?) ?? "0.0",
            order: order,
            originalNetAmount: double.tryParse(widget.order!.netAmount) ?? 0.0,
            context: context,
            tips: (paymentProvider.selectedMap["tip"] as String?) ?? "0.0",);
        paymentProvider.changeTerminalValues(
          val1: paymentProvider.selectedMap["cash"] as String?,
          val2: paymentProvider.selectedMap["visa"] as String?,
          val3: paymentProvider.selectedMap["master"] as String?,
          val4: paymentProvider.selectedMap["amex"] as String?,
          val13: paymentProvider.selectedMap["union"] as String?,
        );
        paymentProvider
            .setTerminalOneCardNo(paymentProvider.selectedMap["visaNo"] as String?);
        paymentProvider
            .setTerminalTwoCardNo(paymentProvider.selectedMap["masterNo"] as String?);
        paymentProvider
            .setTerminalThreeCardNo(paymentProvider.selectedMap["amexNo"] as String?);
        paymentProvider
            .setTerminalFourCardNo(paymentProvider.selectedMap["unionNo"] as String?);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {

        paymentProvider.editAfterComplete = true;
        paymentProvider.cashController.text =
            viewMode == true ? (order!.value1 as String?) ?? "" : "";
        paymentProvider.terminal1Controller.text = "";
        paymentProvider.terminal2Controller.text = "";
        paymentProvider.terminal3Controller.text = "";
        paymentProvider.terminal4Controller.text = "";
        paymentProvider.terminal1 = "0";
        paymentProvider.terminal2 = "0";
        paymentProvider.terminal3 = "0";
        paymentProvider.terminal4 = "0";
        paymentProvider.terminal1CardValue = "";
        paymentProvider.terminal2CardValue = "";
        paymentProvider.terminal3CardValue = "";
        paymentProvider.terminal4CardValue = "";
        paymentProvider.cash = "0";
        tipController.text = "";
        paymentProvider.balanceController =
            TextEditingController(text: paymentProvider.balance);

        paymentProvider.setDiscount("0",
            tips: "0",
            order: order,
            originalNetAmount: double.tryParse(order!.netAmount) ?? 0.0,
            context: context,);
        paymentProvider.setBalance(order!.netAmount.toString());

        cashAmount = double.parse(paymentProvider.cash);
        terminal1 = double.parse(paymentProvider.terminal1);
        terminal2 = double.parse(paymentProvider.terminal2);
        terminal3 = double.parse(paymentProvider.terminal3);
        terminal4 = double.parse(paymentProvider.terminal4);
        balance = double.parse(paymentProvider.balance);
        tip = double.parse(paymentProvider.tip);
        paymentProvider.setTerminalOneCardNo("");
        paymentProvider.setTerminalTwoCardNo("");
        paymentProvider.setTerminalThreeCardNo("");

        paymentProvider.changeAllControllerValues(
            val1: cashAmount.toString(),
            val2: terminal1.toString(),
            val3: terminal2.toString(),
            val4: terminal3.toString(),
            val13: terminal4.toString(),
            tips: tip.toString(),
            bal: generateDoublePrecised(balance, decimalPoints).toString(),);
        paymentProvider.setEmptyDiscount();

      });
    }
  }

  void checkBalance() {
    final paymentProvider = context.read<PaymentProvider>();

    cashAmount = paymentProvider.cashController.text.isEmpty
        ? 0.0
        : double.parse(paymentProvider.cashController.text);

    double bankTotal = 0.0;
    for (int i = 0; i < paymentProvider.bankAmountControllers.length; i++) {
      final amount = paymentProvider.bankAmountControllers[i].text.isEmpty
          ? 0.0
          : double.parse(paymentProvider.bankAmountControllers[i].text);
      bankTotal += amount;
    }

    setState(() {
      balance =
          generateDoublePrecised(paymentProvider.netAmount, decimalPoints) -
              cashAmount -
              bankTotal;

      paymentProvider.balanceController.text =
          generateDoublePrecised(balance, decimalPoints).toString();
    });

    paymentProvider.changeAllControllerValues(
      val1: cashAmount.toString(),
      bal: paymentProvider.balanceController.text,
      tips: paymentProvider.tip.toString(),
    );
    paymentProvider.setBalance(paymentProvider.balanceController.text);
  }

  bool checkEnable() {
    final paymentProvider = context.read<PaymentProvider>();
    if (viewMode == true) {
      final t1 = (order?.value2 as String?) == "" || (order?.value2 as String?) == "null"
          ? 0.0
          : double.parse((order?.value2 as String?) ?? "0.0");
      final t2 = (order?.value3 as String?) == "" || (order?.value3 as String?) == "null"
          ? 0.0
          : double.parse((order?.value3 as String?) ?? "0.0");
      final t3 = (order?.value11 as String?) == "" || (order?.value11 as String?) == "null"
          ? 0.0
          : double.parse((order?.value11 as String?) ?? "0.0");
      final total = t1 + t2 + t3;
      if (total > 0.0) {
        paymentProvider.editAfterComplete = true;
        return true;
      } else {
        return false;
      }

    } else {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final themeProvider = context.read<ThemeProvider>().currentTheme;

    return Column(
      children: [

        Row(
          children: [
            SizedBox(
              width: 70.sw,
              child: Text(
                "Cash",
                style: kfBodyTitleSB.copyWith(
                    color: themeProvider.secondaryHeaderColor,),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 44.sw),
              child: Container(
                height: 60.sh,
                width: 286.sw,
                color: themeProvider.scaffoldBackgroundColor,
                child: Center(
                  child: kTextInputField(
                      controller: paymentProvider.cashController,
                      fillColor: themeProvider.scaffoldBackgroundColor,
                      cursorColour: themeProvider.secondaryHeaderColor,
                      enabled: !paymentProvider.checkValue,
                      keyboard:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        decimalPoints == 2
                            ? FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+\.?\d{0,2}'),)
                            : FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+\.?\d{0,3}'),),
                      ],
                      onChanged: (val) {
                        checkBalance();
                        paymentProvider.add((order!.invoiceNo as String?) ?? "", cashvalue: val);
                      },
                      titleStyle: kfDisplayTitleM.copyWith(
                          color: themeProvider.cardColor,),
                      title: 'Enter amount',),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 27.0),
              child: Container(
                height: 60.sh,
                width: 140.sw,
                color: themeProvider.scaffoldBackgroundColor,
                child: Center(
                  child: kTextInputField(
                      controller: paymentProvider.balanceController,
                      enabled: false,
                      fillColor: themeProvider.scaffoldBackgroundColor,
                      cursorColour: themeProvider.secondaryHeaderColor,
                      keyboard: TextInputType.number,
                      titleStyle: kfDisplayTitleM.copyWith(
                          color: themeProvider.cardColor,),
                      title: 'Balance ${paymentProvider.balc}',),
                ),
              ),
            ),
          ],
        ),

        ...paymentProvider.bankList.asMap().entries.map((entry) {
          final int index = entry.key;
          final bank = entry.value;
          return Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              children: [

                SizedBox(
                  width: 70.sw,
                  child: Text(
                    bank.accountTitle,
                    style: kfBodyTitleSB.copyWith(
                        color: themeProvider.secondaryHeaderColor,),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.only(left: 44.sw),
                  child: Container(
                    height: 60.sh,
                    width: 286.sw,
                    color: themeProvider.scaffoldBackgroundColor,
                    child: Center(
                      child: kTextInputField(
                          controller:
                              paymentProvider.bankAmountControllers[index],
                          enabled: !paymentProvider.checkValue,
                          fillColor: themeProvider.scaffoldBackgroundColor,
                          cursorColour: themeProvider.secondaryHeaderColor,
                          keyboard: const TextInputType.numberWithOptions(
                              decimal: true,),
                          inputFormatters: [

                          ],
                          onChanged: (val) {
                            checkBalance();
                            paymentProvider.add(
                              (order!.invoiceNo as String?) ?? "",

                            );
                          },
                          titleStyle: kfDisplayTitleM.copyWith(
                              color: themeProvider.cardColor,),
                          title: 'Enter amount',),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(left: 27.0),
                  child: Container(
                    height: 60.sh,
                    width: 140.sw,
                    color: themeProvider.scaffoldBackgroundColor,
                    child: Center(
                      child: kTextInputField(
                          controller:
                              paymentProvider.bankCardNumberControllers[index],
                          enabled: !paymentProvider.checkValue,
                          fillColor: themeProvider.scaffoldBackgroundColor,
                          cursorColour: themeProvider.secondaryHeaderColor,
                          keyboard: TextInputType.visiblePassword,
                          maxLength: 10,
                          enabledColor: themeProvider.primaryColor,
                          onChanged: (val) {

                          },
                          titleStyle: kfDisplayTitleM.copyWith(
                              color: themeProvider.cardColor,),
                          title: 'Card Number',),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),

      ],
    );
  }
}
