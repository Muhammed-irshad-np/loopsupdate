import 'package:f2cflutter/core/constants/app_colors.dart';
import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

Widget infoCard(BuildContext context) {
  final DateTime current = DateTime.now();
  final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;

  String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 5) {
      return 'Good Night';
    }
    if (hour < 12) {
      return 'Good Morning';
    }
    if (hour < 17) {
      return 'Good Afternoon';
    }
    if (hour < 20) {
      return 'Good Evening';
    }
    return 'Good Night';
  }

  return Consumer<UserProvider>(builder: (context, data, child) {
    return Container(
      margin: const EdgeInsets.fromLTRB(15, 15, 15, 0),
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
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 5),
            padding: const EdgeInsets.all(5),
            height: 35,
            width: 35,
            decoration:
                const BoxDecoration(color: kGreyLight, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: SvgPicture.asset('assets/svg/widgets/sun.svg'),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                  child: Text(
                '${greeting()}, ${data.user.firstName} ${data.user.address2}',
                style: kSubHeadingM,
              ),),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(DateFormat('dd EEEE').format(current),
                  style:
                      kSubHeadingM.copyWith(color: themeProvider.primaryColor),),
              StreamBuilder(
                stream: Stream<dynamic>.periodic(const Duration(minutes: 1)),
                builder: (context, snapshot) {
                  return Text(
                    DateFormat('hh:mm a').format(current),
                    style: kSubHeadingM.copyWith(
                        color: themeProvider.primaryColor,),
                  );
                },
              ),
            ],
          ),
          Text(
            DateFormat('MMMM yyy').format(current),
            style: kSmallTitleM.copyWith(color: kGrey),
          ),
        ],
      ),
    );
  },);
}
