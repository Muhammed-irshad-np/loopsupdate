
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatMoney;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/payments/payments.dart' show MergeBillBottomSheet;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentBottomSheet;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/payments/payments.dart' show SplitBillBottomSheet;
import 'package:f2cflutter/features/products/products.dart' show voidOrderLineDialog;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/buttons/outline_button.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PmtOrders extends StatefulWidget {

  const PmtOrders({
    super.key,
    this.index,
    required this.dineIn,
    required this.takeAway,
    required this.delivery,
    this.isCompleted = false,
  });
  final int? index;
  final List<Orders> dineIn;
  final List<Orders> takeAway;
  final List<Orders> delivery;
  final bool isCompleted;

  @override
  State<PmtOrders> createState() => _PmtOrdersState();
}

class _PmtOrdersState extends State<PmtOrders>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // Set to true to keep the widget alive

  double? realHeight;
  double? realWidth;
  bool? isTab;
  void getScreenSize(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final tab = MediaQuery.of(context).size.shortestSide;
    realHeight = height;
    realWidth = width;
    isTab = tab > 600 ? true : false;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    getScreenSize(context);
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
      width: realWidth,
      height: realHeight,
      color: themeProvider.primaryColorDark,
      child: ListView.builder(
        itemCount: 3,
        itemBuilder: ((context, index) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 23.sh, left: 24.sw, bottom: 0.sh),
                child: Text(
                  (index == 0 && widget.dineIn.isNotEmpty)
                      ? "Dine-in"
                      : (index == 1 && widget.takeAway.isNotEmpty)
                          ? "TakeAway"
                          : (index == 2 && widget.delivery.isNotEmpty)
                              ? "Delivery"
                              : "",
                  style:
                      kfDisplayTitleSB.copyWith(color: themeProvider.cardColor),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: SizedBox(
                  height: index == 0
                      ? (!isTab!
                          ? 400.sh * (widget.dineIn.length / 4).ceil()
                          : 312.sh * (widget.dineIn.length / 4).ceil())
                      : index == 1
                          ? (!isTab!
                              ? 400.sh * (widget.takeAway.length / 4).ceil()
                              : 310.sh * (widget.takeAway.length / 4).ceil())
                          : index == 2
                              ? (!isTab!
                                  ? 400.sh * (widget.delivery.length / 4).ceil()
                                  : 330.sh *
                                      (widget.delivery.length / 4).ceil())
                              : 0,
                  width: (realWidth! * .85),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: (index == 0 && widget.dineIn.isNotEmpty)
                        ? widget.dineIn.length
                        : (index == 1 && widget.takeAway.isNotEmpty)
                            ? widget.takeAway.length
                            : (index == 2 && widget.delivery.isNotEmpty)
                                ? widget.delivery.length
                                : 0,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 1,
                    ),
                    itemBuilder: ((context, i) {
                      return Padding(
                        padding: EdgeInsets.only(
                          top: 12.sh,
                          bottom: 3.5,
                          left: 10.sw,
                          right: 5,
                        ),
                        child: paymentOrder(
                          context,
                          index,
                          i,
                          index == 0
                              ? widget.dineIn
                              : index == 1
                                  ? widget.takeAway
                                  : widget.delivery,
                          fromOngoing: true,
                          dineIn: widget.dineIn,
                          delivery: widget.delivery,
                          takeAway: widget.takeAway,
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

Widget paymentOrder(
  BuildContext context,
  int index,
  int i,
  List<Orders> test, {
  bool isCompleted = false,
  bool isCreditNote = false,
  List<Orders>? dineIn,
  List<Orders>? takeAway,
  List<Orders>? delivery,
  bool fromOngoing = false,
}) {
  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false).currentTheme;
  return test.isEmpty
      ? const SizedBox()
      : Padding(
          padding: EdgeInsets.only(right: 8.sw),
          child: SizedBox(
            height: !isCompleted ? 280.sh : 240.sh,
            child: Container(
              decoration: BoxDecoration(
                color: isCompleted
                    ? themeProvider.scaffoldBackgroundColor
                    : themeProvider.primaryColorLight,
                borderRadius: const BorderRadius.all(
                  Radius.circular(10),
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: !isCompleted
                              ? null
                              : () {
                                  showModalBottomSheet<void>(
                                      context: context,
                                      isScrollControlled: true,
                                      isDismissible: true,
                                      builder: (BuildContext context) {
                                        return PaymentBottomSheet(
                                          index: index,
                                          i: i,
                                          order: test[i],
                                          viewMode: true,
                                          fromOngoing: fromOngoing,
                                          isCreditNote: isCreditNote,
                                        );
                                      },).then((value) {

                                  });
                                },
                          child: Container(
                            decoration: BoxDecoration(
                                color: themeProvider.scaffoldBackgroundColor,
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(10),
                                    topRight: Radius.circular(10),),),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                          left: 12.sf, top: 12.sf,),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "#${test[i].invoiceNo.toString()}",
                                            style: kfSmallerTitleLight.copyWith(
                                              fontSize: 16.sf,
                                              color: themeProvider.cardColor,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Padding(
                                            padding:
                                                EdgeInsets.only(top: 10.sf),
                                            child: Text(
                                              "${DateFormat('dd/MM/yyyy').format(DateTime.parse(test[i].invoiceDate?.toString() ?? DateTime.now().toIso8601String()))}   ${test[i].orderTime.toString()}",
                                              style:
                                                  kfSmallerTitleLight.copyWith(
                                                      color: themeProvider
                                                          .cardColor,),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                  ],
                                ),
                                Divider(
                                  color: themeProvider.secondaryHeaderColor,
                                ),
                                Padding(
                                  padding:
                                      EdgeInsets.only(left: 12.sf, top: 12.sf),
                                  child: Text(
                                    test[i].customerName.toString(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: kfDisplayTitleMedium.copyWith(
                                      color: themeProvider.cardColor,
                                    ),
                                  ),
                                ),
                                Visibility(
                                  visible: test[i].invoiceTypeId == "10",
                                  child: Padding(
                                    padding:
                                        EdgeInsets.only(left: 12.sf, top: 8.sf),
                                    child: Text(
                                      "${test[i].paxCount.toString()}P/Table ${test[i].tableNo.toString()}",
                                      style: kfDisplayTitleM.copyWith(
                                        fontSize: 20.sf,
                                        fontWeight: FontWeight.w500,
                                        color:
                                            themeProvider.secondaryHeaderColor,
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(
                                    left: 12.sf,
                                    top: 8.sf,
                                    bottom: isCompleted ? 0 : 12.sf,
                                  ),
                                  child: RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      text: 'Order Total : ',
                                      style: kfDisplayTitleM.copyWith(
                                          color: themeProvider
                                              .secondaryHeaderColor,),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: formatMoney(
                                              test[i].amount ?? "0",),
                                          style: kfDisplayTitleM.copyWith(
                                              color: themeProvider.cardColor,),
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
                      if (!isCompleted)
                        SizedBox(
                          height: 40.sh,
                          child: kOutlineButton(
                            onPressed: () {
                              showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  isDismissible: true,
                                  builder: (BuildContext context) {
                                    return PaymentBottomSheet(
                                      index: index,
                                      i: i,
                                      order: test[i],
                                      fromOngoing: fromOngoing,
                                      viewMode: false,
                                    );
                                  },).then((value) {

                              });
                            },
                            height: 40.sh,
                            width: 180.sw,
                            title: 'Accept Payment',
                            border: true,
                            borderColor: themeProvider.secondaryHeaderColor,
                            titleStyle: kfBodyTitleR.copyWith(
                                color: themeProvider.secondaryHeaderColor,),
                          ),
                        ),
                      SizedBox(
                        height: 9.5.sh,
                      ),
                    ],
                  ),
                  Visibility(
                    visible: !isCompleted,
                    child: Align(
                      alignment: Alignment.topRight,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (TapDownDetails details) {
                          showPopupMenu(
                            details.globalPosition,
                            context,
                            index,
                            i,
                            test,
                          );
                        },
                        child: AbsorbPointer(
                          child: IconButton(
                            icon: Icon(
                              Icons.more_vert,
                              size: 40.sf,
                            ),
                            onPressed: () {},
                            color: themeProvider.secondaryHeaderColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
}

void showPopupMenu(
  Offset offset,
  BuildContext context,
  int index,
  int i,
  List<Orders> test,
) {
  final currentContext = context;
  final double left = offset.dx;
  final double top = offset.dy;
  final themeProvider =
      Provider.of<ThemeProvider>(currentContext, listen: false).currentTheme;
  final userProvider = Provider.of<UserProvider>(currentContext, listen: false);
  showMenu<String>(
    context: currentContext,
    position: RelativeRect.fromLTRB(left - 30, top, left + 1, top + 1),
    color: themeProvider.secondaryHeaderColor,
    items: [
      if (userProvider.splitBillVisible == true) ...[
        PopupMenuItem<String>(
            value: '1',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  'assets/svg/scissors.svg',
                ),
                Padding(
                  padding: EdgeInsets.only(left: 12.sw),
                  child: Text('Split  Bill', style: kfLargeTitleM),
                ),
              ],
            ),),
      ],
      if (userProvider.mergeBillVisible == true) ...[
        PopupMenuItem<String>(
            value: '2',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  'assets/svg/combine.svg',
                ),
                Padding(
                  padding: EdgeInsets.only(left: 12.sw),
                  child: Text('Merge Bill', style: kfLargeTitleM),
                ),
              ],
            ),),
      ],
      if (userProvider.voidPaymentVisible == true) ...[
        PopupMenuItem<String>(
            value: '3',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  'assets/svg/close-square.svg',
                ),
                Padding(
                  padding: EdgeInsets.only(left: 12.sw),
                  child: Text('Void item', style: kfLargeTitleM),
                ),
              ],
            ),),
      ],
    ],
    elevation: 8.0,
  ).then<void>((String? itemSelected) async {

    final List<OrderLine> lines = await OrderLineDao()
        .queryOrderRows(test[i].salesInvoiceId ?? '');
    double total = 0.0;

    total = lines.length.toDouble();
    if (itemSelected == null) return;

    if (itemSelected == "1") {
      if (total > 0 && lines.length > 1) {
        if (!currentContext.mounted) return;
        showModalBottomSheet<void>(
            context: currentContext,
            isScrollControlled: true,
            isDismissible: true,
            builder: (BuildContext ctx) {
              return SplitBillBottomSheet(
                index: index,
                i: i,
                order: test[i],
                total: total,
              );
            },);
      } else {
        SnackbarService.rawSnackbar(
          backgroundColor: Colors.red,
          message: 'Unable to Split, Only one item present!',
          duration: const Duration(seconds: 2),
        );
      }
    } else if (itemSelected == "2") {
      if (!currentContext.mounted) return;
      showModalBottomSheet<void>(
          context: currentContext,
          isScrollControlled: true,
          isDismissible: true,
          builder: (BuildContext ctx) {
            return MergeBillBottomSheet(
              index: index,
              i: i,
              order: test[i],
              totalOrders: currentContext.read<PaymentProvider>().refreshorders,
            );
          },);
    } else if (itemSelected == "3") {

      if (test[i].salesInvoiceLines != null &&
          test[i].salesInvoiceLines!.isNotEmpty) {
        if (!currentContext.mounted) return;
        await voidOrderLineDialog(currentContext,
            order: test[i], fromPayment: true, isActive: () {},);
      } else {
        SnackbarService.rawSnackbar(
            backgroundColor: Colors.red,
            message: 'Unable to Return, No item present!',
            duration: const Duration(seconds: 2),
);
      }
    }
  });
}
