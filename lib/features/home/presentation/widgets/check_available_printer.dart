import 'dart:developer';

import 'package:esc_pos_printer/esc_pos_printer.dart';
import 'package:f2cflutter/features/products/products.dart' show ProductsProvider;
import 'package:flutter/material.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';

import 'package:f2cflutter/core/constants/app_fonts.dart';
import 'package:f2cflutter/features/auth/data/models/devices_model.dart';
import 'package:f2cflutter/shared/providers/providers.dart' show ThemeProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;

class DeviceTableTest extends StatefulWidget {

  const DeviceTableTest({
    super.key,
    required this.devices,
    this.onPressed,
  });
  final List<DeviceStatus> devices;
  final VoidCallback? onPressed;

  @override
  State<DeviceTableTest> createState() => _DeviceTableTestState();
}

class _DeviceTableTestState extends State<DeviceTableTest> {
  bool isConnecting = false;
  int initialClick = 0;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: _createColumns(context),
        rows: _createRows(context),
      ),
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
    return widget.devices.map((device) {
      return DataRow(
        cells: [
          DataCell(
            Text(
              device.deviceNameAndNumber ?? "",
              style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,),
            ),
          ),
          DataCell(
            Text(
              device.ip ?? "",
              style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,),
            ),
          ),
          DataCell(
            Text(
              device.port ?? "",
              style: kfDisplayTitleSB.copyWith(
                  color: themeProvider.secondaryHeaderColor,),
            ),
          ),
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
                final contextForProviders = context;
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
                  final userProvider = contextForProviders.read<UserProvider>();
                  final productsProvider = contextForProviders.read<ProductsProvider>();
                  final userTimeString = userProvider.timeString;
                  final PosPrintResult res = await printer.connect(device.ip!,
                      port: int.parse(device.port!),);
                  if (!context.mounted) return;
                  if (res == PosPrintResult.success) {
                    device.status = true;
                    device.time = userTimeString;
                    setState(() {
                      isConnecting = false;
                      device.statusString = "Check Status";
                    });

                    printer.disconnect();
                  } else {
                    log("else part entered");
                    
                    List<DeviceStatus> deviceList =
                        productsProvider.deviceList;
                    deviceList = deviceList.map((device) {
                      setState(() {
                        DeviceStatus(
                          id: device.id,
                          time: userTimeString,
                          status: false,
                        );
                      });

                      return device;
                    }).toList();

                    device.time = userTimeString;

                    setState(() {
                      device.status = false;
                    });
                  }
                  setState(() {});
                } catch (e) {
                  if (!context.mounted) return;
                  final userProvider2 = contextForProviders.read<UserProvider>();
                  final userTimeString2 = userProvider2.timeString;
                  device.status = false;
                  device.time = userTimeString2;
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
                    onPressed: widget.onPressed,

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
