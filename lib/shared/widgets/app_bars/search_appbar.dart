import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/services/navigation_service.dart';
import 'package:flutter/material.dart';

AppBar kSearchAppbar({
  String title = 'Title',
  PreferredSizeWidget? bottom,
}) {
  final NavigationService navigation = NavigationService();
  return AppBar(
    leading: IconButton(
      onPressed: () => navigation.pop(),
      icon: const Icon(
        Icons.arrow_back_rounded,
        size: 30,
      ),
    ),
    backgroundColor: kPrimaryColor,
    bottom: bottom,
    elevation: 0,
    centerTitle: true,
    actions: [
      Padding(
        padding: const EdgeInsets.all(10.0),
        child: Text(
          title,
          style: kLargeTitleM.copyWith(color: kWhite),
        ),
      ),
    ],
  );
}
