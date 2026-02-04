import 'package:f2cflutter/features/chef/chef.dart' show ChefProvider;
import 'package:f2cflutter/features/credit_note/credit_note.dart' show CreditNoteProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/kot/kot.dart' show KotProvider;
import 'package:f2cflutter/features/payments/payments.dart' show MergeBillProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show NetworkProvider;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:f2cflutter/features/payments/payments.dart' show SplitBillProvider;
import 'package:f2cflutter/features/tables/tables.dart' show TableProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/features/orders/orders.dart' show VoidOrderProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppProviders {
  static List<DisposableProvider> getDisposableProviders(BuildContext context) {
    return [
      Provider.of<ProductsProvider>(context, listen: false),
      Provider.of<OrdersProvider>(context, listen: false),
      Provider.of<UserProvider>(context, listen: false),
      Provider.of<KotProvider>(context, listen: false),
      Provider.of<TableProvider>(context, listen: false),
      Provider.of<PaymentProvider>(context, listen: false),
      Provider.of<NetworkProvider>(context, listen: false),
      Provider.of<CreditNoteProvider>(context, listen: false),
      Provider.of<ChefProvider>(context, listen: false),
      Provider.of<MergeBillProvider>(context, listen: false),
      Provider.of<SplitBillProvider>(context, listen: false),
      Provider.of<VoidOrderProvider>(context, listen: false),
      //...other disposable providers
    ];
  }

  static void disposeAllDisposableProviders(BuildContext context) {
    getDisposableProviders(context).forEach((disposableProvider) {
      disposableProvider.disposeValues();
    });
  }
}
