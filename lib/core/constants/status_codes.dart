/// HTTP status codes
class StatusCodes {
  StatusCodes._(); // Private constructor to prevent instantiation

  static const int success = 200;
  static const int created = 201;
  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int conflict = 409;
  static const int requestTimeout = 408;
  static const int serverError = 500;
  static const int serviceUnavailable = 503;
}

/// Order status flags
class OrderStatus {
  OrderStatus._(); // Private constructor to prevent instantiation

  static const String pending = "0";
  static const String inProgress = "1";
  static const String completed = "3";
  static const String void_ = "5";
  static const String cancelled = "5";
}

/// Invoice types
class InvoiceTypes {
  InvoiceTypes._(); // Private constructor to prevent instantiation

  static const String dineIn = "10";
  static const String takeAway = "20";
  static const String delivery = "30";
}

/// Category IDs
class CategoryIds {
  CategoryIds._(); // Private constructor to prevent instantiation

  static const String category0 = "C0";
  static const String category1 = "C1";
}

/// Message IDs
class MessageIds {
  MessageIds._(); // Private constructor to prevent instantiation

  static const String message20 = "20";
}

/// Tax percentage
class TaxConstants {
  TaxConstants._(); // Private constructor to prevent instantiation

  static const String tax5Percent = 'Tax (5%)';
  static const double tax5PercentValue = 5.0;
}

/// Order type constants
class OrderTypeConstants {
  OrderTypeConstants._(); // Private constructor to prevent instantiation

  static const String dineIn = 'Dine-in';
  static const String takeAway = 'Take Away';
  static const String delivery = 'Delivery';
}

/// Invoice status constants
class InvoiceStatus {
  InvoiceStatus._(); // Private constructor to prevent instantiation

  static const String cancelled = "Cancelled Invoice";
  static const String taxInvoice = 'Tax Invoice';
}

/// KOT constants
class KotConstants {
  KotConstants._(); // Private constructor to prevent instantiation

  static const String kot = 'KOT';
  static const String reprint = 'Reprint';
}
