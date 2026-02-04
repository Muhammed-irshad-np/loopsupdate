import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/core/constants/app_values.dart';

class SeatHint extends StatelessWidget {
   SeatHint({super.key});

  final List<Map<String, dynamic>> seatDetails = [
    {'title': 'Seat occupied', 'color': seatOccupied},
    {'title': 'Available seat', 'color': seatAvailable},
    {'title': 'Seated', 'color': seated},
  ];
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return SizedBox(
      width: 200,
      height: 50,
      child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: seatDetails.length,
          itemBuilder: (context, index) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 25.w,
                  width: 25.w,
                  decoration: BoxDecoration(
                      color: seatDetails[index]['color'] == seated
                          ? seatedTable
                          : seatDetails[index]['color'] == seatOccupied
                              ? themeProvider.primaryColorLight
                              : themeProvider.secondaryHeaderColor,
                      borderRadius:
                          const BorderRadius.all(Radius.circular(3.5)).w,),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0).w,
                  child: Text(
                    seatDetails[index]['title'] as String,
                    style: kfSmallerTitleLight.copyWith(
                        color: themeProvider.cardColor,),
                  ),
                ),
              ],
            );
          },),
    );
  }
}
