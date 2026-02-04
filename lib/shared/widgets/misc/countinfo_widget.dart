import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

Widget kCountWidget(
    {required String icon,
    double scale = 1.0,
    Color? primary = kPrimaryColor,
    Color? primaryLight = kPrimaryColorLight,
    dynamic count = 0,
    bool isDouble = false,
    String title = 'Title',}) {
  return Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: primary,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration:
                  BoxDecoration(color: primaryLight, shape: BoxShape.circle),
              height: 40,
              width: 40,
              padding: const EdgeInsets.all(3),
              child: Transform.scale(
                scale: scale,
                child: SvgPicture.asset(
                  icon,
                  colorFilter: ColorFilter.mode(primary!, BlendMode.srcIn),
                ),
              ),
            ),
            Expanded(
              child: Text(
                isDouble
                    ? (count as num).toDouble().toStringAsFixed(2)
                    : (count as num).toStringAsFixed(0),
                style: kLargeTitleSB.copyWith(color: kWhite, height: 1),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 8,
        ),
        Text(
          title,
          style: kSubHeadingM.copyWith(color: kWhite),
        ),
      ],
    ),
  );
}
