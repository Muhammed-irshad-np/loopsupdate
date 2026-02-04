import 'package:f2cflutter/features/credit_note/credit_note.dart';
import 'package:f2cflutter/features/dashboard/dashboard.dart';
import 'package:f2cflutter/features/home/home.dart';
import 'package:f2cflutter/features/invoice/invoice.dart';
import 'package:f2cflutter/features/quote/quote.dart';
import 'package:f2cflutter/features/products/presentation/pages/products_scale_design.dart';
import 'package:f2cflutter/features/reports/reports.dart';
import 'package:f2cflutter/features/auth/auth.dart';
import 'package:flutter/material.dart';

import 'route_names.dart';

Route<dynamic> generateRoute(RouteSettings? settings) {
  switch (settings?.name) {
    case splashPage:
      return MaterialPageRoute(
        builder: (context) => const SplashPage(),
      );
    case loginPage:
      return MaterialPageRoute(
        builder: (context) => const LoginPage(),
      );
    case resetPage:
      return MaterialPageRoute(
        builder: (context) => const ResetPage(),
      );
    case retrivePage:
      return MaterialPageRoute(
        builder: (context) => const RetrivePage(),
      );
    case dashboardPage:
      return MaterialPageRoute(
        builder: (context) => const DashboardPage(),
      );
    case invoicePage:
      return MaterialPageRoute(
        builder: (context) => const InvoicePage(),
      );
    case invoiceCreatePage:
      return MaterialPageRoute(
        builder: (context) => const InvoiceCreate(),
      );
    case quotePage:
      return MaterialPageRoute(
        builder: (context) => const QuotePage(),
      );
    case quoteCreatePage:
      return MaterialPageRoute(
        builder: (context) => const QuoteCreate(),
      );
    case homeScreen:
      return MaterialPageRoute(builder: ((context) => const HomeScreen()));

    case productsScaleDesignPage:
      return MaterialPageRoute(
        builder: (context) => const ProductsScaleDesign(),
      );

    case avatarScreen:
      return MaterialPageRoute(builder: ((context) => const AvatarScreen()));
    case dailyReportScreen:
      return MaterialPageRoute(
        builder: ((context) => const DailyReportScreen()),
      );
    case creditNoteScreen:
      return MaterialPageRoute(
        builder: ((context) => const CreditNoteScreen()),
      );

    default:
      return MaterialPageRoute(
        builder: (context) => Scaffold(
          body: Center(
            child: Text('No path for ${settings?.name}'),
          ),
        ),
      );
  }
}
