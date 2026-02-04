
import 'dart:convert';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney;
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/payments/payments.dart' show SplitBillProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/buttons/outline_button.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class SplitBillBottomSheet extends StatefulWidget {
  const SplitBillBottomSheet({
    super.key,
    required this.index,
    required this.i,
    required this.order,
    this.total,
  });
  final int index;
  final int i;
  final Orders order;
  final double? total;
  @override
  State<SplitBillBottomSheet> createState() => _SplitBillBottomSheetState();
}

class _SplitBillBottomSheetState extends State<SplitBillBottomSheet> {
  int? index;
  int? i;
  Orders? currentOrder;
  double? totalQuantity;
  late final Future<void> splitFuture;
  @override
  void initState() {
    index = widget.index;
    i = widget.i;
    currentOrder = widget.order;
    totalQuantity = widget.total;
    splitFuture = fetchOrderLinesAndAddOns(currentOrder!);
    super.initState();
  }

  Future<void> fetchOrderLinesAndAddOns(Orders order) async {
    List<OrderLine> x = [];
    final splitBillProvider = context.read<SplitBillProvider>();
    x = await OrderLineDao().queryOrderRows(order.salesInvoiceId!);
    order.salesInvoiceLines = x;
    if (x.isNotEmpty) {
      for (var j = 0; j < order.salesInvoiceLines!.length; j++) {
        final orderLine = order.salesInvoiceLines![j];
        orderLine.addOn = await PosAddOnsDao()
            .queryAllRowsByOrderLine(
                order.invoiceNo as String?, orderLine.id ?? '',);
      }
    }
    splitBillProvider.assignInitialLines(order);
    splitBillProvider.changeSplitDefaultCount(2);
    splitBillProvider.generateDynamicArrays();
    splitBillProvider.changeLoaderOnSplitOrder(status: false);
  }

  void onAddPress() {
    final spliProvider = context.read<SplitBillProvider>();
    spliProvider.changeSplitDefaultCount(spliProvider.splitDefaultCount + 1);
    spliProvider.generateDynamicArrays();
  }

