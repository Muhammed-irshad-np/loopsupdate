import 'package:flutter/material.dart';

void showAlertSnackBar(
    {required String? message,
    required BuildContext? context,
    Color? color,
    Duration? duration = const Duration(milliseconds: 1300),}) {
  ScaffoldMessenger.of(context!).showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.all(20),
    duration: duration!,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    content: Text(
      message!,
      textScaler: const TextScaler.linear(1.0),
      style: const TextStyle(color: Colors.white),
    ),
    backgroundColor: color ?? Colors.black.withAlpha(200),
  ),);
}
