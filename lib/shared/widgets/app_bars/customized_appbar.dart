import 'package:f2cflutter/shared/widgets/text_fields/textinput_field.dart';
// import 'package:f2cflutter/components/scale.dart';
// import 'package:f2cflutter/constants/color_constants.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

Widget kCustomizedAppBar(TextEditingController controller, BuildContext context) {
  return PreferredSize(
    preferredSize: const Size.fromHeight(60),
    child: Row(
      children: [
        kSearchBarWidget(controller, context),
      ],
    ),
  );
}

Builder kSearchBarWidget(TextEditingController controller, BuildContext context) {
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
  return Builder(builder: (context) {
    return SizedBox(
        height: MediaQuery.of(context).size.height * 0.08,
        width: MediaQuery.of(context).size.width * 0.25,
        child: Container(
          // constraints: BoxConstraints(
          //   maxHeight: MediaQuery.of(context).size.height * 0.1,
          //   minHeight: MediaQuery.of(context).size.height * 0.09,
          //   minWidth: MediaQuery.of(context).size.width * 0.2,
          //   maxWidth: MediaQuery.of(context).size.width * 0.3,
          // ),

          // height: 50.sh,
          // width: 296.sw,
          child: kTextInputField(
            prefix: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SvgPicture.asset(
                    'assets/svg/search.svg',
                  ),
                  SvgPicture.asset(
                    'assets/svg/vertical-line.svg',
                  ),
                  // const VerticalDivider(
                  //   color: themeProvider.secondaryHeaderColor,
                  //   // indent: 8,
                  //   // endIndent: 8,
                  // )
                ],
              ),
            ),
            controller: controller,
            title: 'Search by code or name',
            enabledColor: themeProvider.primaryColor,
            fillColor: themeProvider.primaryColor,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
            titleStyle: kfSmallTitleR.copyWith(
                color: themeProvider.secondaryHeaderColor.withValues(alpha: 0.5),),
            keyboard: TextInputType.name,
          ),
        ),);
  },);
}