  void onSubtractPress() {
    final spliProvider = context.read<SplitBillProvider>();
    spliProvider.reduceDynamicArrays();
    spliProvider.changeSplitDefaultCount(spliProvider.splitDefaultCount - 1);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return FutureBuilder(
      future: splitFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return context.read<SplitBillProvider>().isSplitApiLoading == true
              ? SizedBox(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SpinKitDualRing(
                        color: themeProvider.secondaryHeaderColor,
                        size: 50.0,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        context
                            .watch<SplitBillProvider>()
                            .loaderMessageOnSplitScreen,
                        style: kfDisplayTitleSB.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                    ],
                  ),
                )
              : Container(
                  height: MediaQuery.of(context).size.height * .9,
                  color: themeProvider.scaffoldBackgroundColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_leftSection(), _splitBillContainerSection()],
                  ),
                );
        } else {
          return SpinKitDualRing(
            color: themeProvider.secondaryHeaderColor,
            size: 50.0,
          );
        }
      },
    );
  }

  Row _leftSection() {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 72.sh,
            width: MediaQuery.of(context).size.width,
            color: themeProvider.primaryColorLight,
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            left: 24.sw, top: 16.sh, bottom: 10.sh,),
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
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            top: 16.sh, bottom: 10.sh, left: 24.sw,),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Bill No",
                              style: kfSmallerTitleL.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                            ),
                            Text(
                              "#${widget.order.invoiceNo!}",
                              style: kfDisplayTitleM.copyWith(
                                  color: themeProvider.hintColor,),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            left: 24.sw, top: 16.sh, right: 24.sw,),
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
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    kOutlineButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      height: 40.sh,
                      borderColor: (themeProvider.secondaryHeaderColor),
                      width: 110.sw,
                      title: 'Cancel ',
                      titleStyle: kfDisplayTitleSB.copyWith(
                          color: themeProvider.secondaryHeaderColor,),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 10.sw, right: 10.sw),
                      child: kOutlineButton(
                        onPressed: () async {
                          final currentContext = context;
                          try {
                            final http.Response resp = await currentContext
                                .read<SplitBillProvider>()
                                .generateFinalOrder(currentOrder!, currentContext);
                            if (resp.statusCode == 200) {
                              if (resp.body.runtimeType == Map) {
                                final Map<String, dynamic> temp =
                                    (json.decode(resp.body) as Map<String, dynamic>);
                                if (temp['messageId'] == "20") {
                                  SnackbarService.rawSnackbar(
                                    backgroundColor: Colors.red,
                                    message: (temp['message'] as String?) ?? "",
                                    duration: const Duration(seconds: 2),
                                  );
                                }
                              }

                            } else {
                              SnackbarService.rawSnackbar(
                                  backgroundColor: Colors.red,
                                  message: 'Try again',
                                  duration: const Duration(seconds: 2),
                                  );
                              if (!currentContext.mounted) return;
                              Navigator.of(currentContext).pop();
                            }
                          } catch (e) {
                            SnackbarService.rawSnackbar(
                                backgroundColor: Colors.red,
                                message: 'Try again',
                                duration: const Duration(seconds: 2),
                                );
                            if (!currentContext.mounted) return;

                            Navigator.of(currentContext).pop();
                          }
                        },
                        height: 40.sh,
                        borderColor: (themeProvider.secondaryHeaderColor),
                        width: 100.sw,
                        title: 'Save ',
                        titleStyle: kfDisplayTitleSB.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],);
  }

  Container _splitBillContainerSection() {
    final spliProvider = context.read<SplitBillProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.only(left: 24.sw, top: 20.sh),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "No. of bills:  ",
                style: kfDisplayTitleMedium.copyWith(
                    color: themeProvider.secondaryHeaderColor,),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      spliProvider.splitDefaultCount <= 2
                          ? null
                          : onSubtractPress();
                    },
                    child: Container(
                        color: themeProvider.secondaryHeaderColor
                            .withValues(alpha: 0.15),
                        child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.sw, vertical: 4.sh,),
                            child: SvgPicture.asset(
                              'assets/svg/subtract-small.svg',
                              width: 30.sw,
                              height: 30.sh,
                            ),),),
                  ),
                  Container(
                    padding: EdgeInsets.only(left: 20.sw, right: 20.sw),
                    child: Text(
                        context
                            .watch<SplitBillProvider>()
                            .splitDefaultCount
                            .toString(),
                        style: kfDisplayTitleMedium.copyWith(
                            color: themeProvider.secondaryHeaderColor,),),
                  ),
                  GestureDetector(
                    onTap: () {
                      spliProvider.splitDefaultCount >= totalQuantity!.toInt()
                          ? null
                          : onAddPress();
                    },
                    child: Padding(
                      padding: EdgeInsets.only(right: 40.sw),
                      child: Container(
                        color: themeProvider.secondaryHeaderColor
                            .withValues(alpha: 0.15),
                        child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 4.sw, vertical: 4.sh,),
                            child: SvgPicture.asset(
                              'assets/svg/add-small.svg',
                              width: 25.sw,
                              height: 25.sw,
                            ),),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * .95,
            height: MediaQuery.of(context).size.height * .7,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _splitCards(),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _splitCards() {

    final List<Widget> listings = [];
    final splitProvider = context.read<SplitBillProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    for (int i = 0; i < splitProvider.splitDefaultCount; i++) {
      listings.add(Container(
        padding: const EdgeInsets.all(10.0),
        child: GestureDetector(
          onTap: () {
            if (i != splitProvider.selectedIndex) {
              splitProvider.changeSelectedIndex(i);
              if (splitProvider.selectedIndex == i) {
                splitProvider.insertSelectedLinesToArray(
                    index: i, context: context,);

              }
            }
          },
          child: Container(
            width: 400.sw,
            decoration: BoxDecoration(
                border: Border.all(color: themeProvider.secondaryHeaderColor),
                  color: themeProvider.scaffoldBackgroundColor,),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 50.sh,
                  padding: EdgeInsets.only(left: 16.sw, right: 0.sw),
                  color: themeProvider.highlightColor,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Split Bill  ${i + 1}',
                            style: kfDisplayTitleMedium.copyWith(
                                color: themeProvider.secondaryHeaderColor,),),
                        i == 0 || i == 1
                            ? const SizedBox()
                            : IconButton(
                                onPressed: () {
                                  splitProvider.removeSpecificArray(i);

                                },
                                icon: Icon(
                                  Icons.delete,
                                  color: themeProvider.secondaryHeaderColor,
                                ),),
                      ],),
                ),
                splitCard(
                    lines: context.watch<SplitBillProvider>().dynamicArrays[i],
                    index: i,),
              ],
            ),
          ),
        ),
      ),);
    }
    return listings;
  }

  Widget splitCard({required List<OrderLine> lines, required int index}) {
    final splitProvider = context.read<SplitBillProvider>();
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;

    return lines.isEmpty
        ? SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            width: double.infinity,
          )
        : GestureDetector(
            onTap: () {

              if (splitProvider.selectedLines.isNotEmpty &&
                  splitProvider.selectedIndex != index) {
                splitProvider.insertSelectedLinesToArray(
                    index: index, context: context,);
              }
              splitProvider.changeSelectedIndex(index);
            },
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              width: double.infinity,
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                        itemCount: lines.length,
                        physics: const ClampingScrollPhysics(),
                        itemBuilder: (context, x) {
                          return Padding(
                            padding: EdgeInsets.only(
                                top: 16.sh,
                                bottom: 8.sh,
                                left: 8.sw,
                                right: 8.sw,),
                            child: GestureDetector(
                              onTap: () {
                                splitProvider.changeSelectedIndex(200);
                                splitProvider.changeActive(lines[x]);
                              },
                              child: Container(
                                color: lines[x].selectedLine
                                    ? themeProvider.secondaryHeaderColor
                                    : themeProvider.highlightColor,
                                width: double.infinity,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.only(left: 8.0, top: 8),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: 5, right: 5,),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                lines[x].productName.toString(),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: kfDisplayTitleSB.copyWith(
                                                    color: lines[x].selectedLine
                                                        ? themeProvider
                                                            .primaryColor
                                                        : themeProvider
                                                            .secondaryHeaderColor,),
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              lines[x].qty ?? "0",
                                              style: kfDisplayTitleSB.copyWith(
                                                  color: lines[x].selectedLine
                                                      ? themeProvider
                                                          .primaryColor
                                                      : themeProvider
                                                          .secondaryHeaderColor,),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 5.0),
                                        child: Text(
                                          formatMoney(
                                              lines[x].amount.toString(),),
                                          style: kfSmallerTitleL.copyWith(
                                              color: lines[x].selectedLine
                                                  ? themeProvider.primaryColor
                                                  : themeProvider
                                                      .scaffoldBackgroundColor,),
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              lines[x].addOn!.isNotEmpty
                                                  ? ((lines[x].addOn!.length ==
                                                                  1 &&
                                                              ((lines[x]
                                                                  .addOn![0]
                                                                  .productName as String?) ?? "").contains(
                                                                      "dummy",)) ||
                                                          ((lines[x]
                                                              .addOn![0]
                                                              .productName as String?) ?? "").contains("test"))
                                                      ? const SizedBox()
                                                      : Text(
                                                          ' Add on',
                                                          style: kfSmallerTitleL
                                                              .copyWith(
                                                            fontSize: 15.sf,
                                                            color: lines[x]
                                                                    .selectedLine
                                                                ? themeProvider
                                                                    .primaryColor
                                                                : themeProvider
                                                                    .cardColor,
                                                          ),
                                                        )
                                                  : const SizedBox(),
                                              (lines[x].addOn!.length == 1 &&
                                                      ((lines[x]
                                                          .addOn![0]
                                                          .productName as String?) ?? "").contains("dummy"))
                                                  ? const SizedBox()
                                                  : SizedBox(
                                                      width:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .width *
                                                              .285,
                                                      height: (20 *
                                                              (lines[x]
                                                                      .addOn
                                                                      ?.length ??
                                                                  1))
                                                          .toDouble(),
                                                      child: ListView.builder(
                                                          physics:
                                                              const NeverScrollableScrollPhysics(),
                                                          itemCount: lines[x]
                                                              .addOn!
                                                              .length,
                                                          itemBuilder:
                                                              (context, y) {
                                                            if (!((lines[x]
                                                                    .addOn![y]
                                                                    .productName as String?) ?? "").contains(
                                                                        "dummy",) &&
                                                                !((lines[x]
                                                                    .addOn![y]
                                                                    .productName as String?) ?? "").contains(
                                                                        "test",)) {
                                                              return Row(
                                                                children: [
                                                                  Text(
                                                                    '    ${lines[x].addOn![y].productName.toString()}',
                                                                    style: kfSmallerTitleL
                                                                        .copyWith(
                                                                      color: lines[x].selectedLine
                                                                          ? themeProvider
                                                                              .primaryColor
                                                                          : themeProvider
                                                                              .cardColor,
                                                                    ),
                                                                  ),
                                                                  const Spacer(),
                                                                  Text(
                                                                    formatMoney(lines[
                                                                            x]
                                                                        .addOn![
                                                                            y]
                                                                        .amount
                                                                        .toString(),),
                                                                    style: kfSmallTitleSB.copyWith(
                                                                        color: lines[x].selectedLine
                                                                            ? themeProvider.primaryColor
                                                                            : themeProvider.scaffoldBackgroundColor,),
                                                                  ),
                                                                ],
                                                              );
                                                            } else {
                                                              return const SizedBox();
                                                            }
                                                          },),
                                                    ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 8.sw, right: 8.sw),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.1,
                      color: themeProvider.highlightColor,
                      padding: EdgeInsets.all(12.sw),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total',
                              style: kfSmallTitleSB.copyWith(
                                  color: themeProvider.secondaryHeaderColor,),
                            ),
                            Text(
                                formatMoney(
                                    splitProvider.calculateTotal(lines),),
                                style: kfDisplayTitleSB.copyWith(
                                    color: themeProvider.secondaryHeaderColor,),),
                          ],),
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
