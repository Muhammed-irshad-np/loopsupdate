import 'package:f2cflutter/shared/widgets/misc/scale.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/kot/kot.dart' show KotTabs, KotProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class KotTabsWidget extends StatelessWidget {
  const KotTabsWidget({super.key, required this.kotTab});
  final KotTabs kotTab;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return Consumer<KotProvider>(builder: (context, data, child) {
      return Container(
        width: 210.sw,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
        ),
        constraints: BoxConstraints(minWidth: 150.sw, maxWidth: 228.sw),
        child: Padding(
          padding: EdgeInsets.only(left: 20.sw, right: 20.sw),
          child: Row(
            children: [
              Text(
                kotTab.status.toString(),
                textAlign: TextAlign.center,
                style: kLargeTitleSB.copyWith(
                    fontSize: fsize18,
                    color: kotTab.isTapped
                        ? themeProvider.scaffoldBackgroundColor
                        : themeProvider.scaffoldBackgroundColor,),
              ),
              Padding(
                padding: EdgeInsets.only(left: 8.sw),
                child: CircleAvatar(
                  backgroundColor: kotTab.isTapped
                      ? themeProvider.scaffoldBackgroundColor
                      : themeProvider.scaffoldBackgroundColor,
                  radius: 10,
                  child: Text(
                    kotTab.quantity.toString(),
                    style: kLargeTitleM.copyWith(
                        fontSize: fsize12,
                        color: kotTab.isTapped
                            ? themeProvider.scaffoldBackgroundColor
                            : themeProvider.scaffoldBackgroundColor,),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },);
  }
}
