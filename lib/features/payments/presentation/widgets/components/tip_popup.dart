
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

Future<dynamic> tipDialog(BuildContext context) async {
  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false).currentTheme;
  return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setState) {
          return Material(
              child: Container(
                  width: MediaQuery.of(context).size.width,
                  color: themeProvider.scaffoldBackgroundColor,
                  child: Stack(children: [
                    Column(
                      children: [
                        Text(
                          "Add Tips",
                          style: kfLargeTitleM.copyWith(
                              color: themeProvider.secondaryHeaderColor,),
                        ),
                      ],
                    ),
                    Positioned(
                      top: -5,
                      right: -1,
                      child: GestureDetector(
                        onTap: (() {
                          Navigator.of(context).pop();
                        }),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: SvgPicture.asset(
                            'assets/svg/close-square.svg',
                            colorFilter: ColorFilter.mode(themeProvider.secondaryHeaderColor, BlendMode.srcIn),
                            height: 20,
                            width: 20,
                            allowDrawingOutsideViewBox: true,
                          ),
                        ),
                      ),
                    ),
                  ],),),);
        },);
      },);
}
