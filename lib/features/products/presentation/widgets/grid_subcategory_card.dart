import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/products/data/models/category_model.dart' show SubCategoryItemsBasedOnCategory;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:f2cflutter/core/constants/app_colors.dart';

Widget gridSubCategoryCard(SubCategoryItemsBasedOnCategory item,
    {bool? isOutOfStock = false,}) {
  return StatefulBuilder(builder: (context, setState) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return Container(
        padding: EdgeInsets.only(
            top: 12.sh, left: 16.sw, right: 16.sw, bottom: 13.sh,),

        decoration: BoxDecoration(
            gradient: item.isSelectedSubCategoryItem == true
                ? LinearGradient(
                    begin: const FractionalOffset(0, 0),
                    end: const FractionalOffset(3, 0),
                    colors: [
                      themeProvider.secondaryHeaderColor,
                      themeProvider.primaryColorLight,
                    ],
                  )
                : LinearGradient(colors: [
                    themeProvider.primaryColor,
                    themeProvider.primaryColor,
                  ],),
            borderRadius: BorderRadius.circular(3),),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment
                  .spaceBetween, // ignore: prefer_const_literals_to_create_immutables
              children: [
                Text(
                  item.code ?? "",
                  style: kfSmallerTitleR.copyWith(
                      color: item.isSelectedSubCategoryItem!
                          ? themeProvider.primaryColor
                          : themeProvider.scaffoldBackgroundColor,),
                ),
                Text(item.rate ?? 0.toString(),
                    style: kfSmallTitleR.copyWith(
                        color: item.isSelectedSubCategoryItem!
                            ? themeProvider.primaryColor
                            : themeProvider.scaffoldBackgroundColor,
                        fontWeight: FontWeight.bold,),),
              ],
            ),
            SizedBox(
              height: 12.sh,
            ),
            Text(
              item.name!,
              maxLines: 3,
              style: kfExtraLargeTitlem.copyWith(
                  color: item.isSelectedSubCategoryItem!
                      ? themeProvider.primaryColor
                      : themeProvider.secondaryHeaderColor,),

            ),
            const Spacer(),
            isOutOfStock!
                ? Text('Out of stock',
                    style: kfDisplayTitleM.copyWith(color: kPink),)
                : Text(isOutOfStock ? 'Out of stock' : '',
                    style: kfDisplayTitleM.copyWith(
                        color: item.isSelectedSubCategoryItem!
                            ? themeProvider.primaryColor
                            : themeProvider.secondaryHeaderColor,),),
          ],
        ),);
  },);
}
