import 'dart:developer';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/constants/app_strings.dart';
import 'package:f2cflutter/core/extensions/number_extension.dart' show formatNum;
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class TableDropdown extends StatelessWidget {

  const TableDropdown({
    super.key,
    required this.selectedTable,
    required this.orders,
    required this.onChanged,
  });
  final String? selectedTable;
  final List<Orders> orders;
  final void Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
      width: 200.sw,
      padding: EdgeInsets.symmetric(vertical: 5.sh, horizontal: 5.sw),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            width: 1.0,
            color: themeProvider.secondaryHeaderColor.withValues(alpha: 0.17),
          ),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: Theme(
          data: Theme.of(context).copyWith(
            canvasColor: themeProvider.primaryColorLight,
          ),
          child: DropdownButton<String>(
            isExpanded: true,
            value: selectedTable,
            hint: const Text('Select Table'),
            onChanged: onChanged,
            icon: SizedBox(
              width: 15.sw,
              height: 15.sh,
              child: SvgPicture.asset('assets/svg/dropdown-icon.svg'),
            ),
            items: orders.isNotEmpty
                ? orders.toSet().map<DropdownMenuItem<String>>((data) {
                    return DropdownMenuItem(
                      value: (data.invoiceNo as String?) ?? "",
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              (data.invoiceNo as String?) ?? "select",
                              style: kfBodyTitleM.copyWith(
                                color: themeProvider.secondaryHeaderColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              _getOrderTypeLabel(data),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: kfBodyTitleM.copyWith(
                                color: themeProvider.secondaryHeaderColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList()
                : null,
          ),
        ),
      ),
    );
  }

  String _getOrderTypeLabel(Orders data) {
    if (data.invoiceTypeId == "10") {
      return "(${data.paxCount ?? 0}P/T${data.tableNo})";
    } else if (data.invoiceTypeId == "20") {
      return "(TA)";
    } else if (data.invoiceTypeId == "30") {
      return "(DL)";
    }
    return "Select";
  }
}

class OrderLineListView extends StatelessWidget {

  const OrderLineListView({
    super.key,
    required this.currentOrder,
    required this.onAdd,
    required this.onSubtract,
    required this.onRefresh,
    required this.orderLineCardBuilder,
  });
  final Orders? currentOrder;
  final void Function(int index) onAdd;
  final void Function(int index) onSubtract;
  final VoidCallback onRefresh;
  final Widget Function(OrderLine orderLine, {
    required VoidCallback onAdd,
    required Orders? lorder,
    required VoidCallback onRefresh,
    required VoidCallback onSubtract,
  }) orderLineCardBuilder;

  @override
  Widget build(BuildContext context) {
    final productsProvider = context.read<ProductsProvider>();

    if (productsProvider.orderLinesUnique.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(left: 16.sw),
        child: SizedBox(
          height: 425.sh,
          width: 278.sw,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(left: 16.sw),
      child: SizedBox(
        height: 425.sh,
        width: 278.sw,
        child: ListView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          itemCount: productsProvider.orderLinesUnique.length,
          itemBuilder: (BuildContext context, int index) {
            log(" building order line card...");
            return orderLineCardBuilder(
              productsProvider.orderLinesUnique[index],
              onAdd: () => onAdd(index),
              lorder: currentOrder,
              onRefresh: onRefresh,
              onSubtract: () => onSubtract(index),
            );
          },
        ),
      ),
    );
  }
}

class TotalPriceSection extends StatelessWidget {

  const TotalPriceSection({
    super.key,
    required this.totalNet,
  });
  final double? totalNet;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

    return Padding(
      padding: EdgeInsets.only(left: 16.sw, right: 16.sw, bottom: 11.sh),
      child: Container(
        padding: EdgeInsets.all(12.sd),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: themeProvider.primaryColorDark,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: 12.sh),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${Strings.total}     ',
                      style: kfSmallTitleSB.copyWith(
                        color: themeProvider.secondaryHeaderColor,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    Text(
                      formatNum(totalNet.toString()),
                      style: kfDisplayTitleSB.copyWith(
                        color: themeProvider.cardColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OrderActionButtons extends StatelessWidget {

  const OrderActionButtons({
    super.key,
    required this.updateBtnCheck,
    required this.updateBtnCheckForString,
    required this.currentOrder,
    required this.onSubmitOrUpdate,
    required this.onPrint,
  });
  final int updateBtnCheck;
  final int updateBtnCheckForString;
  final Orders? currentOrder;
  final VoidCallback onSubmitOrUpdate;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final productsProvider = context.read<ProductsProvider>();

    return Padding(
      padding: EdgeInsets.only(left: 16.sw, right: 16.sw),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: 46.sh,
            width: 132.sw,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: updateBtnCheck == 1 && currentOrder?.vflag != "3"
                    ? themeProvider.secondaryHeaderColor
                    : themeProvider.secondaryHeaderColor.withValues(alpha: 0.2),
              ),
              onPressed: productsProvider.deviceList.isNotEmpty
                  ? onSubmitOrUpdate
                  : null,
              child: Text(
                updateBtnCheckForString == 1
                    ? Strings.updateOrder
                    : Strings.submitOrder,
                style: kfDisplayTitleSB,
              ),
            ),
          ),
          SizedBox(
            height: 44.sh,
            width: 132.sw,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.secondaryHeaderColor,
              ),
              onPressed: productsProvider.deviceList.isNotEmpty
                  ? onPrint
                  : null,
              child: Text(
                Strings.print,
                style: kfDisplayTitleSB,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
