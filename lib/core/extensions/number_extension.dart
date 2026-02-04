import 'package:f2cflutter/core/constants/app_constants.dart';
import 'package:f2cflutter/core/utils/random_number.dart';
import 'package:intl/intl.dart';
import 'package:number_to_words_english/number_to_words_english.dart';

String formatMoney(String val) {
  final ss = double.tryParse(val) ?? 0.0;
  final result = NumberFormat.currency(
    locale: "en_US",
    symbol: "AED ",
    decimalDigits: decimalPoints,
  ).format(ss);
  return result.toString();
}

String formatNum(String val) {
  final ss = double.parse(val);
  final result = NumberFormat.currency(
    locale: "en_US",
    symbol: "",
    decimalDigits: decimalPoints,
  ).format(ss);
  return result.toString();
}

String numInWords(String val) {
  final String money =
      generateDoublePrecised(double.parse(val.toString()), decimalPoints)
          .toString();
  final splitted = money.split('.');
  final resultMain = NumberToWordsEnglish.convert(int.parse(splitted[0]));
  final resultSub = NumberToWordsEnglish.convert(int.parse(splitted[1]));
  if (splitted[1] == "0" || splitted[1] == "00") {
    return '$resultMain Dirhams only';
  }
  return '$resultMain Dirhams and $resultSub Fils';
}

List<String> splitStringByLength(String str, int length) {
  return [str.substring(0, length), str.substring(length)];
}
