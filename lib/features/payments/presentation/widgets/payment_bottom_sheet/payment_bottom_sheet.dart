
// ignore_for_file: unnecessary_cast

import 'dart:convert';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/orders/orders.dart' show PosAddOns;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/features/payments/payments.dart' show OrderDetails;
import 'package:f2cflutter/features/payments/payments.dart' show PaymentSection;

class PaymentBottomSheet extends StatefulWidget {
  const PaymentBottomSheet(
      {super.key,
      required this.index,
      required this.i,
      required this.order,
      required this.viewMode,
      this.fromOngoing = false,
      this.isCreditNote = false,});
  final int index;
  final int i;
  final Orders order;
  final bool viewMode;
  final bool isCreditNote;
  final bool fromOngoing;
  @override
  State<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends State<PaymentBottomSheet> {

  int? index;
  int? i;
  Orders? order1;
  bool viewMode = false;
  bool isCreditNote = false;
  late final Future<void> paymentFuture;
  bool fromOngoing = false;
  @override
  void initState() {
    super.initState();
    index = widget.index;
    i = widget.i;
    order1 = widget.order;
    viewMode = widget.viewMode;
    fromOngoing = widget.fromOngoing;
    isCreditNote = widget.isCreditNote;

    paymentFuture = fetchOrderLinesAndAddOns(order1!);
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      context.read<PaymentProvider>().fetchBankList(context);

      changeCheckValueStatus();
    });

    Provider.of<PaymentProvider>(context, listen: false)
        .reinitializeControllers();
  }

  void changeCheckValueStatus() {
    final paymentProvider = context.read<PaymentProvider>();
    paymentProvider.changeCheckValue(false); //uncheck creditNote
    paymentProvider.changeLoaderOnPaymentScreen(status: false);
  }

  Future<void> fetchOrderLinesAndAddOns(Orders order) async {
    List<OrderLine> lines = [];
    final List<OrderLine> temp = [];
    if (order.vflag == "5" || order.vflag == "4") {

      final ApiService provider = ApiService();
      final Response response = (await provider.get(
          '/SalesInvoiceAPI/GetSalesInvoice?SalesInvoiceId=${(order.salesInvoiceId as String?) ?? ""}&CompanyId=${Provider.of<UserProvider>(context, listen: false).userData.companyid.toString()}',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization':
                'Bearer ${Provider.of<UserProvider>(context, listen: false).userData.token}',
            'userid':
                '${Provider.of<UserProvider>(context, listen: false).userData.userId}',
          },)) as Response;
      if (response.statusCode == 200) {
        final orders = Orders.fromMapFromServer(jsonDecode(response.body as String) as Map<String, dynamic>);
        lines = orders.salesInvoiceLines ?? [];

        order.salesInvoiceLines = lines;
      }
    } else {
      lines = await OrderLineDao().queryOrderRows(
          (order.salesInvoiceId as String?) ?? "",); //--> fetch lines for onGoing orders
      order.salesInvoiceLines = lines;
      order.salesInvoiceLines!
          .removeWhere((element) => double.parse(element.qty!) == 0.0);
      for (OrderLine line in order.salesInvoiceLines!) {
        if (temp.isEmpty) {
          temp.add(line);
        } else if (line.salesInvoiceLineId == null) {
          temp.add(line);
        } else {
          if (line.salesInvoiceLineId != null) {
            final bool res = temp.any((element) =>
                element.salesInvoiceLineId.toString() ==
                line.salesInvoiceLineId.toString(),);
            if (res == true) {
              await OrderLineDao().deleteRow(
                  line.salesInvoiceId.toString(), line.id.toString(),);
            } else {
              temp.add(line);
            }
          }
        }
      }
      order.salesInvoiceLines = temp;
      if (order.salesInvoiceLines!.isNotEmpty) {
        for (var j = 0; j < order.salesInvoiceLines!.length; j++) {
          order.salesInvoiceLines![j].addOn = await PosAddOnsDao()
              .queryAllRowsByOrderLine(
                  (order.invoiceNo as String?) ?? "", (order.salesInvoiceLines![j].id.toString() as String?),);
        }
        for (OrderLine lines in order.salesInvoiceLines!) {
          final List<PosAddOns> adds = [];
          for (PosAddOns addOns in lines.addOn!) {
            final bool exists = adds.any((element) => element.ids != null && element.ids == addOns.ids);
            if (!exists) {
              adds.add(addOns);
            }
          }
          lines.addOn = adds;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: true);
    return FutureBuilder(
        future: paymentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return paymentProvider.isPaymentScreenLoading == true
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SpinKitDualRing(
                        color: themeProvider.secondaryHeaderColor,
                        size: 50.0,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Text(
                        context.watch<PaymentProvider>().paymentMessage,
                        style: kfDisplayTitleSB.copyWith(
                            color: themeProvider.secondaryHeaderColor,),
                      ),
                    ],
                  )
                : Container(
                    height: MediaQuery.of(context).size.height * .9,
                    width: MediaQuery.of(context).size.width * 0.8,
                    color: themeProvider.scaffoldBackgroundColor,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OrderDetails(
                            index: index!,
                            i: i!,
                            order: order1!,
                            viewMode: viewMode,
                            fromOngoing: fromOngoing,
                            isCreditNote: isCreditNote,),
                        PaymentSection(
                            index: index!,
                            i: i!,
                            order: order1!,
                            viewMode: viewMode,
                            isCreditNote: isCreditNote,),
                      ],
                    ),
                  );
          } else {
            return SpinKitDualRing(
              color: themeProvider.secondaryHeaderColor,
              size: 50.0,
            );
          }
        },);
  }
}
