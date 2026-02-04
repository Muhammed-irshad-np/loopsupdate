import 'package:f2cflutter/shared/widgets/misc/scale.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'package:f2cflutter/features/products/products.dart' show Products;

Widget chefProductGridCard(Products product, BuildContext context) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  return Container(
      padding:
          EdgeInsets.only(top: 12.sh, left: 16.sw, right: 16.sw, bottom: 13.sh),
      decoration: BoxDecoration(
          gradient:

              !product.selectedProduct!
                  ? LinearGradient(colors: [
                      themeProvider.primaryColor,
                      themeProvider.primaryColor,
                    ],)
                  : LinearGradient(
                      begin: const FractionalOffset(0, 0),
                      end: const FractionalOffset(3, 0),
                      colors: [
                        themeProvider.secondaryHeaderColor,
                        themeProvider.primaryColorLight,
                      ],
                    ),
          borderRadius: BorderRadius.circular(3),),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                product.productId.toString(),
                style: kfSmallerTitleR.copyWith(
                    color: !product.selectedProduct!

                        ? themeProvider.scaffoldBackgroundColor
                        : themeProvider.primaryColor,),
              ),
            ],
          ),
          SizedBox(
            height: 12.sh,
          ),
          Text(
            product.productName!,
            style: kfBodyTitleSB.copyWith(
                color: !product.selectedProduct!

                    ? themeProvider.secondaryHeaderColor
                    : themeProvider.primaryColor,),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
        ],
      ),);
}
