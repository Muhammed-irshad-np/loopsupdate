import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Widget invoiceBottomBar(BuildContext context) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  return Container(
    decoration: BoxDecoration(
      color: kWhite,
      boxShadow: [
        BoxShadow(
          color: const Color.fromARGB(255, 133, 133, 133).withValues(alpha: 0.2),
          spreadRadius: 2,
          blurRadius: 12,
          offset: const Offset(-3, 3), // changes position of shadow
        ),
      ],
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            kItem(title: 'Subtotal', value: '11.0'),
            kItem(title: 'Tax Exempt', value: '4.0'),
            kItem(title: 'Tax Amount', value: '1.0'),
            const Divider(
              color: kGrey,
            ),
            kItem(title: 'Net Amount', value: '216.0', isBold: true),
            Text(
              'Net Amount in words: Two Hundread and Sixteen',
              style: kSmallTitleR.copyWith(color: themeProvider.primaryColor),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget kItem(
    {String? title = "Item Title", String? value = "", bool isBold = false,}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 2.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title',
          style: isBold ? kSubHeadingSB : kBodyTitleR.copyWith(color: kGrey),
        ),
        Text(
          '$value',
          style: isBold ? kSubHeadingSB : kBodyTitleSB,
        ),
      ],
    ),
  );
}
