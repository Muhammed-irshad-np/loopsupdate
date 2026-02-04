import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:flutter/material.dart';

Widget kFormTextInputField({
  required TextEditingController controller,
  String? Function(String?)? validator,
  void Function(String)? onChanged,
  Color? fillColor,
  TextInputType? keyboard,
  TextCapitalization? capitalization,
  String? title = 'Input Title',
  String? placeholder,
  TextStyle? titleStyle,
  EdgeInsetsGeometry? fieldPadding = const EdgeInsets.all(10),
  EdgeInsetsGeometry? contentPadding = const EdgeInsets.all(0),
  bool isRequired = false,
}) {
  return Container(
    padding: fieldPadding,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          textScaler: const TextScaler.linear(0.9),
          text: TextSpan(
            text: '$title',
            style: kSmallTitleR.copyWith(color: kGrey),
            children: <TextSpan>[
              TextSpan(
                  text: isRequired ? '*' : '',
                  style: kSmallTitleR.copyWith(color: kRed),),
            ],
          ),
        ),
        TextFormField(
          // style: kBodyTitleM.copyWith(letterSpacing: -0.3),
          decoration: InputDecoration(
            isCollapsed: true,
            contentPadding: contentPadding,
            hintText: placeholder,
            hintStyle: kSmallTitleM.copyWith(color: kGrey1, letterSpacing: 0),
            border: InputBorder.none,
          ),
        ),
      ],
    ),
  );
}
