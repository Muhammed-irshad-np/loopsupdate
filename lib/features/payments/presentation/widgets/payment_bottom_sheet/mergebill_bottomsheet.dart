
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney;
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/orders/orders.dart' show PosAddOns;
import 'package:f2cflutter/features/payments/payments.dart' show MergeBillProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/buttons/outline_button.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';

class MergeBillBottomSheet extends StatefulWidget {
  const MergeBillBottomSheet({
    super.key,
    required this.index,
    required this.i,
    required this.order,
    required this.totalOrders,
  });
  final int index;
  final int i;
  final Orders order;

  final List<Orders> totalOrders;
  @override
  State<MergeBillBottomSheet> createState() => _MergeBillBottomSheetState();
}

class _MergeBillBottomSheetState extends State<MergeBillBottomSheet> {
  int? index;
  int? i;
  Orders? currentOrder;

  List<Orders> totalOrders = [];
  double? totalQuantity;
  late final Future<void> mergeFuture;
  @override
  void initState() {
    index = widget.index;
    i = widget.i;
    currentOrder = widget.order;
    totalOrders = widget.totalOrders;
    mergeFuture = fetchOrderLinesAndAddOns();
    super.initState();
  }

  Future<void> fetchOrderLinesAndAddOns() async {
    final mergeBillProvider = context.read<MergeBillProvider>();
    mergeBillProvider.mergedOrderNos = [];
    for (Orders order in totalOrders) {
      List<OrderLine> orderLineList = [];
      final List<OrderLine> temp = [];
      orderLineList =
          await OrderLineDao().queryOrderRows(order.salesInvoiceId!);
      order.salesInvoiceLines = orderLineList;

      for (OrderLine line in order.salesInvoiceLines!) {
        if (temp.isEmpty) {
          temp.add(line);
        } else if (line.salesInvoiceLineId == null) {
          temp.add(line);
        } else {
          if (line.salesInvoiceLineId != null) {
            final bool res = temp.any((element) =>
                element.salesInvoiceLineId.toString() ==
                line.salesInvoiceLineId.toString(),);
            if (res == true) {
              await OrderLineDao()
                  .deleteRow(line.salesInvoiceId.toString(), line.id!);
            } else {
              temp.add(line);
            }
          }
        }
      }
      order.salesInvoiceLines = temp;
      if (orderLineList.isNotEmpty) {
        for (var j = 0; j < order.salesInvoiceLines!.length; j++) {
          final orderLine = order.salesInvoiceLines![j];
          orderLine.addOn = await PosAddOnsDao()
              .queryAllRowsByOrderLine(
                  order.invoiceNo as String?, orderLine.id ?? '',);
        }
        for (OrderLine lines in order.salesInvoiceLines!) {
          final List<PosAddOns> adds = [];

          for (PosAddOns addOns in lines.addOn!) {
            final bool exists = adds.any((element) => element.ids != null && element.ids == addOns.ids);
            if (!exists) {
              adds.add(addOns);
            }
          }
          lines.addOn = adds;
        }
      }
    }

    mergeBillProvider.setTypes(totalOrders, currentOrder!);
    mergeBillProvider.changeLoaderOnMergeOrder(status: false);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return FutureBuilder(
        future: mergeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return context.read<MergeBillProvider>().isMergeApiLoading == true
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
                              .watch<MergeBillProvider>()
                              .loaderMessageOnMergeScreen,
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
                      children: [
                        Row(

                            children: [
                              _linesSection(),
                              _mergeBillContainerSection(),
                            ],),
                      ],
                    ),);
          } else {
            return SpinKitDualRing(
              color: themeProvider.secondaryHeaderColor,
              size: 50.0,
            );
          }
        },);
  }

  Container _linesSection() {
    final realWidth = MediaQuery.of(context).size.width;
    final realHeight = MediaQuery.of(context).size.height;
    final mergeBillProvider = context.read<MergeBillProvider>();
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
        width: realWidth * 0.3,
        height: realHeight * 0.9,
        color: themeProvider.highlightColor,
        child: Column(children: [
          Expanded(
            child: ListView.builder(
                itemCount: context.read<MergeBillProvider>().lines.length,
                physics: const ClampingScrollPhysics(),
                itemBuilder: (context, x) {
                  return Padding(
                    padding: EdgeInsets.only(
                        top: 16.sh, bottom: 8.sh, left: 8.sw, right: 8.sw,),
                    child: Container(
                      color: themeProvider.primaryColorLight,
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8.0, top: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 5, right: 5),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      mergeBillProvider.lines[x].productName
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
                                    mergeBillProvider.lines[x].qty ?? "0",
                                    style: kfDisplayTitleSB.copyWith(
                                        color:
                                            themeProvider.secondaryHeaderColor,),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 5.0),
                              child: Text(
                                formatMoney(mergeBillProvider.lines[x].amount
                                    .toString(),),
                                style: kfSmallerTitleL.copyWith(
                                    color:
                                        themeProvider.scaffoldBackgroundColor,),
                              ),
                            ),
                            if (mergeBillProvider.lines[x].remarks != null) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 5.0),
                                child: Text(
                                  mergeBillProvider.lines[x].remarks.toString(),
                                  style: kfSmallerTitleL.copyWith(
                                      color: themeProvider
                                          .scaffoldBackgroundColor,),
                                ),
                              ),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    mergeBillProvider.lines[x].addOn!.isNotEmpty
                                        ? mergeBillProvider.lines[x].addOn!
                                                            .length ==
                                                        1 &&
                                                    (((mergeBillProvider.lines[x]
                                                        .addOn![0].productName as String?) ?? "").contains("dummy") ||
                                                ((mergeBillProvider.lines[x]
                                                    .addOn![0].productName as String?) ?? "").contains("test"))
                                            ? const SizedBox()
                                            : Text(
                                                ' Add on',
                                                style: kfSmallerTitleL.copyWith(
                                                  fontSize: 15.sf,
                                                  color:
                                                      themeProvider.cardColor,
                                                ),
                                              )
                                        : const SizedBox(),
                                    (mergeBillProvider.lines[x].addOn!.length ==
                                                1 &&
                                            ((mergeBillProvider
                                                .lines[x].addOn![0].productName as String?) ?? "").contains("dummy"))
                                        ? const SizedBox()
                                        : SizedBox(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                .27,
                                            height: (20 *
                                                    (mergeBillProvider.lines[x]
                                                            .addOn?.length ??
                                                        1))
                                                .toDouble(),
                                            child: ListView.builder(
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                itemCount: mergeBillProvider
                                                    .lines[x].addOn!.length,
                                                itemBuilder: (context, y) {
                                                  if (!((mergeBillProvider
                                                          .lines[x]
                                                          .addOn![y]
                                                          .productName as String?) ?? "").contains("dummy") &&
                                                      !((mergeBillProvider
                                                          .lines[x]
                                                          .addOn![y]
                                                          .productName as String?) ?? "").contains("test")) {
                                                    return Row(
                                                      children: [
                                                        Text(
                                                          '    ${mergeBillProvider.lines[x].addOn![y].productName.toString()}',
                                                          style: kfSmallerTitleL
                                                              .copyWith(
                                                            color: themeProvider
                                                                .cardColor,
                                                          ),
                                                        ),
                                                        const Spacer(),
                                                        Text(
                                                          formatMoney(mergeBillProvider
                                                                      .lines[x]
                                                                      .addOn![y]
                                                                      .amount ==
                                                                  null
                                                              ? mergeBillProvider
                                                                  .lines[x]
                                                                  .addOn![y]
                                                                  .amount
                                                                  .toString()
                                                              : '0',),
                                                          style: kfSmallTitleSB
                                                              .copyWith(
                                                                  color: themeProvider
                                                                      .scaffoldBackgroundColor,),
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
                  );
                },),
          ),
          Padding(
            padding: EdgeInsets.only(left: 8.sw, right: 8.sw),
            child: Container(
              height: MediaQuery.of(context).size.height * 0.1,
              color: themeProvider.primaryColorLight,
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
                        formatMoney(mergeBillProvider.calculateTotal(context))
                            .toString(),
                        style: kfDisplayTitleSB.copyWith(
                            color: themeProvider.secondaryHeaderColor,),),
                  ],),
            ),
          ),
        ],),);
  }

  Container _mergeBillContainerSection() {
    final mergeBillProvider = context.read<MergeBillProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    final realWidth = MediaQuery.of(context).size.width;
    final realHeight = MediaQuery.of(context).size.height;
    return Container(
        width: realWidth * 0.7,
        height: realHeight * 0.9,
        color: themeProvider.primaryColorDark,
        child: Column(
          children: [
            Container(
              color: themeProvider.primaryColorLight,
              padding: EdgeInsets.all(10.sf),
              child: Row(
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
                        await context
                            .read<MergeBillProvider>()
                            .saveMergedOrder(context);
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
            ),
            Expanded(
              child: ListView.builder(
                  itemCount: 3,
                  itemBuilder: ((context, index) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                              top: 23.sh, left: 24.sw, bottom: 0.sh,),
                          child: Text(
                            (index == 0 && mergeBillProvider.dineIn.isNotEmpty)
                                ? "Dine-in"
                                : (index == 1 &&
                                        mergeBillProvider.takeAway.isNotEmpty)
                                    ? "TakeAway"
                                    : (index == 2 &&
                                            mergeBillProvider
                                                .delivery.isNotEmpty)
                                        ? "Delivery"
                                        : "",
                            style: kfDisplayTitleSB.copyWith(
                                color: themeProvider.cardColor,),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: SizedBox(
                            height: index == 0
                                ? 245.sh *
                                    (mergeBillProvider.dineIn.length / 4).ceil()
                                : index == 1
                                    ? 245.sh *
                                        (mergeBillProvider.takeAway.length / 4)
                                            .ceil()
                                    : index == 2
                                        ? 245.sh *
                                            (mergeBillProvider.delivery.length /
                                                    4)
                                                .ceil()
                                        : 0,
                            width: (realWidth * .6),
                            child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: (index == 0 &&
                                        mergeBillProvider.dineIn.isNotEmpty)
                                    ? mergeBillProvider.dineIn.length
                                    : (index == 1 &&
                                            mergeBillProvider
                                                .takeAway.isNotEmpty)
                                        ? mergeBillProvider.takeAway.length
                                        : (index == 2 &&
                                                mergeBillProvider
                                                    .delivery.isNotEmpty)
                                            ? mergeBillProvider.delivery.length
                                            : 0,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  childAspectRatio: 0.85,
                                ),
                                itemBuilder: ((context, i) {
                                  return Padding(
                                      padding: EdgeInsets.only(
                                          top: 12.sh,
                                          bottom: 5.sh,
                                          left: 10.sw,
                                          right: 5,),
                                      child: orderCards(
                                          index == 0
                                              ? mergeBillProvider.dineIn
                                              : index == 1
                                                  ? mergeBillProvider.takeAway
                                                  : mergeBillProvider.delivery,
                                          i,),);
                                }),),
                          ),
                        ),
                      ],
                    );
                  }),),
            ),
          ],
        ),);
  }

  SingleChildRenderObjectWidget orderCards(List<Orders> orders, int i) {

    final mergeBillProvider = context.watch<MergeBillProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return orders.isEmpty
        ? const SizedBox()
        : Padding(
            padding: EdgeInsets.only(right: 5.sf),
            child: GestureDetector(
              onTap: () async {
                if (orders[i].invoiceNo !=
                    mergeBillProvider.initialOrder!.invoiceNo) {

                  mergeBillProvider.addToSelected(orders[i]);
                }
              },
              behavior: HitTestBehavior.translucent,
              child: Container(
                decoration: BoxDecoration(
                    color: mergeBillProvider.activeOrNot(orders[i])
                        ? themeProvider.secondaryHeaderColor
                        : themeProvider.scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(7),
                    ),),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "#${orders[i].invoiceNo.toString()}",
                              style: kfSmallerTitleLight.copyWith(
                                fontSize: 16.sf,
                                color: mergeBillProvider.activeOrNot(orders[i])
                                    ? themeProvider.primaryColorLight
                                    : themeProvider.cardColor,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          SizedBox(
                            width: 40.sw,
                            child: IconButton(
                              icon: Icon(
                                mergeBillProvider.activeOrNot(orders[i])
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                size: 20.sf,
                              ),
                              onPressed: () async {
                                if (orders[i].invoiceNo !=
                                    mergeBillProvider.initialOrder!.invoiceNo) {
                                  mergeBillProvider.addToSelected(orders[i]);
                                }
                              },
                              color: mergeBillProvider.activeOrNot(orders[i])
                                  ? themeProvider.primaryColorLight
                                  : themeProvider.secondaryHeaderColor,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        orders[i].orderTime.toString(),
                        style: kfSmallerTitleLight.copyWith(
                            color: mergeBillProvider.activeOrNot(orders[i])
                                ? themeProvider.primaryColorLight
                                : themeProvider.cardColor,),
                      ),
                      Divider(
                        color: mergeBillProvider.activeOrNot(orders[i])
                            ? themeProvider.primaryColorDark
                            : themeProvider.secondaryHeaderColor,
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 12.sf, top: 12.sf),
                        child: Text(orders[i].customerName.toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: kfDisplayTitleMedium.copyWith(
                                color: mergeBillProvider.activeOrNot(orders[i])
                                    ? themeProvider.primaryColorLight
                                    : themeProvider.cardColor,),),
                      ),
                      Visibility(
                        visible: orders[i].invoiceTypeId == "10",
                        child: Padding(
                          padding: EdgeInsets.only(left: 12.sf, top: 8.sf),
                          child: Text(

                              "${orders[i].paxCount}P/Table ${orders[i].tableNo}",
                              style: kfDisplayTitleM.copyWith(
                                  fontSize: 16.sf,
                                  fontWeight: FontWeight.w500,
                                  color: mergeBillProvider
                                          .activeOrNot(orders[i])
                                      ? themeProvider.primaryColorLight
                                      : themeProvider.secondaryHeaderColor,),),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            left: 12.sf, top: 8.sf, bottom: 8.sf,),
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            text: 'Total : ',
                            style: kfDisplayTitleM.copyWith(
                                color: mergeBillProvider.activeOrNot(orders[i])
                                    ? themeProvider.primaryColorLight
                                    : themeProvider.secondaryHeaderColor,),
                            children: <TextSpan>[
                              TextSpan(
                                text: formatMoney(orders[i].netAmount),
                                style: kfDisplayTitleM.copyWith(
                                    color:
                                        mergeBillProvider.activeOrNot(orders[i])
                                            ? themeProvider.primaryColorLight
                                            : themeProvider.cardColor,),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
  }
}
