import 'dart:ui';

import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class DropDownMenu extends StatelessWidget {

  const DropDownMenu({
    super.key,
    this.children,
    this.isLogout = true,
    this.isVoid = false,
    this.isPrintKOT = false,
    this.isNotification = false,
  });
  final Widget? children;
  final bool isLogout;
  final bool isVoid;
  final bool isPrintKOT;
  final bool isNotification;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context).currentTheme;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Align(
        alignment: Alignment.topRight,
        child: Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              Container(
                padding: EdgeInsets.only(top: 25.sf, right: 15.sf),
                color: Colors.transparent,
                child: isNotification
                    ? Container(
                        width: 300.sw,
                        color: themeProvider.colorScheme.surface,
                        child: children,
                      )
                    : Container(
                        height: isVoid
                            ? 306.sw
                            : isPrintKOT
                                ? 210.sw
                                : 110.sw,
                        width: 155.sw,
                        color: themeProvider.colorScheme.surface,
                        child: children,
                      ),
              ),
              Positioned(
                top: 5,
                right: 5,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 5.0),
                    child: SvgPicture.asset(
                      'assets/svg/close-square.svg',
                      colorFilter: ColorFilter.mode(themeProvider.secondaryHeaderColor, BlendMode.srcIn),
                      height: 25.sf,
                      width: 25.sf,
                      allowDrawingOutsideViewBox: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
