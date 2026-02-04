import 'package:f2cflutter/shared/widgets/misc/scale.dart';
import 'package:flutter/material.dart';

// FONT FAMILY
const kFamilyName = 'Outfit';

//FONT WEIGHT
const k200 = FontWeight.w200;
const k300 = FontWeight.w300;
const k400 = FontWeight.w400;
const k500 = FontWeight.w500;
const k600 = FontWeight.w600;
const k700 = FontWeight.w700;
const k800 = FontWeight.w800;
const k900 = FontWeight.w900;

//FONT SIZE COMMON
const double kSize12 = 12;
const double kSize14 = 14;
const double kBody = 16;
const double kSubHeading = 18;
const double kHeading = 20;
const double kLarge = 24;
const double kDisplay = 28;

//figma based sizes
double fsize12 = 12.sf;
double fsize14 = 14.sf;
double fsize16 = 16.sf;
double fsize18 = 18.sf;
double fsize22 = 22.sf;
double fsize24 = 24.sf;
double fsize30 = 30.sf;

//Figma based
TextStyle kfSmallTitleSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: fsize12,
);
TextStyle kfSmallerTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: fsize12,
);
TextStyle kfSmallerTitleL = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k300,
  color: Colors.black,
  fontSize: fsize12,
);
TextStyle kfSmallerTitleLight = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: fsize12,
);
TextStyle kfSmallerTitle = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: fsize12,
);
TextStyle kfSmallTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: fsize14,
);
TextStyle kfDisplayTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: fsize14,
);
TextStyle kfDisplayTitleEM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: fsize16,
);
TextStyle kfDisplayTitleSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: fsize14,
);
TextStyle kfMediumTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: fsize14,
);
TextStyle kfBodyTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: fsize16,
);
TextStyle kfBodyTitleSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: fsize16,
);
TextStyle kfBodyTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: fsize16,
);
TextStyle kfDisplayTitleMedium = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: fsize18,
);

TextStyle kfLargeTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: fsize22,
);

TextStyle kfExtraLargeTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: fsize24,
);
TextStyle kfExtraLargeTitlem = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: fsize16,
);

TextStyle kfDisplayTitleExtraLargeSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: fsize30,
);

//* DISPLAY TITLES

const kDisplayTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: kDisplay,
);

const kDisplayTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: kDisplay,
);

const kDisplayTitleSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: kDisplay,
);

const kDisplayTitleB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k700,
  color: Colors.black,
  fontSize: kDisplay,
);

const kDisplayTitleEB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k800,
  color: Colors.black,
  fontSize: kDisplay,
);

//* LARGE TITLES

const kLargeTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: kLarge,
);

const kLargeTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: kLarge,
);

const kLargeTitleSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: kLarge,
);

//* HEADING TITLES

const kHeadTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: kHeading,
);

const kHeadTitleB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k700,
  color: Colors.black,
  fontSize: kHeading,
);

//* SUBHEADING TITLES

const kSubHeadingR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: kSubHeading,
);

const kSubHeadingM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: kSubHeading,
);

const kSubHeadingSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: kSubHeading,
);

const kSubHeadingB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k700,
  color: Colors.black,
  fontSize: kSubHeading,
);

//* BODY TITLES

const kBodyTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: kBody,
);
const kBodyTitleRS = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: 14,
);
const kBodyTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: kBody,
);

const kBodyTitleSB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k600,
  color: Colors.black,
  fontSize: kBody,
);

//* SMALL TITLES

const kSmallTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: kSize14,
);

const kSmallTitleM = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k500,
  color: Colors.black,
  fontSize: kSize14,
);

const kSmallTitleB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k700,
  color: Colors.black,
  fontSize: kSize14,
);

//* SMALLER TITLES

const kSmallerTitleR = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k400,
  color: Colors.black,
  fontSize: kSize12,
);

const kSmallerTitleB = TextStyle(
  fontFamily: kFamilyName,
  fontWeight: k700,
  color: Colors.black,
  fontSize: kSize12,
);
