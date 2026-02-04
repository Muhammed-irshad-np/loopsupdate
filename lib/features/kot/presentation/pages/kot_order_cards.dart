import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/kot/kot.dart' show KotProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:flutter_svg/flutter_svg.dart';

import 'package:provider/provider.dart';

int _getKotStatusRank(String? vflag) {
  switch (vflag) {
    case null:
    case "null":
      return 1; // Start
    case '20':
      return 2; // Preparing
    case '0':
      return 3; // Serve
    case '1':
      return 4; // Served
    default:
      return 5;
  }
}

int _getRunnerStatusRank(String? vflag) {
  switch (vflag) {
    case '0':
      return 1; // Serve
    case '1':
      return 2; // Served
    case null:
    case "null":
      return 3; // Start
    case '20':
      return 4; // Preparing
    default:
      return 5;
  }
}

int isAllPrepared(int index, List<Orders> kotList) {
  var k = 1;
  final posCount = kotList[index].salesInvoiceLines!.length;
  for (var i = 0; i < posCount; i++) {
    if (kotList[index].salesInvoiceLines![i].vflag == null ||
        kotList[index].salesInvoiceLines![i].vflag == "null" ||
        kotList[index].salesInvoiceLines![i].vflag == "20") {
      k = 0;
      break;
    }
  }
  return k;
}

int isAllPreparedColor(List<OrderLine> kotList) {
  var k = 1;
  final posCount = kotList.length;
  for (var i = 0; i < posCount; i++) {
    if (kotList[i].vflag == null ||
        kotList[i].vflag == "null" ||
        kotList[i].vflag == "20") {
      k = 0;
      break;
    }
  }
  return k;
}

int isAllServedColor(List<OrderLine> kotList) {
  var k = 1;
  final posCount = kotList.length;
  for (var i = 0; i < posCount; i++) {
    if (kotList[i].vflag == "0" ||
        kotList[i].vflag == null ||
        kotList[i].vflag == "null" ||
        kotList[i].vflag == "20") {
      k = 0;
      break;
    }
  }
  return k;
}

int isAllServed(int index, List<Orders> kotList) {
  var k = 1;
  final posCount = kotList[index].salesInvoiceLines!.length;
  for (var i = 0; i < posCount; i++) {
    if (kotList[index].salesInvoiceLines![i].vflag == "0" ||
        kotList[index].salesInvoiceLines![i].vflag == null ||
        kotList[index].salesInvoiceLines![i].vflag == "null" ||
        kotList[index].salesInvoiceLines![i].vflag == "20") {
      k = 0;
      break;
    }
  }
  return k;
}

Color getBorderColor(List<Orders> orderss, int index) {
  final vflag = orderss[index].vflag;
  if (vflag == null || vflag == "null") {
    return startKOT;
  } else if (vflag == "0") {
    return preparingKOT;
  } else if (vflag == "1") {
    return Colors.blue;
  } else if (vflag == "2") {
    return preparedBrightGreen;
  }
  return brightRed;
}

class KotOrdersWidget extends StatefulWidget {

  const KotOrdersWidget(
      {super.key,
      required this.index,
      required this.kotList,
      required this.check,
      this.parentScrollController,});
  final int index;
  final List<Orders> kotList;
  final int check;
  final ScrollController? parentScrollController;

  @override
  State<KotOrdersWidget> createState() => _KotOrdersWidgetState();
}

