
import 'package:f2cflutter/features/auth/auth.dart' show Avatars;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

Widget avatarCard(Avatars avatar, BuildContext context) {
  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false).currentTheme;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Image.asset(
        'assets/logo/user.png',
        color: themeProvider.secondaryHeaderColor,
        height: 150.h,
        width: 150.w,
      ),
      SizedBox(
        height: 5.h,
      ),
      avatar.userName == null
          ? const Text("")
          : Text(
              avatar.userName!.length > 7
                  ? avatar.userName!.substring(0, 7)
                  : avatar.userName!,
              style: TextStyle(color: themeProvider.secondaryHeaderColor),
            ),
    ],
  );
}
