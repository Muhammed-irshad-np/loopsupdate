import 'package:flutter/material.dart';
import 'navigation_service.dart';

/// Snackbar service to replace GetX snackbar functionality.
/// Uses ScaffoldMessenger for showing snackbars.
class SnackbarService {
  static void showSnackbar({
    required String message,
    String? title,
    Color? backgroundColor,
    Color? textColor,
    Duration duration = const Duration(seconds: 3),
    SnackBarBehavior behavior = SnackBarBehavior.floating,
    EdgeInsets? margin,
    EdgeInsets? padding,
    double? width,
    ShapeBorder? shape,
    SnackBarAction? action,
  }) {
    final context = NavigationService.navigatorKey.currentContext;
    if (context == null) return;

    final snackBar = SnackBar(
      content: title != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textColor ?? Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(color: textColor ?? Colors.white),
                ),
              ],
            )
          : Text(
              message,
              style: TextStyle(color: textColor ?? Colors.white),
            ),
      backgroundColor: backgroundColor ?? Colors.black87,
      duration: duration,
      behavior: behavior,
      margin: margin,
      padding: padding,
      width: width,
      shape: shape,
      action: action,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  /// Show a raw snackbar similar to Get.rawSnackbar
  static void rawSnackbar({
    String? message,
    String? title,
    Color? backgroundColor,
    Color? messageColor,
    Duration duration = const Duration(seconds: 3),
    EdgeInsets? margin,
    EdgeInsets? padding,
    double? borderRadius,
    Widget? icon,
    Widget? mainButton,
  }) {
    showSnackbar(
      message: message ?? '',
      title: title,
      backgroundColor: backgroundColor,
      textColor: messageColor,
      duration: duration,
      margin: margin ?? const EdgeInsets.all(16),
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: borderRadius != null
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            )
          : null,
    );
  }

  /// Hide the current snackbar
  static void hideSnackbar() {
    final context = NavigationService.navigatorKey.currentContext;
    if (context == null) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }
}
