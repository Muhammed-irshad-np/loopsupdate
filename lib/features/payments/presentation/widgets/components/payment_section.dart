
import 'package:dotted_line/dotted_line.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney;
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/auth/data/models/devices_model.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show Orders, OrdersProvider, ordersFromJsonWithData;
import 'package:f2cflutter/features/payments/payments.dart' show CardWidget;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/buttons/outline_button.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';

class PaymentSection extends StatefulWidget {

  const PaymentSection(
      {super.key,
      required this.index,
      required this.i,
      required this.order,
      required this.viewMode,
      this.isCreditNote = false,});
  final int index;
  final int i;
  final Orders order;
  final bool viewMode;
  final bool isCreditNote;

  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection> {

  bool viewMode = false;
  bool isCreditNote = false;
  Orders? order;

  @override
  void initState() {
    viewMode = widget.viewMode;
    isCreditNote = widget.isCreditNote;
    order = widget.order;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final orderProvider = Provider.of<OrdersProvider>(context, listen: false);
    final pProvider = Provider.of<ProductsProvider>(context, listen: false);
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final List<Devices> cashRegistries =
        context.read<UserProvider>().filteredCashRegistries;
    return Padding(
      padding: const EdgeInsets.only(left: 1),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * .65 - 1,
        height: MediaQuery.of(context).size.height * .93,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: Container(
                color: themeProvider.primaryColorLight,
                height: 72.sh,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0, left: 10),
                      child: Text(
                        "Order Type : ${order!.invoiceTypeId == "10" ? "Dine in" : order!.invoiceTypeId == "20" ? "TakeAway" : "Delivery"}",
                        style: kfDisplayTitleEM.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: kOutlineButton(
                            onPressed: () async {
                              final contextForUse = context;
                              if (!context.mounted) return;
                              final paymentProvider =
                                  contextForUse.read<PaymentProvider>();

                              if (viewMode != true) {
                                final Orders finalOrder = await orderProvider
                                    .getFinalOrder(widget.order, contextForUse);
                                if (!context.mounted) return;
                                await pProvider.receiptPrintWithoutStatus(
                                    contextForUse, finalOrder,
                                    omitOptions: true,
                                    taxableAmt: paymentProvider
                                        .taxableAmountExcludingTip
                                        .toString(),
                                    isCreditNote: paymentProvider.checkValue,
                                    taxAmount:
                                        paymentProvider.taxAmount.toString(),);
                              } else {
                                paymentProvider
                                            .completeSpecificServerOrders[0]
                                            .salesInvoiceLines![0]
                                            .salesInvoiceId !=
                                        order!.invoiceNo
                                    ? null
                                    : await pProvider.receiptPrintWithoutStatus(
                                        contextForUse,
                                        paymentProvider
                                            .completeSpecificServerOrders[0],
                                        netAmount: paymentProvider.netAmount
                                            .toString(),
                                        taxableAmt: paymentProvider
                                            .taxableAmountExcludingTip
                                            .toString(),
                                        taxAmount: paymentProvider.taxAmount
                                            .toString(),
                                        viewMode: true,
                                        isCreditNote: isCreditNote,
                                        omitOptions: false,);
                              }
                            },
                            height: 40.sh,
                            borderColor: (themeProvider.secondaryHeaderColor),
                            width: 120.sw,
                            title: viewMode ? "Print" : 'Print Bill',
                            titleStyle: kfDisplayTitleSB.copyWith(
                                color: themeProvider.secondaryHeaderColor,),
                          ),
                        ),
                        Visibility(
                          visible: cashRegistries.isEmpty ||
                                  isCreditNote ||
                                  order!.vflag == "5"
                              ? false
                              : true,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12.0),
                            child: kOutlineButton(
                              height: 40.sh,
                              borderColor: (themeProvider.secondaryHeaderColor),
                              width: 150.sw,
                              title: 'Open Drawer',
                              titleStyle: kfDisplayTitleSB.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                              onPressed: () async {
                                if (!context.mounted) return;
                                cashRegistries.length == 1
                                    ? await paymentProvider
                                        .openDrawerForSpecificRegistry(
                                            cashRegistries[0],
                                            userProvider.user.companyid
                                                .toString(),
                                            userProvider.user.userId.toString(),
                                            userProvider.user.firstName ?? "",)
                                    : openCashRegistryDialog(context);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            TitleSection(
                index: widget.index,
                i: widget.i,
                order: widget.order,
                viewMode: viewMode,
                creditNote: isCreditNote,),
          ],
        ),
      ),
    );
  }

