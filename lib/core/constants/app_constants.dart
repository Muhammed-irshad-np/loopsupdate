//* LIVE KEYS
// const String baseUrl = "f2c.ae";
// const String apiUrl = "/newapi/api";
// const String emailUrl = "f2csoft-001-site14.itempurl.com";

//* DEV KEYS
const bool isProduction = false;
const bool isLive = false;
const bool isTest = true;
const String baseUrl = "www.expenseye.com";
const String apiUrl = "/api";
const String emailUrl = "f2csoft-001-site14.itempurl.com";
const String testUrl = "www.expenseye.com";

String baseFullUrl = "https://www.expenseye.com";

const String emailFullUrl = "http://$emailUrl";
const String f2ckey = "F2C086043\$%23";
const int dbVersion = 1;

//*PRODUCTION KEYS
const String productionBaseUrl = "loops.ae/api";
const String liveBaseUrl = "loops.ae/api";

int decimalPoints = 2;

//enum
enum Rights {
  homescreen,
  delivery,
  dinein,
  takeaway,
  orderview,
  order,
  voidorder,
  table,
  tableseat,
  tablereserve,
  kot,
  runner,
  payment,
  report,
  discount,
  chef,
  returns,
  mergebill,
  splitbill,
  voidfrompayment,
  editorder,
  ordersubmit,
  menucard
}

const int normalLineLength = 19;
const int kotLineLength = 42;
const int posLineLength = 36;
const String iosAppId = "6444018457";

// Delivery modes for orders
const List<String> kDeliveryModes = [
  "Self",
  "Noon",
  "Deliveroo",
  "Zomato",
  "Drive-U",
  "Talabat",
  "Careem",
  "EatEasy",
];

// Order status flags
class OrderStatus {
  static const String pending = "0";
  static const String inProgress = "1";
  static const String ready = "2";
  static const String completed = "3";
  static const String paid = "4";
  static const String cancelled = "5";
}
