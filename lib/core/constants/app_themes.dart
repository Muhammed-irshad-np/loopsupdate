import 'package:flutter/material.dart';

ThemeData darkTheme = ThemeData.dark().copyWith(
  primaryColorDark: const Color(0xff161614),
  primaryColor: const Color(0xFF474137),
  primaryColorLight: const Color(0xFF2D2A26),
  scaffoldBackgroundColor: const Color(0xFF999790),
  secondaryHeaderColor: const Color(0xFFA79F88),
  hintColor: const Color(0xFFA0A0A0),
  focusColor: const Color(0xFFA0A0A0),
  cardColor: const Color(0xffABACAC),
  shadowColor: const Color(0xFF1E1E1E),
  highlightColor: const Color(0xFF1B1917),
  textTheme: ThemeData.dark().textTheme.apply(
        fontFamily: 'Outfit',
      ),
  bottomNavigationBarTheme:
      const BottomNavigationBarThemeData(backgroundColor: Colors.transparent),
  colorScheme: ThemeData.dark().colorScheme.copyWith(
        surface: const Color(0xff2D2826),
        secondary: const Color(0xFFFFFFFF),
      ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xffeeeeee),
  ),
);

ThemeData lightTheme = ThemeData.light().copyWith(
  primaryColorDark: const Color(0xffFFFFFF),
  primaryColor: const Color(0xffD9D9D9),
  primaryColorLight: const Color(0xffD9D9D9),
  scaffoldBackgroundColor: const Color(0xff2c3e50),
  secondaryHeaderColor: const Color(0xff667C7F),
  hintColor: const Color(0xff304858),
  cardColor: const Color(0xFF304858),
  shadowColor: const Color(0xFFEFEEEC),
  highlightColor: const Color(0xFFD4D4D4),
  textTheme: ThemeData.light().textTheme.apply(
        fontFamily: 'Outfit',
      ),
  bottomNavigationBarTheme:
      const BottomNavigationBarThemeData(backgroundColor: Colors.transparent),
  colorScheme: ThemeData.light().colorScheme.copyWith(
        surface: const Color(0xffC9C9C9),
        secondary: const Color(0xFFD9D9D9),
      ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xffeeeeee),
  ),
);
