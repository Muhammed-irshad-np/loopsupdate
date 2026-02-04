import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

Widget kIconButton(
    {void Function()? onPressed,
    required String icon,
    Color? color,
    Color? backgroundColor,
    double? iconSize = 32,}) {
  return Container(
    decoration: BoxDecoration(
      color: backgroundColor ?? Colors.transparent,
      shape: BoxShape.circle,
    ),
    width: iconSize,
    height: iconSize,
    child: IconButton(
      splashRadius: 20,
      onPressed: onPressed,
      icon: SvgPicture.asset(
        icon,
        colorFilter: color != null ? ColorFilter.mode(color, BlendMode.srcIn) : null,
        width: iconSize,
      ),
    ),
  );
}
