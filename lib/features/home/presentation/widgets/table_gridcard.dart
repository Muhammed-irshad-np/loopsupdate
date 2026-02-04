
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/tables/data/models/tables_model.dart' show TableModel;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

Widget gridTableCard(TableModel? item, BuildContext context) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

  return item != null
      ? StatefulBuilder(builder: (context, setState) {
          return Container(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),

              decoration: BoxDecoration(
                  color: item.tobeLocked == true
                      ? Colors.red.withValues(alpha: 0.1)
                      : item.isSelectedTable == true
                          ? Colors.green.withValues(alpha: 0.1)
                          : themeProvider.primaryColor,
                  border: item.tobeLocked == true
                      ? Border.all(color: Colors.red.withValues(alpha: 0.3), width: 1)
                      : item.isSelectedTable == true
                          ? Border.all(
                              color: Colors.green.withValues(alpha: 0.3), width: 1,)
                          : null,
                  borderRadius: BorderRadius.circular(3),),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.tableNo} / ${item.area}',
                          softWrap: false,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: kfBodyTitleM.copyWith(
                              color: themeProvider.scaffoldBackgroundColor,),
                        ),
                      ),
                      item.tobeLocked == true
                          ? Tooltip(
                              message: "Table is fully occupied",
                              child: Icon(
                                Icons.lock,
                                color: Colors.red,
                                size: 20.w,
                              ),
                            )
                          : item.isSelectedTable == true
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: SvgPicture.asset(
                                      'assets/svg/square-checkbox-selected.svg',),)
                              : SizedBox(
                                  width: 20.w,
                                  height: 20.h,
                                  child: SvgPicture.asset(
                                    'assets/svg/square-unselected.svg',
                                    colorFilter: ColorFilter.mode(themeProvider.primaryColorDark, BlendMode.srcIn),
                                  ),),
                    ],
                  ),
                  const Spacer(),
                  Text('Available :${item.maxCount}',
                      style: kfSmallerTitleL.copyWith(
                          color: themeProvider.secondaryHeaderColor,),),
                ],
              ),);
        },)
      : Container();
}