  void openCashRegistryDialog(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    showDialog<void>(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext cxt) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Stack(
              children: [
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 50.sh),
                    child: Container(
                      color: themeProvider.scaffoldBackgroundColor,
                      width: MediaQuery.of(context).size.width * 0.55,
                      child: ListView(
                        children: [
                          Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.grey),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: _createDataTable(
                                context
                                    .read<UserProvider>()
                                    .filteredCashRegistries,
                                context,
                                setState,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 50.sh,
                  right: 299.sw,
                  child: GestureDetector(
                    onTap: (() {
                      Navigator.of(context).pop();
                    }),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5.0),
                      child: SvgPicture.asset(
                        'assets/svg/close-square.svg',
                        colorFilter: ColorFilter.mode(themeProvider.secondaryHeaderColor, BlendMode.srcIn),
                        height: 30,
                        width: 30,
                        allowDrawingOutsideViewBox: true,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  DataTable _createDataTable(
      List<Devices> devices, BuildContext context, Function setState,) {
    return DataTable(
      columns: _createColumns(context, devices, setState),
      rows: _createRows(devices, context, setState),
    );
  }

  List<DataColumn> _createColumns(
      BuildContext context, List<Devices> lines, Function setState,) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return [
      DataColumn(
        label: Text(
          'Device Name',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'IP',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Port',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Action',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
    ];
  }

  List<DataRow> _createRows(
      List<Devices> devices, BuildContext context, Function setState,) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    return devices
        .map(
          (device) => DataRow(
            cells: [
              DataCell(Text(
                device.deviceName ?? "",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),),
              DataCell(Text(
                device.deviceIp ?? "",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),),
              DataCell(Text(
                device.devicePort ?? "",
                style: kfDisplayTitleSB.copyWith(
                    color: themeProvider.secondaryHeaderColor,),
              ),),
              DataCell(
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(
                        themeProvider.secondaryHeaderColor,),
                  ),
                  onPressed: () async {
                    try {
                      setState(() {
                        device.message = "Processing..";
                      });

                      await paymentProvider.openDrawerForSpecificRegistry(
                          device,
                          userProvider.user.companyid.toString(),
                          userProvider.user.userId.toString(),
                          userProvider.user.firstName ?? "",);

                      if (context.mounted) {
                        setState(() {
                          device.message = "Open";
                        });
                      }
                    } catch (e) {
                      if (context.mounted) {
                        setState(() {
                          device.message = "Open";
                        });
                      }
                    }
                  },
                  child: Text(
                    device.message.toString(),
                  ),
                ),
              ),
            ],
          ),
        )
        .toList();
  }

}

class TitleSection extends StatefulWidget {
  const TitleSection(
      {super.key,
      required this.index,
      required this.i,
      required this.order,
      required this.viewMode,
      required this.creditNote,});
  final int index;
  final int i;
  final Orders order;
  final bool viewMode;
  final bool creditNote;
  @override
  State<TitleSection> createState() => _TitleSectionState();
}

class _TitleSectionState extends State<TitleSection> {
  void setvalue() {
    if (viewMode == true) {

      notesController.text = widget.order.vflag == "5"
          ? (widget.order.notes as String?) ?? ""
          : (widget.order.value7 as String?) ?? "";
    }
  }

  bool isConnecting = false;

  bool viewMode = false;
  bool isCreditNote = false;
  Orders? order;

  TextEditingController notesController = TextEditingController();

  Future<bool> validateFields() async {
    bool result = true;
    final paymentProvider = context.read<PaymentProvider>();
    final double finalAmt =
        double.parse(paymentProvider.netAmount.toStringAsFixed(decimalPoints));

    if (paymentProvider.editAfterComplete == true && viewMode == true) {
      final bool res = validateTerminals();
      if (res == true) {
        final t1 = (widget.order.value2 as String?) == "" || (widget.order.value2 as String?) == "null"
            ? 0.0
            : double.parse((widget.order.value2 as String?) ?? "0.0");
        final t2 = (widget.order.value3 as String?) == "" || (widget.order.value3 as String?) == "null"
            ? 0.0
            : double.parse((widget.order.value3 as String?) ?? "0.0");
        final t3 = (widget.order.value11 as String?) == "" || (widget.order.value11 as String?) == "null"
            ? 0.0
            : double.parse((widget.order.value11 as String?) ?? "0.0");
        final t4 = (widget.order.value1 as String?) == "" || (widget.order.value1 as String?) == "null"
            ? 0.0
            : double.parse((widget.order.value1 as String?) ?? "0.0");
        final t5 = (widget.order.value10 as String?) == "" || (widget.order.value10 as String?) == "null"
            ? 0.0
            : double.parse((widget.order.value10 as String?) ?? "0.0");

        final t13 = (widget.order.value13 as String?) == "" || (widget.order.value13 as String?) == "null"
            ? 0.0
            : double.parse((widget.order.value13 as String?) ?? "0.0");
        var total = t1 + t2 + t3 + t4 + t5 + t13;
        total = generateDoublePrecised(total, decimalPoints);
        final ter1 = double.parse(
            paymentProvider.terminal1Controller.text == "" ||
                    paymentProvider.terminal1Controller.text == "null"
                ? "0"
                : paymentProvider.terminal1Controller.text,);
        final ter2 = double.parse(
            paymentProvider.terminal2Controller.text == "" ||
                    paymentProvider.terminal2Controller.text == "null"
                ? "0"
                : paymentProvider.terminal2Controller.text,);
        final ter3 = double.parse(
            paymentProvider.terminal3Controller.text == "" ||
                    paymentProvider.terminal3Controller.text == "null"
                ? "0"
                : paymentProvider.terminal3Controller.text,);
        final ter4 = double.parse(paymentProvider.cashController.text == "" ||
                paymentProvider.cashController.text == "null"
            ? "0"
            : paymentProvider.cashController.text,);
        final ter5 = double.parse(
            paymentProvider.terminal4Controller.text == "" ||
                    paymentProvider.terminal4Controller.text == "null"
                ? "0"
                : paymentProvider.terminal4Controller.text,);
        final balance = double.parse(paymentProvider.balc);
        var currentTotal = ter1 + ter2 + ter3 + ter4 + ter5 + balance;
        currentTotal = generateDoublePrecised(currentTotal, decimalPoints);
        if (currentTotal != total) {
          SnackbarService.rawSnackbar(
              backgroundColor: Colors.red,
              message: 'Amount should match with initial value',
              duration: const Duration(seconds: 3),);
          result = false;
          return result;
        } else {
          result = true;
          return result;
        }
      } else {
        result = false;
      }
    }

    else {
      if (double.parse(paymentProvider.terminal1 == "" ||
                  paymentProvider.terminal1 == "null"
              ? "0"
              : paymentProvider.terminal1,) >
          finalAmt) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Amount in card should not be greater that Grand Total',
            duration: const Duration(seconds: 3),);
        result = false;
        return result;
      }

      if (double.parse(paymentProvider.terminal2 == ""
              ? "0"
              : paymentProvider.terminal2,) >
          finalAmt) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Amount in card should not be greater that Grand Total',
            duration: const Duration(seconds: 3),);
        result = false;
        return result;
      }

      if (double.parse(paymentProvider.terminal3 == ""
              ? "0"
              : paymentProvider.terminal3,) >
          finalAmt) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Amount in card should not be greater that Grand Total',
            duration: const Duration(seconds: 3),);
        result = false;
        return result;
      }
      if (double.parse(paymentProvider.terminal4 == ""
              ? "0"
              : paymentProvider.terminal4,) >
          finalAmt) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Amount in card should not be greater that Grand Total',
            duration: const Duration(seconds: 3),);
        result = false;
        return result;
      }
      var terminalAmount = double.parse(paymentProvider.terminal1 == ""
              ? "0"
              : paymentProvider.terminal1,) +
          double.parse(paymentProvider.terminal2 == ""
              ? "0"
              : paymentProvider.terminal2,) +
          double.parse(paymentProvider.terminal3 == ""
              ? "0"
              : paymentProvider.terminal3,) +
          double.parse(paymentProvider.terminal4 == ""
              ? "0"
              : paymentProvider.terminal4,);
      terminalAmount = generateDoublePrecised(terminalAmount, decimalPoints);
      if (terminalAmount > finalAmt) {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Amount in card should not be greater than Grand Total',
            duration: const Duration(seconds: 3),);
        result = false;
        return result;
      }

      if (terminalAmount == finalAmt) {
        if (paymentProvider.cashController.text != "" &&
            double.parse(paymentProvider.cashController.text) > 0 &&
            paymentProvider.cashController.text != "null") {
          SnackbarService.rawSnackbar(
              backgroundColor: Colors.red,
              message: 'Amount in card values matched already',
              duration: const Duration(seconds: 3),);
          result = false;
          return result;
        }
      }
    }
    return result;
  }

  bool validateTerminals() {
    bool result = true;
    final paymentProvider = context.read<PaymentProvider>();
    final double finalAmt =
        double.parse(paymentProvider.netAmount.toStringAsFixed(decimalPoints));
    if (double.parse(paymentProvider.terminal1 == "" ||
                paymentProvider.terminal1 == "null"
            ? "0"
            : paymentProvider.terminal1,) >
        finalAmt) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Amount in card should not be greater that Grand Total',
          duration: const Duration(seconds: 3),);
      result = false;
      return result;
    }

    if (double.parse(paymentProvider.terminal2 == "" ||
                paymentProvider.terminal2 == "null"
            ? "0"
            : paymentProvider.terminal2,) >
        finalAmt) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Amount in card should not be greater that Grand Total',
          duration: const Duration(seconds: 3),);
      result = false;
      return result;
    }

    if (double.parse(paymentProvider.terminal3 == "" ||
                paymentProvider.terminal3 == "null"
            ? "0"
            : paymentProvider.terminal3,) >
        finalAmt) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Amount in card should not be greater that Grand Total',
          duration: const Duration(seconds: 3),);
      result = false;
      return result;
    }

    var terminalAmount = double.parse(paymentProvider.terminal1 == "" ||
                paymentProvider.terminal1 == "null"
            ? "0"
            : paymentProvider.terminal1,) +
        double.parse(paymentProvider.terminal2 == "" ||
                paymentProvider.terminal2 == "null"
            ? "0"
            : paymentProvider.terminal2,) +
        double.parse(paymentProvider.terminal3 == "" ||
                paymentProvider.terminal3 == "null"
            ? "0"
            : paymentProvider.terminal3,) +
        double.parse(paymentProvider.terminal4 == "" ||
                paymentProvider.terminal4 == "null"
            ? "0"
            : paymentProvider.terminal4,);
    terminalAmount = generateDoublePrecised(terminalAmount, decimalPoints);
    if (terminalAmount > finalAmt) {
      SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Amount in card should not be greater than Grand Total',
          duration: const Duration(seconds: 3),
          );
      result = false;
      return result;
    }

    if (terminalAmount == finalAmt) {
      if (paymentProvider.cashController.text != "" &&
          double.parse(paymentProvider.cashController.text) > 0 &&
          paymentProvider.cashController.text != "null") {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Amount in card values matched already',
            duration: const Duration(seconds: 3),
            );
        result = false;
        return result;
      }
    }
    return result;
  }

  @override
  void initState() {
    viewMode = widget.viewMode;
    isCreditNote = widget.creditNote;
    order = widget.order;
    setvalue();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    return Padding(
      padding: const EdgeInsets.only(left: 0),
      child: Container(
        width: MediaQuery.of(context).size.width * .65,

        height: ((MediaQuery.of(context).size.height * .9) - 90.sh),
        color: themeProvider.primaryColorLight,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10.0, left: 10),
                  child: Text(
                    'Payment Modes',
                    style: kfDisplayTitleSB.copyWith(
                        color: themeProvider.secondaryHeaderColor,),
                  ),
                ),
                const Spacer(),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: CardWidget(
                isCreditNote: isCreditNote,
                index: widget.index,
                order: widget.order,
                viewMode: widget.viewMode,
                i: widget.i,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 1.0, bottom: 8),
              child: DottedLine(
                direction: Axis.horizontal,
                lineLength: double.infinity,
                lineThickness: .5,
                dashLength: 4.0,
                dashColor: themeProvider.cardColor,
                dashRadius: 0.0,
                dashGapLength: 4.0,
                dashGapColor: themeProvider.primaryColorLight,
                dashGapRadius: 0.0,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Row(

                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.45,
                    height: 50.sh,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: viewMode == true
                          ? Text(notesController.text,
                              style: kfBodyTitleR.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),)
                          : kTextInputField(
                              controller: notesController,
                              enabled: viewMode != true,
                              onChanged: (val) {},
                              cursorColour: themeProvider.secondaryHeaderColor,
                              contentPadding: const EdgeInsets.only(
                                  bottom: 0.0, top: 5.0, left: 5,),
                              capitalization: TextCapitalization.none,
                              titleStyle: kfBodyTitleR.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                              title: 'Enter Notes',),
                    ),
                  ),
                  (viewMode == true &&
                          paymentProvider.editAfterComplete == false)
                      ? const SizedBox()
                      : order!.vflag == "5" || isCreditNote
                          ? const SizedBox()
                          : Padding(
                              padding: const EdgeInsets.only(left: 12.0),
                              child: kOutlineButton(
                                  onPressed: viewMode &&
                                          paymentProvider.editAfterComplete ==
                                              false
                                      ? null
                                      : (() async {
                                          if (!context.mounted) return;
                                          await showCupertinoDialog<void>(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (cxt) {
                                              return CupertinoAlertDialog(
                                                title: const Text("Note!"),
                                                content: const Text(
                                                    "Do you want to continue?",),
                                                actions: [
                                                  CupertinoDialogAction(
                                                    onPressed: context
                                                            .read<
                                                                ProductsProvider>()
                                                            .deviceList
                                                            .isNotEmpty
                                                        ? () async {
                                                            await onSaveandPrint(
                                                                context,);
                                                          }
                                                        : null,
                                                    child: const Text("YES"),
                                                  ),
                                                  CupertinoDialogAction(
                                                    child: const Text("NO"),
                                                    onPressed: () {
                                                      Navigator.of(context).pop();
                                                    },
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        }),
                                  height: 44.sh,
                                  width: 150.sw,
                                  title: paymentProvider.editAfterComplete ==
                                              true &&
                                          viewMode == true
                                      ? "Update"
                                      : 'Save & Print',
                                  border: true,
                                  borderColor:
                                      themeProvider.secondaryHeaderColor,
                                  titleStyle: kfBodyTitleR.copyWith(
                                      color:
                                          themeProvider.secondaryHeaderColor,),),
                            ),
                ],
              ),
            ),
            widget.order.creditnoteAmount != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      "Total Returned Value:  ${formatMoney((widget.order.creditnoteAmount as String?) ?? "0")}",
                      style: TextStyle(
                          color: themeProvider.cardColor, fontSize: 16,),
                    ),
                  )
                : const SizedBox(),
            Padding(
              padding: EdgeInsets.only(top: 100.sh, right: 80.sw),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  viewMode
                      ? const SizedBox()
                      : Padding(
                          padding: const EdgeInsets.only(left: 10.0),
                          child: InkWell(
                            onTap: () {
                              confirmCredit();
                            },
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    value: paymentProvider.checkValue,
                                    onChanged: (bool? val) {

                                      confirmCredit();
                                    },
                                    checkColor: themeProvider.cardColor,
                                    activeColor: Colors.transparent,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: Text(
                                    "Credit Sale",
                                    style: TextStyle(
                                        color: themeProvider.cardColor,
                                        fontSize: 16,),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                  Text(
                    'Total: ${formatMoney(context.watch<PaymentProvider>().netAmount.toString())}',
                    style: kfDisplayTitleSB.copyWith(
                        color: themeProvider.secondaryHeaderColor,
                        fontWeight: FontWeight.bold,
                        fontSize: fsize30,),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void confirmCredit() {
    final paymentProvider = context.read<PaymentProvider>();
    showCupertinoDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (cxt) {
          return CupertinoAlertDialog(
              title: const Text("Note!"),
              content: Text(paymentProvider.checkValue
                  ? "Do you want to cancel Credit Sale?"
                  : "Do you want to confirm as Credit Sale?",),
              actions: [
                CupertinoDialogAction(
                    child: const Text("YES"),
                    onPressed: () {
                      Navigator.of(context).pop();
                      paymentProvider.changeCheckValue(
                          paymentProvider.checkValue ? false : true,);
                    },),
                CupertinoDialogAction(
                    child: const Text("NO"),
                    onPressed: () {
                      Navigator.of(context).pop();

                    },),
              ],);
        },);
  }

  Future<void> onSaveandPrint(BuildContext context) async {
    final currentContext = context;
    if (!context.mounted) return;
    final productsProvider =
        Provider.of<ProductsProvider>(currentContext, listen: false);
    final paymentProvider = currentContext.read<PaymentProvider>();
    final userProvider = Provider.of<UserProvider>(currentContext, listen: false);
    Navigator.of(currentContext).pop();

    final Orders? order1 =
        await OrdersDao().queryAllRowsByIds((widget.order.invoiceNo as String?) ?? "");
    if (!context.mounted) return;
    final bool result = order1 != null &&
        order1.vflag == "3" &&
        widget.order.invoiceTypeId == order1.invoiceTypeId &&
        (widget.order.netAmount as String?) == (order1.netAmount as String?);

    if (viewMode == false && result == false) {
      Navigator.of(currentContext).pop();
      return;
    }

    if (paymentProvider.checkValue ||
        double.parse(paymentProvider.balc.toString()) <= 0.0) {
      final res = await validateFields();
      if (!context.mounted) return;
      if (res != false) {
        try {
          paymentProvider.changeLoaderOnPaymentScreen(status: true);
          paymentProvider.changePaymentMessage(
              viewMode ? "Updating Payment Details..." : "Initiating Payment",);

          final response = await paymentProvider.savePaymentCollection(
            currentContext,
            widget.order,
            notesController.text.toString(),
          );
          if (!context.mounted) return;

          if (response.statusCode == 200) {
            ordersFromJsonWithData(response.body);
            // firstOrder not used - removed to fix unused variable warning

            await productsProvider.printFromPayment(
              order: widget.order,
              deviceIdList: productsProvider.deviceBillIds,
              userData: userProvider.userData,
              filterdDevices: userProvider.filterdDevices,
              selectedCompany: userProvider.selectedCompany,
              balance: paymentProvider.balc,
              cash: paymentProvider.cash,
              discount: paymentProvider.discAmt.toString(),
              discountPercentage: paymentProvider.discount().toString(),
              terminal1: paymentProvider.terminal1,
              terminal1CardValue: paymentProvider.terminal1CardValue,
              terminal2: paymentProvider.terminal2,
              terminal2CardValue: paymentProvider.terminal2CardValue,
              terminal3: paymentProvider.terminal3,
              terminal3CardValue: paymentProvider.terminal3CardValue,
              ter4: paymentProvider.terminal4,
              ter4CardValue: paymentProvider.terminal4CardValue,
              net: paymentProvider.netAmount.toString(),
              amtWithTax: widget.order.netAmount.toString(),
              tax: paymentProvider.taxAmount.toString(),
              amt: paymentProvider.subAmount.toString(),
              tip: paymentProvider.tip,
              taxableAmt: paymentProvider.taxableAmountExcludingTip.toString(),
            );
            if (!context.mounted) return;

            paymentProvider
                .changePaymentMessage("Payment Completed Successfully");

            Navigator.of(currentContext).pop();
          } else {
            throw Exception('Payment failed');
          }
        } catch (e) {
          paymentProvider.changePaymentMessage("Some errors!");
          SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: "Error occurred!",
            messageColor: Colors.white,
            duration: const Duration(seconds: 3),
          );
        } finally {
          paymentProvider.changeLoaderOnPaymentScreen(status: false);
        }
      }
    } else {
      paymentProvider.changeLoaderOnPaymentScreen(status: false);
      SnackbarService.rawSnackbar(
        backgroundColor: Colors.red,
        message: "Amount should be greater than or equal to grand total",
        messageColor: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }
}
