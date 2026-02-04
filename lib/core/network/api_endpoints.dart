/// Centralized API endpoint definitions
class ApiEndpoints {
  ApiEndpoints._();

  // Auth endpoints
  static const String login = '/Auth/login';
  static const String logout = '/Auth/logout';
  static const String refreshToken = '/Auth/refresh';

  // Products endpoints
  static const String products = '/Products';
  static const String categories = '/Categories';
  static const String addons = '/AddOns';

  // Orders endpoints
  static const String orders = '/Orders';
  static const String orderLines = '/OrderLines';
  static const String voidOrder = '/Orders/void';

  // Payments endpoints
  static const String payments = '/Payments';
  static const String splitBill = '/Payments/split';
  static const String mergeBill = '/Payments/merge';

  // Tables endpoints
  static const String tables = '/Tables';
  static const String floors = '/Floors';

  // Reports endpoints
  static const String dailyReport = '/Reports/daily';
  static const String salesReport = '/Reports/sales';

  // User/Avatar endpoints
  static const String avatars = '/Avatars';
  static const String users = '/Users';

  // Notifications endpoints
  static const String notifications = '/Notifications';

  // Version endpoints
  static const String version = '/Version';
}
