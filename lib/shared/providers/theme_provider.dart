import 'package:f2cflutter/core/constants/app_themes.dart';
import 'package:flutter/material.dart';

enum ThemeType { light, dark }

class ThemeProvider extends ChangeNotifier {
  //**STATES
  ThemeData currentTheme = darkTheme;
  bool isSwitched = false;
  int isSwitchedtheme = 0;

  //**GETTERS
  Color get backgroundColor => currentTheme.scaffoldBackgroundColor;
  Color get accentColor => currentTheme.colorScheme.secondary;

  //**SWITCH THEME
  void toggleTheme(dynamic isSwitch) {
    isSwitched = !isSwitched;

    if (isSwitchedtheme == 0) {
      isSwitchedtheme = 1;
      currentTheme = lightTheme;
      notifyListeners();
    } else {
      isSwitchedtheme = 0;
      currentTheme = darkTheme;
      notifyListeners();
    }
  }

//** CHANGING THEME TO DEFAULT THEME(DARK THEME)
//** ON LOGOUT, AFTER LOGIN
  void changeStatus() {
    currentTheme = darkTheme;
    isSwitched = false;
    isSwitchedtheme = 0;
    notifyListeners();
  }
}
