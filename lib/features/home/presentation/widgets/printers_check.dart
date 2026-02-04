
import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/auth/data/models/devices_model.dart';
import 'package:f2cflutter/features/orders/orders.dart' show OrderLine;
import 'package:f2cflutter/features/orders/orders.dart' show Orders;
import 'package:f2cflutter/features/orders/orders.dart' show OrdersProvider;
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;

class DeviceTable extends StatefulWidget {

  const DeviceTable(
      {super.key,
      required this.devices,
      this.lorder,
      this.finalord,
      this.checkSameLorder,
      this.onPressed,});
  final List<DeviceStatus> devices;
  final Orders? lorder;
  final Orders? finalord;
  final Future<bool>? checkSameLorder;
  final VoidCallback? onPressed;

  @override
  State<DeviceTable> createState() => _DeviceTableState();
}

class _DeviceTableState extends State<DeviceTable> {
  bool isConnecting = false;
  int initialClick = 0;
  @override
  Widget build(BuildContext context) {
    return DataTable(
      columns: _createColumns(context),
      rows: _createRows(context),
    );
  }

  List<DataColumn> _createColumns(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    return [
      DataColumn(
        label: Text(
          'Device Name',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'IP',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Port',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Status',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          '',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Action',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
      DataColumn(
        label: Text(
          'Print',
          style: kfDisplayTitleMedium.copyWith(
              color: themeProvider.secondaryHeaderColor,),
        ),
      ),
    ];
  }

  List<DataRow> _createRows(BuildContext context) {
    final themeProvider =
        Provider.of<ThemeProvider>(context, listen: false).currentTheme;
    final productsProvider = context.read<ProductsProvider>();

    return widget.devices.map((device) {
      return DataRow(
        cells: [
          DataCell(Text(
            device.deviceNameAndNumber ?? "",
            style:
                kfDisplayTitleSB.copyWith(color: themeProvider.scaffoldBackgroundColor),
          ),),
          DataCell(Text(
            device.ip ?? "",
            style: kfDisplayTitleSB.copyWith(
                color: themeProvider.secondaryHeaderColor,),
          ),),
          DataCell(Text(
            device.port ?? "",
            style: kfDisplayTitleSB.copyWith(
                color: themeProvider.secondaryHeaderColor,),
          ),),
          DataCell(
            device.status == false
                ? const Center(
                    child: Icon(
                      Icons.close,
                      color: Colors.red,
                    ),
                  )
                : const Center(child: Icon(Icons.check, color: Colors.green)),
          ),
          DataCell(
            Text(
              device.time ?? DateFormat.jm().format(DateTime.now()),
              style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,),
            ),
          ),
          DataCell(
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(
                    themeProvider.secondaryHeaderColor,),
              ),
              onPressed: () async {
                final currentContext = context;
                setState(
                  () {

                    isConnecting = true;
                    device.statusString = "Checking...";
                  },
                );
                const PaperSize paper = PaperSize.mm80;
                final profile = await CapabilityProfile.load();
                final printer = NetworkPrinter(paper, profile);
                try {
                  if (!context.mounted) return;
                  final userProvider = currentContext.read<UserProvider>();
                  final PosPrintResult res = await printer.connect(device.ip!,
                      port: int.parse(device.port!),);
                  if (!context.mounted) return;
                  if (res == PosPrintResult.success) {
                    device.status = true;
                    device.time = userProvider.timeString;
                    setState(() {
                      isConnecting = false;
                      device.statusString = "Check Status";
                    });
                    printer.disconnect();
                  } else {
                    device.time = userProvider.timeString;
                    setState(() {
                      device.status = false;
                    });
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  final userProvider = currentContext.read<UserProvider>();
                  device.status = false;
                  device.time = userProvider.timeString;
                  setState(
                    () {},
                  );
                }
                setState(
                  () {
                    isConnecting = false;
                    device.statusString = "Check Status";
                  },
                );
              },
              child: Text(
                device.statusString.isEmpty
                    ? "Check Status"
                    : device.statusString,
              ),
            ),
          ),
          device.status
              ? DataCell(
                  ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                          themeProvider.secondaryHeaderColor,),
                    ),
                    onPressed: () async {
                      final currentContext = context;
                      if (!context.mounted) return;
                      final ordersProvider = Provider.of<OrdersProvider>(
                              currentContext,
                              listen: false,);
                      final Orders finalOrder = await ordersProvider
                          .getFinalOrder(widget.lorder, currentContext);
                      if (!context.mounted) return;
                      final bool ifExists = (await widget.checkSameLorder) ?? false;
                      if (!context.mounted) return;
                      if (finalOrder.salesInvoiceLines != null) {
                        if (finalOrder.salesInvoiceLines!.isEmpty) {
                          return;
                        } else if (!ifExists) {
                          SnackbarService.rawSnackbar(
                              backgroundColor: Colors.red,
                              message: 'Try again,Order Updated',
                              duration: const Duration(seconds: 2),
                              );
                          return;
                        } else {
                          final bool res = finalOrder.salesInvoiceLines!.any(
                              (OrderLine element) =>
                                  element.salesInvoiceLineId == null,);
                          if (res == true) {
                            return;
                          }
                          if (!context.mounted) return;
                          await showCupertinoDialog<void>(
                            context: currentContext,
                            barrierDismissible: false,
                            builder: (BuildContext cxt) {
                              return CupertinoAlertDialog(
                                title: const Text("Note!"),
                                content: const Text("Do you want to continue?"),
                                actions: [
                                  CupertinoDialogAction(
                                    child: const Text("YES"),
                                    onPressed: () async {
                                      Navigator.of(cxt).pop();
                                      productsProvider
                                          .changeLoaderOnUpdateAndComplete(
                                              true,);
                                      productsProvider
                                          .changeLoaderMessageOnOrderScreen(
                                              "Completing Order",);
                                      Provider.of<OrdersProvider>(currentContext,
                                              listen: false,)
                                          .isOrderApiLoading = true;

                                      await Provider.of<ProductsProvider>(
                                              currentContext,
                                              listen: false,)
                                          .receiptPrint(currentContext, finalOrder,
                                              fromComplete: true,);
                                      initialClick = 1;
                                      productsProvider
                                          .changeLoaderMessageOnOrderScreen("");
                                      productsProvider
                                          .changeLoaderOnUpdateAndComplete(
                                              false,);
                                      if (context.mounted) {
                                        Provider.of<OrdersProvider>(currentContext,
                                                listen: false,)
                                            .isOrderApiLoading = false;
                                      }
                                    },
                                  ),
                                  CupertinoDialogAction(
                                    child: const Text("NO"),
                                    onPressed: () {
                                      Navigator.of(cxt).pop();
                                    },
                                  ),
                                ],
                              );
                            },
                          );
                        }
                      }
                      if (!currentContext.mounted) return;
                      Navigator.of(currentContext).pop();
                    },
                    child: const Text(
                      "Proceed to Print",
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                )
              : DataCell(
                  ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                          themeProvider.secondaryHeaderColor,),
                    ),
                    onPressed: () {
                      SnackbarService.rawSnackbar(
                          backgroundColor: Colors.red,
                          message: 'Try Check Status For update',
                          duration: const Duration(seconds: 2),
                          );
                    },
                    child: const Text(
                      "Not Connected",
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
        ],
      );
    }).toList();
  }
}
