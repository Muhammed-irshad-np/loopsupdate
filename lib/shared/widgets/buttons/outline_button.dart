import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';

Widget kOutlineButton(
    {String? title,
    bool loading = false,
    TextStyle? titleStyle,
    double height = 10,
    double width = 10,
    Color borderColor = Colors.grey,
    bool border = true,
    EdgeInsetsGeometry? margin,
    void Function()? onPressed,}) {
  return SizedBox(
    // margin: margin,
    height: height,
    width: width,
    child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        // backgroundColor:
        //     onPressed == null ? kGrey : backgroundColor ?? Colors.white,
        shadowColor: kGrey,
        // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: border
            ? BorderSide(width: 1, color: borderColor)
            : BorderSide(width: 0, color: borderColor),
      ),
      child: loading
          ? const SizedBox(
              height: 25,
              width: 25,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),)
          : Text.rich(
              TextSpan(
                text: title ?? 'Button',
                style: titleStyle ?? kSubHeadingSB,
              ),
            ),
    ),
  );
}
