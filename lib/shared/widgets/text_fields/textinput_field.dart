// ignore_for_file: use_key_in_widget_constructors

import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:flutter/services.dart';

Widget kTextInputField(
    {required TextEditingController controller,
    bool enabled = true,
    Widget? prefix,
    Widget? suffix,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    void Function(String)? onFieldSubmitted,
    Color? fillColor,
    Color? enabledColor,
    Color? cursorColour,
    TextInputType? keyboard,
    TextCapitalization? capitalization,
    InputDecoration? decoration,
    String? title,
    TextStyle? titleStyle,
    int? maxLines = 1,
    int? maxLength,
    bool mobile = false,
    double? cursorHeight,
    double? cursorWidth,
    List<TextInputFormatter>? inputFormatters,
    bool password = false,
    bool autoFocus = false,
    bool isDense = false,
    double padding = 0,
    EdgeInsetsGeometry? contentPadding =
        const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
    Key? key,
    FocusNode? focusNode,
    TextInputAction? inputAction,}) {
  return TextFormField(
    focusNode: focusNode,
    enabled: enabled,
    // autofocus: autoFocus,
    cursorColor: cursorColour,

    textCapitalization: capitalization ?? TextCapitalization.words,
    maxLength: maxLength,
    inputFormatters: inputFormatters ?? [],
    maxLines: maxLines,
    keyboardType: keyboard ?? TextInputType.visiblePassword,
    controller: controller,
    obscureText: password,
    validator: validator,
    style: titleStyle ?? kSmallTitleR,
    // textAlign: TextAlign.center,
    onChanged: onChanged,
    // textInputAction: inputAction,
    onFieldSubmitted: onFieldSubmitted,
    decoration: decoration ??
        InputDecoration(
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: kPrimaryColor, width: 1),
          ),
          enabledBorder: OutlineInputBorder(
            // width: 0.0 produces a thin "hairline" border

            borderSide:
                BorderSide(color: enabledColor ?? Colors.grey, width: 0.0),
          ),
          // errorBorder:  OutlineInputBorder(
          //   borderSide: BorderSide(color: Colors.red, width: 0,style: BorderStyle.solid),
          // ) ,
          prefixIcon: prefix,
          suffixIcon: suffix,
          suffixIconConstraints:
              const BoxConstraints(maxHeight: 60, maxWidth: 60),
          prefixIconConstraints:
              const BoxConstraints(maxHeight: 60, maxWidth: 60),
          filled: true,
          counterText: "",
          contentPadding: contentPadding,
          fillColor: fillColor ?? Colors.black12,
          prefixText: mobile ? '+91 ' : null,
          // border: InputBorder.none,
          //

          // borderRadius: BorderRadius.circular(5),
          // borderSide: const BorderSide(width: 0, style: BorderStyle.solid)),
          // ),

          hintText: title,
          hintStyle: titleStyle ?? kSmallTitleM,
          errorStyle: TextStyle(color: Colors.red[600]),
        ),
  );
}