class _KotOrdersWidgetState extends State<KotOrdersWidget> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    final orderLines = widget.kotList[widget.index].salesInvoiceLines;
    if (orderLines != null) {
      orderLines.sort((a, b) {
        if (widget.check == 1) {

          return _getKotStatusRank(a.vflag)
              .compareTo(_getKotStatusRank(b.vflag));
        } else if (widget.check == 2) {

          return _getRunnerStatusRank(a.vflag)
              .compareTo(_getRunnerStatusRank(b.vflag));
        }
        return 0; // No sorting for other cases
      });
    }

    return Consumer<KotProvider>(
      builder: (context, data, child) {
        return Padding(
          padding: EdgeInsets.only(right: 30.sw, bottom: 30.sw),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
                color: themeProvider.primaryColor,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                    color: getBorderColor(data.orders, widget.index),
                    width: 1.sw,),),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  color: themeProvider.primaryColorDark,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                            left: 15.sw, right: 15.sw, top: 12.sw,),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SvgPicture.asset(
                              'assets/svg/bell.svg',
                              colorFilter: ColorFilter.mode(themeProvider.secondaryHeaderColor, BlendMode.srcIn),
                              width: 28.sw,
                              height: 28.sw,
                              allowDrawingOutsideViewBox: true,
                            ),
                            Text(
                              widget.kotList[widget.index].invoiceTypeId == '10'
                                  ? 'Dine-in'
                                  : widget.kotList[widget.index]
                                              .invoiceTypeId ==
                                          '20'
                                      ? 'Take-away'
                                      : widget.kotList[widget.index]
                                                  .invoiceTypeId ==
                                              '30'
                                          ? 'Delivery'
                                          : widget.kotList[widget.index]
                                                      .invoiceTypeId ==
                                                  '100'
                                              ? 'Pre-Cuisine'
                                              : '',
                              style: kfDisplayTitleMedium.copyWith(
                                  fontSize: 16.sf,
                                  color: themeProvider.cardColor,),
                            ),
                            Text(
                              widget.kotList[widget.index].orderTime,
                              style: kfDisplayTitleMedium.copyWith(
                                  fontSize: 16.sf,
                                  color: themeProvider.cardColor,),
                            ),
                            Icon(
                              Icons.more_vert,
                              color: themeProvider.secondaryHeaderColor,
                              size: 20.sf,
                            ),
                          ],
                        ),
                      ),
                      Divider(
                        color: themeProvider.secondaryHeaderColor,
                        thickness: .5,
                      ),
                      Padding(
                          padding: EdgeInsets.only(
                              left: 15.sw, right: 15.sw, bottom: 16.sw,),
                          child: _customerDetails(
                              widget.kotList, widget.index, context,),),
                    ],
                  ),
                ),
                _totalItems(widget.kotList, widget.index, context),
                if (widget.kotList[widget.index].unPostedUserName != null) ...[
                  Container(
                    width: double.infinity,
                    color: themeProvider.primaryColorDark,
                    height: 40.sh,
                    child: Padding(
                      padding:
                          EdgeInsets.only(bottom: 0.sh, left: 15.sw, top: 3.sh),
                      child: Text(
                        'Note: ${widget.kotList[widget.index].notes}',
                        style: kfDisplayTitleMedium.copyWith(
                            fontSize: fsize14,
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                    ),
                  ),
                ],
                SizedBox(
                  height: 380.sh,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is OverscrollNotification &&
                          widget.parentScrollController != null) {
                        widget.parentScrollController!.jumpTo(
                            widget.parentScrollController!.offset +
                                notification.overscroll,);
                        return true;
                      }
                      return false;
                    },
                    child: ((widget.kotList[widget.index].vflag == null ||
                                widget.kotList[widget.index].vflag == "null") &&
                            widget.kotList[widget.index].salesInvoiceLines!
                                    .isEmpty)
                        ? Center(
                            child: Text('No orders yet!!!',
                                style: kfDisplayTitleSB.copyWith(
                                    color: themeProvider.secondaryHeaderColor,),),
                          )
                        : ListView.builder(
                            itemCount: widget.kotList[widget.index]
                                .salesInvoiceLines!.length,
                            itemBuilder: ((context, orderIndex) {
                              return double.parse(widget
                                              .kotList[widget.index]
                                              .salesInvoiceLines![orderIndex]
                                              .qty
                                              ?.toString() ??
                                          "0.0",) >
                                      0.0
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        OrderedItem(
                                          index: widget.index,
                                          orderIndex: orderIndex,
                                          kotList: widget.kotList,
                                          check: widget.check,
                                        ),
                                        Padding(
                                          padding: EdgeInsets.only(
                                              left: 16.sw,
                                              right: 16.sw,
                                              top: 4.sw,),
                                          child: Divider(
                                            thickness: .5.sw,
                                            color: themeProvider
                                                .secondaryHeaderColor,
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox();
                            }),),
                  ),
                ),

              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _customerDetails(
    List<Orders> kotDetailList, int index, BuildContext context,) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  return Column(
    mainAxisAlignment: MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        (kotDetailList[index].customerName as String?) ?? "",
        style: kfDisplayTitleMedium.copyWith(
            fontSize: fsize16, color: themeProvider.cardColor,),
      ),
      Row(
        children: [
          Text(
            kotDetailList[index].invoiceNo.toString(),
            style: kfDisplayTitleMedium.copyWith(
                fontSize: fsize16, color: themeProvider.cardColor,),
          ),
          const Spacer(),
          if (kotDetailList[index].invoiceTypeId == "10") ...[
            Expanded(
              child: Text(
                '${kotDetailList[index].paxCount} person/table ${kotDetailList[index].tableNo}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: kfDisplayTitleMedium.copyWith(
                    fontSize: fsize16, color: themeProvider.cardColor,),
              ),
            ),
          ],
        ],
      ),
    ],
  );
}

