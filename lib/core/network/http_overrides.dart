import 'dart:io';
import 'package:flutter/foundation.dart';

/// Custom HTTP overrides for SSL certificate handling.
///
/// SECURITY NOTE: This class allows bypassing SSL certificate validation
/// ONLY in debug mode and for specific development hosts.
/// In production builds, all certificates are validated normally.
class AppHttpOverrides extends HttpOverrides {
  // List of allowed development hosts for SSL bypass
  static const List<String> _allowedDevHosts = [
    'localhost',
    '127.0.0.1',
    '192.168.1.43',
    'www.expenseye.com',
  ];

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) {
        // Only allow certificate bypass in debug mode
        if (kDebugMode) {
          return _allowedDevHosts.contains(host);
        }
        // In production, enforce proper SSL certificate validation
        return false;
      };
  }
}
