import 'package:f2cflutter/features/dashboard/data/models/menu_model.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';

Widget menucard(MenuModel item, BuildContext context) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  return Container(
    height: 70,
    width: 70,
    decoration: BoxDecoration(
      color: kWhite,
      borderRadius: BorderRadius.circular(10),
      boxShadow: [
        BoxShadow(
          color: const Color.fromARGB(255, 228, 228, 228).withValues(alpha: 0.8),
          spreadRadius: 1,
          blurRadius: 12,
          offset: const Offset(0, 3), // changes position of shadow
        ),
      ],
    ),
    alignment: Alignment.center,
    padding: const EdgeInsets.all(10),
    child: InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        item.route,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            height: 10,
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.asset(
                '${item.icon}',
                colorFilter: ColorFilter.mode(themeProvider.primaryColor, BlendMode.srcIn),
                height: 35,
                width: 35,
              ),
              Visibility(
                visible: item.count != 0,
                child: Positioned(
                  right: -5,
                  top: -10,
                  child: Container(
                    height: 25,
                    width: 25,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.fromARGB(255, 210, 37, 25),),
                    child: Text(
                      '${item.count}',
                      maxLines: 1,
                      style: kSmallerTitleB.copyWith(color: kWhite),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 5,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 30),
            child: Text(
              '${item.title}',
              textAlign: TextAlign.center,
              style: kBodyTitleR,
            ),
          ),
        ],
      ),
    ),
  );
}
