import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Widget onGoingOrders(
  BuildContext context,
  int index,
  int i,
  double width,
  double height,
  Map<dynamic, dynamic> tempOrderType,
) {
  final themeProvider = Provider.of<ThemeProvider>(context, listen: false).currentTheme;
  final orders = (tempOrderType[index] as List<dynamic>);
  
  if (i >= orders.length || orders[i] is! Orders) {
    return const SizedBox();
  }
  
  final order = orders[i] as Orders;
  
  return Container(
    height: height,
    width: width,
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: themeProvider.primaryColorLight,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          order.invoiceNo?.toString() ?? '',
          style: TextStyle(
            color: themeProvider.cardColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          order.customerName?.toString() ?? 'No Customer',
          style: TextStyle(
            color: themeProvider.secondaryHeaderColor,
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Text(
          'Invoice: ${order.invoiceNo?.toString() ?? 'N/A'}',
          style: TextStyle(
            color: themeProvider.cardColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