Widget _totalItems(List<Orders> kotList, int index, BuildContext context) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  return Consumer<KotProvider>(
    builder: (context, data, child) {
      return Container(
        height: 40.sw,
        width: double.infinity,
        color: themeProvider.primaryColorLight,
        child: Padding(
          padding: EdgeInsets.only(left: 15.sw, right: 14.sw),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Text(
                'Total items :${kotList[index].floorNo ?? "0.0"}',
                style: kfDisplayTitleMedium.copyWith(
                    fontSize: fsize14, color: themeProvider.cardColor,),
              ),
              const Spacer(),

            ],
          ),
        ),
      );
    },
  );
}

class OrderedItem extends StatelessWidget {
  const OrderedItem(
      {super.key, required this.index,
      required this.orderIndex,
      required this.kotList,
      required this.check,
      this.isPrepAll,
      this.isServedAll,});
  final int index;
  final int orderIndex;
  final bool? isPrepAll;
  final bool? isServedAll;
  final List<Orders> kotList;
  final int check;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Consumer<KotProvider>(
      builder: (context, data, child) {
        return Padding(
          padding: EdgeInsets.only(left: 12.sw, right: 12.sw, top: 17.sw),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () async {
              await _onCheckBoxTap(context, data, check);
            },
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                '${double.parse(kotList[index].salesInvoiceLines![orderIndex].qty ?? "").toStringAsFixed(0)}x',
                style: kfDisplayTitleMedium,
              ),
              Padding(
                padding: EdgeInsets.only(left: 12.sw),
                child: SizedBox(
                  width: 170.sw,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${kotList[index].salesInvoiceLines![orderIndex].productName}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: kfDisplayTitleMedium,
                      ),
                      Visibility(
                        visible: kotList[index]
                                    .salesInvoiceLines![orderIndex]
                                    .remarks !=
                                null
                            ? true
                            : false,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.sw, bottom: 10.sw),
                          child: Text(
                            '${kotList[index].salesInvoiceLines![orderIndex].remarks}',
                            style: kfDisplayTitleMedium.copyWith(
                                fontSize: fsize14,
                                color: themeProvider.cardColor,),
                          ),
                        ),
                      ),
                      Visibility(
                        visible: kotList[index]
                                        .salesInvoiceLines![orderIndex]
                                        .customizations !=
                                    null &&
                                !kotList[index]
                                    .salesInvoiceLines![orderIndex]
                                    .customizations!
                                    .contains("dummy") &&
                                !kotList[index]
                                    .salesInvoiceLines![orderIndex]
                                    .customizations!
                                    .contains("test")
                            ? true
                            : false,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.sw, bottom: 10.sw),
                          child: Text(
                            '${kotList[index].salesInvoiceLines![orderIndex].customizations?.join(',')}',
                            style: kfDisplayTitleMedium.copyWith(
                                fontSize: fsize14,
                                color: themeProvider.cardColor,),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (kotList[index].vflag?.trim() == null ||
                  kotList[index].vflag?.trim() == "null" ||
                  kotList[index].vflag?.trim() == '20' ||
                  kotList[index].vflag?.trim() == '0' ||
                  kotList[index].vflag?.trim() == '1') ...[
                Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: Container(child: _checkbox(context)),
                ),
              ],
            ],),
          ),
        );
      },
    );
  }

  Widget _checkbox(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    final vflag = kotList[index].salesInvoiceLines![orderIndex].vflag;

    if (vflag == null || vflag == "null") {
      return Container(
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
        decoration: BoxDecoration(
            border: Border.all(color: startKOT),
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            color: themeProvider.primaryColor,),
        child: Text("Start", style: kfDisplayTitleSB.copyWith(color: startKOT)),
      );
    } else if (vflag == '20') {
      return Container(
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
        decoration: BoxDecoration(
            border: Border.all(color: preparingKOT),
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            color: themeProvider.primaryColor,),
        child: Text("Preparing",
            style: kfDisplayTitleSB.copyWith(color: preparingKOT),),
      );
    } else if (vflag == '0') {
      return Container(
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
        decoration: BoxDecoration(
            border: Border.all(color: Colors.blue),
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            color: themeProvider.primaryColor,),
        child:
            Text("Serve", style: kfDisplayTitleSB.copyWith(color: Colors.blue)),
      );
    } else if (vflag == '1') {
      return Icon(Icons.check_box_outlined,
          size: 15.sf, color: Colors.green.withValues(alpha: 0.5),);
    } else {
      return Icon(Icons.check_box_outline_blank,
          size: 15.sf, color: Colors.red,);
    }
  }

  Future<void> _onCheckBoxTap(
      BuildContext context, KotProvider data, int check,) async {
    if ((kotList[index].salesInvoiceLines![orderIndex].vflag?.trim() == null ||
            kotList[index].salesInvoiceLines![orderIndex].vflag?.trim() ==
                "null" ||
            kotList[index].salesInvoiceLines![orderIndex].vflag?.trim() ==
                '20') &&
        check == 1) {
      showCupertinoDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext cxt) {
          return CupertinoAlertDialog(
            title: const Text("Warning!"),
            content: const Text(
                "Once checked it can't be unchecked!!!\n Do you want to continue?",),
            actions: [
              CupertinoDialogAction(
                  child: const Text("YES"),
                  onPressed: () async {
                    data.kotUpdates(
                        kotList[index].salesInvoiceLines![orderIndex].vflag,
                        kotList[index]
                            .salesInvoiceLines![orderIndex]
                            .salesInvoiceLineId,
                        kotList[index].salesInvoiceId.toString(),
                        context,
                        check,);
                    if (kotList[index].salesInvoiceLines![orderIndex].vflag ==
                            null ||
                        kotList[index].salesInvoiceLines![orderIndex].vflag ==
                            "null") {
                      kotList[index].salesInvoiceLines![orderIndex].vflag =
                          "20";
                    } else if (kotList[index]
                            .salesInvoiceLines![orderIndex]
                            .vflag ==
                        "20") {
                      kotList[index].salesInvoiceLines![orderIndex].vflag = "0";
                    } else if (kotList[index]
                            .salesInvoiceLines![orderIndex]
                            .vflag ==
                        "0") {
                      kotList[index].salesInvoiceLines![orderIndex].vflag = "1";
                    }

                    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
                    data.notifyListeners();

                    Navigator.of(context).pop();
                  },),
              CupertinoDialogAction(
                  child: const Text("NO"),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },),
            ],
          );
        },
      );
    } else if ((kotList[index].salesInvoiceLines![orderIndex].vflag?.trim() ==
            "0") &&
        check == 2) {
      showCupertinoDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext cxt) {
          return CupertinoAlertDialog(
            title: const Text("Note!"),
            content: const Text(
                "Once checked it can't be unchecked!!!\n Do you want to continue?",),
            actions: [
              CupertinoDialogAction(
                  child: const Text("YES"),
                  onPressed: () async {
                    data.kotUpdates(
                        kotList[index].salesInvoiceLines![orderIndex].vflag,
                        kotList[index]
                            .salesInvoiceLines![orderIndex]
                            .salesInvoiceLineId,
                        kotList[index].salesInvoiceId.toString(),
                        context,
                        check,);
                    if (kotList[index].salesInvoiceLines![orderIndex].vflag ==
                            null ||
                        kotList[index].salesInvoiceLines![orderIndex].vflag ==
                            "null") {
                      kotList[index].salesInvoiceLines![orderIndex].vflag =
                          "20";
                    } else if (kotList[index]
                            .salesInvoiceLines![orderIndex]
                            .vflag ==
                        "20") {
                      kotList[index].salesInvoiceLines![orderIndex].vflag = "0";
                    } else if (kotList[index]
                            .salesInvoiceLines![orderIndex]
                            .vflag ==
                        "0") {
                      kotList[index].salesInvoiceLines![orderIndex].vflag = "1";
                    }
                    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
                    data.notifyListeners();

                    Navigator.of(context).pop();
                  },),
              CupertinoDialogAction(
                  child: const Text("NO"),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },),
            ],
          );
        },
      );
    }
  }
}
