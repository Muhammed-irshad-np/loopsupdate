import 'dart:developer';

import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/notifications/notifications.dart'
    show NotificationProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;

import 'package:f2cflutter/features/orders/orders.dart' show VoidOrderProvider;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

Future<void> voidOrderLineDialog(
  BuildContext context, {
  Orders? order,
  bool fromPayment = false,
  void Function()? isActive,
}) async {
  final TextEditingController reasonController = TextEditingController();
  bool emptyReason = false;
  String reasonErrorMessage = "";
  bool isLoading = false;

  if (order!.salesInvoiceLines!.isNotEmpty) {}

  void setSelected(BuildContext context) {
    Provider.of<VoidOrderProvider>(context, listen: false)
        .setAllCheckboxForLine(order.salesInvoiceLines!);
  }

  Widget saveButton(
    BuildContext context, {
    required Orders order,
    required Function setState,
  }) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          isLoading == true
              ? CircularProgressIndicator(
                  color: themeProvider.secondaryHeaderColor,
                  strokeWidth: 3,
                )
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeProvider.secondaryHeaderColor,
                  ),
                  onPressed: () async {
                    if (reasonController.text.isNotEmpty) {
                      await showCupertinoDialog<void>(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext cxt) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              dialogTheme: const DialogThemeData(
                                backgroundColor: Colors.orange,
                              ),
                            ),
                            child: CupertinoAlertDialog(
                              title: const Text("Note!"),
                              content: const Text("Do you want to continue?"),
                              actions: [
                                CupertinoDialogAction(
                                  child: const Text("YES"),
                                  onPressed: () async {
                                    Navigator.of(context).pop();
                                    setState(() {
                                      isLoading = true;
                                    });
                                    order.reason = reasonController.text;
                                    try {
                                      await Provider.of<VoidOrderProvider>(
                                        context,
                                        listen: false,
                                      ).saveVoidOrder(
                                        context,
                                        order: order,
                                        fromPayment: fromPayment,
                                        isCancelledOrder:
                                            Provider.of<VoidOrderProvider>(
                                          context,
                                          listen: false,
                                        ).checkValue,
                                      );
                                    } catch (e) {
                                      log('Error saving void order: $e');
                                    }

                                    setState(() {
                                      isLoading = false;
                                    });
                                    isActive!();
                                    if (!context.mounted) return;
                                    if (fromPayment) {
                                      Navigator.of(context).pop();
                                    } else {
                                      Navigator.of(context).pop();
                                      Navigator.of(context).pop();
                                    }

                                    if (context.mounted) {
                                      final currentContext = context;
                                      Provider.of<NotificationProvider>(
                                        currentContext,
                                        listen: false,
                                      ).fetchNotificationsFromServer(
                                        currentContext,
                                      );
                                    }
                                  },
                                ),
                                CupertinoDialogAction(
                                  child: const Text("NO"),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    } else {
                      emptyReason = true;
                      reasonErrorMessage = "Enter the reason";
                      setState(
                        () {},
                      );
                    }
                  },
                  child: Text(
                    Strings.save,
                    style: kfLargeTitleM,
                  ),
                ),
        ],
      ),
    );
  }

  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      final themeProvider =
          Provider.of<ThemeProvider>(context, listen: false).currentTheme;
      final voidOrderProvider =
          Provider.of<VoidOrderProvider>(context, listen: false);
      if (order.salesInvoiceLines!.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          voidOrderProvider.changeCheckValue(false);
          setSelected(context);
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          voidOrderProvider.changeCheckValue(false);
        });
      }
      return StatefulBuilder(
        builder: (context, setState) {
          return Material(
            child: Container(
              width: MediaQuery.of(context).size.width,
              color: themeProvider.shadowColor,
              child: isLoading == true
                  ? Container(
                      height: MediaQuery.of(context).size.height,
                      width: MediaQuery.of(context).size.width,
                      color: themeProvider.shadowColor,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SpinKitDualRing(
                              color: themeProvider.secondaryHeaderColor,
                              size: 50.0,
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                              context
                                  .watch<VoidOrderProvider>()
                                  .loaderMessageOnVoidScreen,
                              style: kfDisplayTitleSB.copyWith(
                                color: themeProvider.secondaryHeaderColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(8, 35, 8, 8),
                          child: ListView(
                            children: [
                              kTextInputField(
                                controller: reasonController,
                                onChanged: (val) {
                                  reasonErrorMessage = "";
                                  emptyReason = false;
                                  setState(() {});
                                },
                                capitalization: TextCapitalization.none,
                                cursorColour:
                                    themeProvider.secondaryHeaderColor,
                                titleStyle: kfLargeTitleM.copyWith(
                                  color: themeProvider.secondaryHeaderColor,
                                ),
                                title: 'Enter Reason',
                              ),
                              if (order.salesInvoiceLines!.isNotEmpty)
                                Theme(
                                  data: Theme.of(context)
                                      .copyWith(dividerColor: Colors.grey),
                                  child: _createDataTable(
                                    order.salesInvoiceLines!,
                                    context,
                                    setState,
                                  ),
                                ),
                              Visibility(
                                visible: emptyReason,
                                child: Padding(
                                  padding:
                                      EdgeInsets.only(left: 24.sw, top: 5.sh),
                                  child: Text(
                                    '* $reasonErrorMessage',
                                    style: kfLargeTitleM.copyWith(
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 5.0,
                                      left: 5,
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: Checkbox(
                                            value: voidOrderProvider.checkValue,
                                            onChanged: (bool? val) {
                                              if (order
                                                  .salesInvoiceLines!.isEmpty) {
                                                voidOrderProvider
                                                    .changeCheckValue(val!);
                                                setState(() {});
                                              } else {
                                                final bool isExists = order
                                                    .salesInvoiceLines!
                                                    .any(
                                                  (
                                                    OrderLine element,
                                                  ) =>
                                                      element.selectedLine ==
                                                      false,
                                                );
                                                final bool isAllSelected = order
                                                    .salesInvoiceLines!
                                                    .every(
                                                  (
                                                    OrderLine element,
                                                  ) =>
                                                      element.selectedLine ==
                                                      true,
                                                );

                                                if (isAllSelected) {
                                                  if (val == false) {
                                                    voidOrderProvider
                                                        .setAllCheckboxForLine(
                                                      order.salesInvoiceLines!,
                                                      select: false,
                                                    );
                                                  }
                                                  voidOrderProvider
                                                      .changeCheckValue(val!);
                                                } else if (isExists) {
                                                  voidOrderProvider
                                                      .setAllCheckboxForLine(
                                                    order.salesInvoiceLines!,
                                                    select: true,
                                                  );
                                                  voidOrderProvider
                                                      .changeCheckValue(val!);
                                                } else {
                                                  voidOrderProvider
                                                      .setAllCheckboxForLine(
                                                    order.salesInvoiceLines!,
                                                  );
                                                  voidOrderProvider
                                                      .changeCheckValue(val!);
                                                }
                                              }
                                            },
                                            checkColor: themeProvider
                                                .secondaryHeaderColor,
                                            activeColor: Colors.transparent,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            left: 8.0,
                                          ),
                                          child: Text(
                                            fromPayment
                                                ? "Cancel Invoice"
                                                : "Cancel Order",
                                            style: TextStyle(
                                              color: themeProvider
                                                  .secondaryHeaderColor,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  saveButton(
                                    context,
                                    order: order,
                                    setState: setState,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 1,
                          right: 10,
                          child: GestureDetector(
                            onTap: (() {
                              if (fromPayment) {
                                Navigator.of(context).pop();
                              } else {
                                Navigator.of(context).pop();
                                Navigator.of(context).pop();
                              }
                            }),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 5.0),
                              child: SvgPicture.asset(
                                'assets/svg/close-square.svg',
                                colorFilter: ColorFilter.mode(
                                  themeProvider.secondaryHeaderColor,
                                  BlendMode.srcIn,
                                ),
                                height: 30,
                                width: 30,
                                allowDrawingOutsideViewBox: true,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      );
    },
  );
}

DataTable _createDataTable(
    List<OrderLine> lines, BuildContext context, Function setState,) {
  return DataTable(
    columns: _createColumns(context, lines, setState),
    rows: _createRows(lines, context, setState),
  );
}

List<DataColumn> _createColumns(
  BuildContext context,
  List<OrderLine> lines,
  Function setState,
) {
  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false).currentTheme;
  return [
    DataColumn(
      label: GestureDetector(
        onTap: () {
          Provider.of<VoidOrderProvider>(context, listen: false)
              .setGlobalCheck(lines);
          setState(() {});
        },
        child: !context.watch<VoidOrderProvider>().globalCheck
            ? Icon(
                Icons.check_box_outline_blank,
                color: themeProvider.secondaryHeaderColor,
                size: 15,
              )
            : Icon(
                Icons.check_box_outlined,
                color: themeProvider.secondaryHeaderColor,
                size: 15,
              ),
      ),
    ),
    DataColumn(
      label: Text(
        'Items',
        style: kfDisplayTitleMedium.copyWith(
          color: themeProvider.secondaryHeaderColor,
        ),
      ),
    ),
    DataColumn(
      label: Text(
        'Quantity',
        style: kfDisplayTitleMedium.copyWith(
          color: themeProvider.secondaryHeaderColor,
        ),
      ),
    ),
    DataColumn(
      label: Text(
        'Void',
        style: kfDisplayTitleMedium.copyWith(
          color: themeProvider.secondaryHeaderColor,
        ),
      ),
    ),
    DataColumn(
      label: Text(
        'Action',
        style: kfDisplayTitleMedium.copyWith(
          color: themeProvider.secondaryHeaderColor,
        ),
      ),
    ),
  ];
}

List<DataRow> _createRows(
    List<OrderLine> lines, BuildContext context, Function setState,) {
  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false).currentTheme;
  final voidOrderProvider =
      Provider.of<VoidOrderProvider>(context, listen: false);
  return lines
      .map(
        (line) => DataRow(
          cells: [
            DataCell(
              InkWell(
                onTap: () {
                  voidOrderProvider.setSelectedLine(line, lines);

                  setState(() {});
                },
                child: line.selectedLine == true
                    ? Icon(
                        Icons.check_box_outlined,
                        color: themeProvider.secondaryHeaderColor,
                        size: 15,
                      )
                    : Icon(
                        Icons.check_box_outline_blank,
                        color: themeProvider.secondaryHeaderColor,
                        size: 15,
                      ),
              ),
            ),
            DataCell(
              Text(
                line.productName ?? "",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),
            ),
            DataCell(
              Text(
                double.tryParse(line.qty?.toString() ?? "0.0")
                        ?.toStringAsFixed(0) ??
                    "0.0",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),
            ),
            DataCell(
              Row(
                children: [
                  if ((double.parse(line.qty?.toString() ?? "0.0") > 1.0) &&
                      (double.parse(line.voidQuantity!) != 1.0)) ...[
                    InkWell(
                      onTap: !line.selectedLine
                          ? null
                          : () {
                              double qty = double.parse(line.voidQuantity!);
                              qty -= 1;
                              line.voidQuantity = qty.toString();

                              setState(() {});
                              voidOrderProvider.checkForCheckValue(lines);
                            },
                      child: Container(
                        color: themeProvider.secondaryHeaderColor
                            .withValues(alpha: 0.15),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.sw,
                            vertical: 4.sh,
                          ),
                          child: SvgPicture.asset(
                            'assets/svg/subtract-small.svg',
                            width: 16.sw,
                            height: 16.sw,
                          ),
                        ),
                      ),
                    ),
                  ],
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.sw),
                    child: Text(
                      double.tryParse(
                            line.voidQuantity ?? line.qty?.toString() ?? "0.0",
                          )?.toStringAsFixed(0) ??
                          "0.0",
                      style: kfDisplayTitleSB.copyWith(
                        color: themeProvider.secondaryHeaderColor,
                      ),
                    ),
                  ),
                  if ((double.parse(line.voidQuantity!) <
                      double.parse(line.qty?.toString() ?? "0.0"))) ...[
                    InkWell(
                      onTap: !line.selectedLine
                          ? null
                          : () {
                              double qty = double.parse(line.voidQuantity!);
                              qty += 1;
                              line.voidQuantity = qty.toString();
                              setState(() {});
                              voidOrderProvider.checkForCheckValue(lines);
                            },
                      child: Container(
                        color: themeProvider.secondaryHeaderColor
                            .withValues(alpha: 0.15),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.sw,
                            vertical: 4.sh,
                          ),
                          child: SvgPicture.asset(
                            'assets/svg/add-small.svg',
                            width: 16.sw,
                            height: 16.sw,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            DataCell(
              DropdownButtonHideUnderline(
                child: Theme(
                  data: Theme.of(context).copyWith(
                    canvasColor: themeProvider.primaryColorLight,
                  ),
                  child: DropdownButton<String>(
                    value: line.selectedAction,
                    isDense: true,
                    hint: const Text('Select Action'),
                    onChanged: (newVal) {
                      line.selectedAction = newVal;
                      line.selectedAction == "Damage"
                          ? line.damage = "1"
                          : line.selectedAction == "Resell"
                              ? line.damage = "0"
                              : line.damage = "2";
                      setState(() {});
                    },
                    icon: SizedBox(
                      width: 20.sw,
                      height: 20.sh,
                      child: SvgPicture.asset('assets/svg/dropdown-icon.svg'),
                    ),
                    items: (line.actions as List<dynamic>?)
                        ?.map<DropdownMenuItem<String>>((dynamic data) {
                      return DropdownMenuItem(
                        value: (data as String?) ?? "",
                        child: Text(
                          data ?? "",
                          style: kfDisplayTitleM.copyWith(
                            color: themeProvider.secondaryHeaderColor,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      )
      .toList();
}

Widget singleOrderLine(OrderLine line, BuildContext context) {
  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false).currentTheme;
  return SizedBox(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        title: Row(
          children: [
            Expanded(
              child: Icon(
                Icons.check_box_outline_blank,
                color: themeProvider.secondaryHeaderColor,
                size: 15,
              ),
            ),
            Expanded(
              child: Text(
                line.productName ?? "",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),
            ),
            Expanded(
              child: Text(
                line.qty?.toString() ?? "0.0",
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  InkWell(
                    onTap: () {},
                    child: Container(
                      color: themeProvider.secondaryHeaderColor
                          .withValues(alpha: 0.15),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.sw,
                          vertical: 4.sh,
                        ),
                        child: SvgPicture.asset(
                          'assets/svg/subtract-small.svg',
                          width: 16.sw,
                          height: 16.sw,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.sw),
                    child: Text(
                      double.parse(line.qty?.toString() ?? "0.0")
                          .round()
                          .toString(),
                      style: kfDisplayTitleSB.copyWith(
                        color: themeProvider.secondaryHeaderColor,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {},
                    child: Container(
                      color: themeProvider.secondaryHeaderColor
                          .withValues(alpha: 0.15),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.sw,
                          vertical: 4.sh,
                        ),
                        child: SvgPicture.asset(
                          'assets/svg/add-small.svg',
                          width: 16.sw,
                          height: 16.sw,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(
                getStatus(line.vflag),
                style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String getStatus(String? val) {
  if (val == null) {
    return "Not prepared";
  }
  if (val == "0") {
    return "Prepared";
  }
  if (val == "1") {
    return "Served";
  }
  return "";
}
