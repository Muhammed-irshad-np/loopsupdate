import 'package:flutter/material.dart';

class Settings {
  Settings._();
  static bool isTabletMode = false;

  static bool Function(BuildContext context) get isTablet =>
      (BuildContext context) {
        isTabletMode = MediaQuery.of(context).size.width >= 700;
        return isTabletMode;
      };

  static bool Function(BuildContext context) get isSmallMobile =>
      (BuildContext context) {
        isTabletMode = MediaQuery.of(context).size.width <= 319;
        return isTabletMode;
      };

  static double Function(BuildContext context) get screenHorizontalPadding =>
      (BuildContext context) {
        isTabletMode = MediaQuery.of(context).size.width >= 700;
        return isTabletMode ? 16.0 : 3.0;
      };
}
