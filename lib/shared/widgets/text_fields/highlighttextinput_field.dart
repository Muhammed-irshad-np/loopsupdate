import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

Widget kHighlightTextInutField({
  required TextEditingController controller,
  String? Function(String?)? validator,
  bool enabled = true,
  void Function(String)? onChanged,
  Color? fillColor,
  Widget? prefixText,
  Widget? prefixIcon,
  TextInputType? keyboard,
  TextCapitalization? capitalization,
  String? placeholder,
  TextStyle? titleStyle,
  EdgeInsetsGeometry? fieldPadding = const EdgeInsets.all(10),
  EdgeInsetsGeometry? contentPadding = const EdgeInsets.all(0),
}) {
  return Container(
    padding: fieldPadding,
    child: TextFormField(
      enabled: enabled,
      style: kHeadTitleM.copyWith(letterSpacing: -0.3),
      decoration: InputDecoration(
        isCollapsed: true,
        border: InputBorder.none,
        contentPadding: contentPadding,
        hintText: placeholder,
        hintStyle: kHeadTitleM.copyWith(color: kGrey),
        prefix: prefixText,
        prefixIcon: prefixIcon,
        prefixIconConstraints:
            const BoxConstraints(maxWidth: 15, maxHeight: 15),
        suffixIconConstraints:
            const BoxConstraints(maxWidth: 15, maxHeight: 15),
        suffixIcon: SvgPicture.asset(
          'assets/svg/widgets/pencil.svg',
          width: 15,
          height: 15,
        ),
      ),
    ),
  );
}
