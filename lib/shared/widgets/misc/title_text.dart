import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:flutter/widgets.dart';

Widget kTitle(
    {required String title,
    String? subtitle,
    Widget? bottom,
    TextStyle titleStyle = kSmallerTitleR,
    TextStyle subtitleStyle = kSmallTitleR,
    String position = 'start',}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 2.0, top: 1),
    child: Column(
      mainAxisAlignment:
          position == 'start' ? MainAxisAlignment.start : MainAxisAlignment.end,
      crossAxisAlignment: position == 'start'
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        Text(title, style: titleStyle.copyWith(color: kGrey)),
        const SizedBox(
          height: 1,
        ),
        bottom ??
            Text(
              '$subtitle',
              style: subtitleStyle,
            ),
      ],
    ),
  );
}
