import 'dart:developer';

import 'package:dotted_line/dotted_line.dart';
import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/buttons/solid_button.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class OrderDetails extends StatefulWidget {
  const OrderDetails(
      {super.key, required this.index,
      required this.i,
      required this.order,
      required this.viewMode,
      this.isCreditNote = false,
      this.fromOngoing = false,});
  final int index;
  final int i;
  final Orders order;
  final bool viewMode;
  final bool isCreditNote;
  final bool fromOngoing;

  @override
  State<OrderDetails> createState() => _OrderDetailsState();
}

class _OrderDetailsState extends State<OrderDetails> {

  bool viewMode = false;
  bool isCreditNote = false;
  bool fromOngoing = false;

  Future<void> _showTipDialog() async {
    final TextEditingController tipController = TextEditingController();
    if (context.read<PaymentProvider>().tip != "0.0") {
      tipController.text = context.read<PaymentProvider>().tip;
    }
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Add Tip',
                    style: kfLargeTitleM.copyWith(
                      color: themeProvider.secondaryHeaderColor,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: Icon(
                        Icons.disabled_by_default_outlined,
                        color: themeProvider.secondaryHeaderColor,
                        size: 30,
                      ),),
                ],
              ),
              Divider(
                color: themeProvider.secondaryHeaderColor,
                thickness: 1,
              ),
            ],
          ),
          backgroundColor: themeProvider.primaryColorDark,
          content: Builder(builder: (context) {
            return StatefulBuilder(builder: (context, setState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                      height: 60.sh,
                      width: 240.sw,
                      child: kTextInputField(
                        controller: tipController,
                        fillColor: themeProvider.scaffoldBackgroundColor,
                        cursorColour: themeProvider.secondaryHeaderColor,
                        keyboard: const TextInputType.numberWithOptions(
                            decimal: true,),
                        enabledColor: themeProvider.primaryColor,
                        inputFormatters: [
                          decimalPoints == 2 //-->restrict to 2/3 decimal points
                              ? FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}'),)
                              : FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,3}'),),
                        ],
                        autoFocus: true,
                        title: "Add tips",
                        titleStyle: kfDisplayTitleM.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),),
                ],
              );
            },);
          },),
          actions: [
            Divider(
              color: themeProvider.secondaryHeaderColor,
              thickness: 1,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                kSolidButton(
                    onPress: () {
                      final paymentProvider = context.read<PaymentProvider>();

                      paymentProvider.setDiscount(paymentProvider.discount(),
                          order: widget.order,
                          originalNetAmount:
                              double.tryParse(widget.order.netAmount) ?? 0.0,
                          context: context,
                          tips: tipController.text,);
                      context.read<PaymentProvider>().add(
                          (widget.order.invoiceNo as String?) ?? "",
                          tip: tipController.text,);

                      context.read<PaymentProvider>().add(
                          (widget.order.invoiceNo as String?) ?? "",
                          discount: paymentProvider.discount(),);
                      Navigator.of(context).pop();
                    },
                    height: 60.sh,
                    width: 120.sw,
                    title: "Done",
                    backgroundColor: themeProvider.secondaryHeaderColor,
                    titleStyle: kfDisplayTitleSB.copyWith(
                        color: themeProvider.primaryColor,),),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _showDiscountDialog() async {
    final paymentProvider = context.read<PaymentProvider>();
    final TextEditingController discountController = TextEditingController();
    if (paymentProvider.discount() != "0.0") {
      discountController.text = paymentProvider.discount();
    }

    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'Add Discount %',
                    style: kfLargeTitleM.copyWith(
                      color: themeProvider.secondaryHeaderColor,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: Icon(
                        Icons.disabled_by_default_outlined,
                        color: themeProvider.secondaryHeaderColor,
                        size: 30,
                      ),),
                ],
              ),
              Divider(
                color: themeProvider.secondaryHeaderColor,
                thickness: 1,
              ),
            ],
          ),
          backgroundColor: themeProvider.primaryColorDark,
          content: Builder(builder: (context) {
            return StatefulBuilder(builder: (context, setState) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                      height: 60.sh,
                      width: 240.sw,
                      child: kTextInputField(
                        controller: discountController,
                        fillColor: themeProvider.scaffoldBackgroundColor,
                        cursorColour: themeProvider.secondaryHeaderColor,
                        autoFocus: true,
                        keyboard: const TextInputType.numberWithOptions(
                            decimal: true,),
                        inputFormatters: [
                          decimalPoints == 2
                              ? FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}'),)
                              : FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,3}'),),
                        ],
                        enabledColor: themeProvider.primaryColor,
                        title: "Add Discount",
                        titleStyle: kfDisplayTitleM.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),),
                ],
              );
            },);
          },),
          actions: [
            Divider(
              color: themeProvider.secondaryHeaderColor,
              thickness: 1,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                kSolidButton(
                    onPress: () {

                      paymentProvider.setDiscount(discountController.text,
                          order: widget.order,
                          originalNetAmount:
                              double.tryParse(widget.order.netAmount) ?? 0.0,
                          context: context,
                          tips: paymentProvider.tip,);

                      paymentProvider.add((widget.order.invoiceNo as String?) ?? "",
                          discount: discountController.text,);
                      paymentProvider.add((widget.order.invoiceNo as String?) ?? "",
                          tip: paymentProvider.tip,);
                      Navigator.of(context).pop();
                    },
                    height: 60.sh,
                    width: 120.sw,
                    title: "Done",
                    backgroundColor: themeProvider.secondaryHeaderColor,
                    titleStyle: kfDisplayTitleSB.copyWith(
                        color: themeProvider.primaryColor,),),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    log("initState");
    viewMode = widget.viewMode;
    isCreditNote = widget.isCreditNote;
    fromOngoing = widget.fromOngoing;
    if (viewMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        fetchSpecificOrderData();
      });
    }
    super.initState();
  }

  Future<void> fetchSpecificOrderData() async {

  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.read<PaymentProvider>();
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return SizedBox(
      width: MediaQuery.of(context).size.width * .35,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 75.sh,
            color: themeProvider.primaryColorLight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding:
                      EdgeInsets.only(left: 24.sw, top: 16.sh, bottom: 10.sh),
                  child: SizedBox(
                    width: 120.sw,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order Number",
                          style: kfSmallerTitleL.copyWith(
                              color: themeProvider.secondaryHeaderColor,),
                        ),
                        Text(
                          widget.order.invoiceNo.toString(),
                          style: kfDisplayTitleM.copyWith(
                              color: themeProvider.hintColor,),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 16.sh, bottom: 10.sh),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Invoice No",
                        style: kfSmallerTitleL.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                      Text(
                        "#${widget.order.invoiceNo ?? ""}",
                        style: kfDisplayTitleM.copyWith(
                            color: themeProvider.hintColor,),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.only(left: 24.sw, top: 16.sh, right: 24.sw),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Customer",
                        style: kfSmallerTitleL.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                      Text(
                        widget.order.customerName.toString(),
                        style: kfDisplayTitleM.copyWith(
                            color: themeProvider.hintColor,),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding:
                EdgeInsets.only(bottom: 2, left: 16.sw, top: 4, right: 16.sw),
            child: viewMode
                ? Row(
                    children: [
                      Text(
                        "Total Items :${paymentProvider.completeSpecificServerOrderLines.length.toString()}",
                        style: kfDisplayTitleSB.copyWith(
                            color: themeProvider.hintColor,),
                      ),
                      const Spacer(),
                      Text(
                        "${DateFormat('dd/MM/yyyy').format(DateTime.parse(widget.order.invoiceDate.toString()))} ${widget.order.orderTime}",
                        style: kfDisplayTitleSB.copyWith(
                            color: themeProvider.hintColor,),
                      ),
                    ],
                  )
                : widget.order.salesInvoiceLines != null
                    ? Row(
                        children: [
                          Text(
                            "Total Items :${widget.order.salesInvoiceLines!.length.toString()}",
                            style: kfDisplayTitleSB.copyWith(
                                color: themeProvider.hintColor,),
                          ),
                          const Spacer(),
                          Text(
                            "${DateFormat('dd/MM/yyyy').format(DateTime.parse(widget.order.invoiceDate.toString()))} ${widget.order.orderTime}",
                            style: kfDisplayTitleSB.copyWith(
                                color: themeProvider.hintColor,),
                          ),
                        ],
                      )
                    : const Text(''),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(left: 10.0, right: 8),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * .37,
                  width: double.infinity,
                  child: ListView.builder(
                      itemCount: widget.order.salesInvoiceLines!.length,
                      itemBuilder: (context, x) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0, bottom: 8),
                          child: Container(
                            color: themeProvider.highlightColor,
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0, top: 8),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 5, right: 5,),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            widget.order.salesInvoiceLines![x]
                                                .productName
                                                .toString(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: kfDisplayTitleSB.copyWith(
                                                color: themeProvider
                                                    .secondaryHeaderColor,),
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          double.parse(widget.order
                                                  .salesInvoiceLines![x].qty!,)
                                              .toStringAsFixed(0),
                                          style: kfDisplayTitleSB.copyWith(
                                              color: themeProvider
                                                  .secondaryHeaderColor,),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 5.0),
                                    child: Text(
                                      formatMoney(widget
                                          .order.salesInvoiceLines![x].amount
                                          .toString(),),
                                      style: kfSmallerTitleL.copyWith(
                                          color: themeProvider
                                              .scaffoldBackgroundColor,),
                                    ),
                                  ),
                                  widget.order.salesInvoiceLines![x].remarks !=
                                          null
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 5.0,),
                                          child: Text(
                                            widget.order.salesInvoiceLines![x]
                                                .remarks
                                                .toString(),
                                            style: kfSmallerTitleL.copyWith(
                                                color: themeProvider
                                                    .scaffoldBackgroundColor,),
                                          ),
                                        )
                                      : const SizedBox(),
                                  addOnWidget(x),
                                ],
                              ),
                            ),
                          ),
                        );
                      },),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 16),
            child: Column(
              children: [
                Divider(
                  height: 1,
                  color: themeProvider.highlightColor,
                ),
                SizedBox(
                  height: 10.sh,
                ),
                Row(
                  children: [
                    context.read<UserProvider>().discountVisible == false &&
                            fromOngoing
                        ? const SizedBox()
                        : GestureDetector(
                            onTap: viewMode == true
                                ? null
                                : (() async {

                                    await _showDiscountDialog();
                                    setState(() {});
                                  }),
                            child: Container(
                              height: 50.sd,
                              width: 195.sw,
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(2.sd)),
                                color: themeProvider.highlightColor,
                              ),
                              child: Padding(
                                padding: EdgeInsets.only(left: 20.sw, top: 2),
                                child: Row(
                                  children: [
                                    Text(
                                      'Discount',
                                      style: kfDisplayTitleSB.copyWith(
                                          color: themeProvider.cardColor,),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 15),
                                      child: Text(
                                        viewMode == true
                                            ? "${widget.order.value9 ?? "0"} %"
                                            : "${context
                                                    .read<PaymentProvider>()
                                                    .discount()}%",
                                        style: kfSmallTitleR.copyWith(
                                            color: themeProvider
                                                .secondaryHeaderColor,),
                                      ),
                                    ),
                                    const Spacer(),
                                    context
                                                .watch<PaymentProvider>()
                                                .getdiscountTap ==
                                            true
                                        ? Icon(
                                            Icons.chevron_right_sharp,
                                            color: themeProvider
                                                .secondaryHeaderColor,
                                            size: 30.sd,
                                          )
                                        : Icon(
                                            Icons.expand_less,
                                            color: themeProvider
                                                .secondaryHeaderColor,
                                            size: 20.sd,
                                          ),
                                  ],
                                ),
                              ),
                            ),),
                    GestureDetector(
                        onTap: viewMode == true
                            ? null
                            : (() async {
                                await _showTipDialog();
                              }),
                        child: Padding(
                          padding: EdgeInsets.only(left: 10.sw),
                          child: Container(
                            height: 50.sd,
                            width: 195.sw,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(2.sd)),
                              color: themeProvider.highlightColor,
                            ),
                            child: Padding(
                              padding: EdgeInsets.only(left: 20.sw, top: 2),
                              child: Row(
                                children: [
                                  Text(
                                    'Tips',
                                    style: kfDisplayTitleSB.copyWith(
                                        color: themeProvider.cardColor,),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 15),
                                    child: Text(
                                      viewMode == true
                                          ? (widget.order.value8 as String?) ?? ""
                                          : context.read<PaymentProvider>().tip,
                                      style: kfSmallTitleR.copyWith(
                                          color: themeProvider
                                              .secondaryHeaderColor,),
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.chevron_right_sharp,
                                    color: themeProvider.secondaryHeaderColor,
                                    size: 30.sd,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(top: 8, right: 8.sw),
                  child: Container(
                    height: 160.sd,

                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(3)),
                      color: themeProvider.highlightColor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Row(children: [
                            Text(
                              'Subtotal',
                              style: kfSmallerTitleL.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                            const Spacer(),
                            Text(
                              widget.order.vflag == "4"
                                  ? (context.read<PaymentProvider>().subtotal(
                                      (double.parse(
                                          widget.order.amount ?? "0",)),))
                                  : (context.read<PaymentProvider>().subtotal(
                                      (double.parse(widget.order.amount ??
                                          widget.order.netAmount,)),)),
                              style: kfSmallerTitleLight.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                          ],),
                          Row(children: [
                            Text(
                              'Discount',
                              style: kfSmallerTitleL.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                            const Spacer(),
                            Text(
                              widget.order.vflag == "4"
                                  ? (context
                                      .read<PaymentProvider>()
                                      .discountamt((double.parse(
                                              widget.order.netAmount,) -
                                          double.parse(
                                              widget.order.taxAmount,)),))
                                  : (context
                                      .read<PaymentProvider>()
                                      .discountamt((double.parse(
                                              widget.order.netAmount,) -
                                          double.parse(
                                              widget.order.taxAmount,)),)),
                              style: kfSmallerTitleLight.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                          ],),
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0, bottom: 8),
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
                          Row(children: [
                            Text(
                              'Taxable Amount',
                              style: kfSmallerTitleL.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                            const Spacer(),
                            Text(
                              widget.order.vflag == "4"
                                  ? formatMoney(context
                                      .read<PaymentProvider>()
                                      .taxableAmtCalcExcludingTip(
                                          widget.order.netAmount.toString(),),)
                                  : formatMoney(context
                                      .read<PaymentProvider>()
                                      .taxableAmtCalcExcludingTip(
                                          widget.order.netAmount.toString(),),),
                              style: kfSmallerTitleLight.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                          ],),
                          Row(children: [
                            Text(
                              'Tax 5 %',
                              style: kfSmallerTitleL.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                            const Spacer(),
                            Text(
                              (context.read<PaymentProvider>().taxamounts(
                                  widget.order.vflag == "4"
                                      ? widget.order.taxAmount.toString()
                                      : widget.order.taxAmount.toString(),
                                  widget.order,
                                  context,)),
                              style: kfSmallerTitleLight.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                          ],),
                          SizedBox(
                            height: 5.sd,
                          ),
                          Row(children: [
                            Text(
                              'Tips',
                              style: kfSmallerTitleL.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                            const Spacer(),
                            Text(
                              context.read<PaymentProvider>().tip,
                              style: kfSmallerTitleLight.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                          ],),
                          SizedBox(
                            height: 3.sd,
                          ),
                          Padding(
                            padding: EdgeInsets.only(bottom: 5.sd, top: 2.sd),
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
                          Row(children: [
                            Text(
                              'Grand Total',
                              style: kfSmallerTitleL.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                            const Spacer(),
                            Text(
                              formatMoney(context
                                  .read<PaymentProvider>()
                                  .discountCalc(
                                      netsAmount:
                                          widget.order.netAmount.toString(),),),
                              style: kfSmallerTitleLight.copyWith(
                                  color: themeProvider.cardColor,),
                            ),
                          ],),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Row addOnWidget(int x) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.order.salesInvoiceLines![x].addOn == null
                ? const SizedBox()
                : widget.order.salesInvoiceLines![x].addOn!.isNotEmpty
                    ? (widget.order.salesInvoiceLines![x].addOn!.length == 1 &&
                            ((widget.order.salesInvoiceLines![x].addOn![0]
                                .productName as String?) ?? "").contains("dummy"))
                        ? const SizedBox()
                        : Text(
                            ' Add on',
                            style: kfSmallerTitleL.copyWith(
                              fontSize: 15.sf,
                              color: themeProvider.cardColor,
                            ),
                          )
                    : const SizedBox(),
            widget.order.salesInvoiceLines![x].addOn == null
                ? const SizedBox()
                : widget.order.salesInvoiceLines![x].addOn!.isNotEmpty
                    ? (widget.order.salesInvoiceLines![x].addOn!.length == 1 &&
                            ((widget.order.salesInvoiceLines![x].addOn![0]
                                .productName as String?) ?? "").contains("dummy"))
                        ? const SizedBox()
                        : SizedBox(
                            width: MediaQuery.of(context).size.width * .285,
                            height: (15 *
                                    (widget.order.salesInvoiceLines![x].addOn!
                                        .length))
                                .toDouble(),
                            child: ListView.builder(
                                itemCount: widget
                                    .order.salesInvoiceLines![x].addOn!.length,
                                itemBuilder: (context, y) {
                                  if (!((widget.order.salesInvoiceLines![x]
                                          .addOn![y].productName as String?) ?? "").contains("dummy") &&
                                      !((widget.order.salesInvoiceLines![x]
                                          .addOn![y].productName as String?) ?? "").contains("test")) {
                                    return Row(
                                      children: [
                                        Text(
                                          '    ${widget.order.salesInvoiceLines![x].addOn![y].productName.toString()}',
                                          style: kfSmallerTitleL.copyWith(
                                            color: themeProvider.cardColor,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          formatMoney(widget
                                              .order
                                              .salesInvoiceLines![x]
                                              .addOn![y]
                                              .amount
                                              .toString(),),
                                          style: kfSmallTitleSB.copyWith(
                                              color: themeProvider
                                                  .scaffoldBackgroundColor,),
                                        ),
                                      ],
                                    );
                                  } else {
                                    return const SizedBox();
                                  }
                                },),
                          )
                    : const SizedBox(),
          ],
        ),
      ],
    );
  }
}
