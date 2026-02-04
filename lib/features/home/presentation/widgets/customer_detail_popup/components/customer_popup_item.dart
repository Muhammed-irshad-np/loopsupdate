import 'package:f2cflutter/features/customers/customers.dart' show Customer;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CustomerPopupItem {
  static Widget builder(BuildContext context, Customer? item, bool isSelected) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: !isSelected
          ? null
          : BoxDecoration(
              border: Border.all(color: themeProvider.secondaryHeaderColor),
              borderRadius: BorderRadius.circular(5),
              color: Colors.white,
            ),
      child: ListTile(
        selected: isSelected,
        selectedColor: themeProvider.secondaryHeaderColor,
        title: item?.mobileNo != null
            ? Text("${item?.customerName} (${item?.mobileNo})")
            : Text(item?.customerName ?? ''),
      ),
    );
  }
}
