import 'dart:convert';

import 'package:f2cflutter/features/tables/data/models/tables_model.dart' show TableModel, tableModelFromJson;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/features/auth/auth.dart' show UserProvider;
import 'package:f2cflutter/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:f2cflutter/shared/services/snackbar_service.dart';

class TableProvider extends DisposableProvider {
  final ApiService _provider = ApiService();
  List<TableModel> tablesFromServer = [];
  List<TableModel> floorsFromServer = [];
  List<TableModel> seatedListFromServer = [];
  bool isOrderButtonActive = false;
  bool isSeatedButtonActive = false;
  List<dynamic> seatIds = [];

  Future<void> fetchTablesFromServer(BuildContext context) async {
    final String companyId = Provider.of<UserProvider>(context, listen: false)
        .userData
        .companyid
        .toString();

    final String token = Provider.of<UserProvider>(context, listen: false)
        .userData
        .token
        .toString();
    final String userId = Provider.of<UserProvider>(context, listen: false)
        .userData
        .userId
        .toString();
    final Response response = await _provider.post(
        '/TableMasterAPI/GetTableMasterList',
        jsonEncode({
          "compid": companyId,
          "pageNumber": 1,
          "rowsPerPage": 80000,
          "startDate": null,
          "endDate": null,
          "filterValue": "",
          "flag": 0,
        }),
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer ${token.toString()}',
          'userid': userId.toString(),
          'Content-Type': 'application/json',
        },) as Response;

    if (response.statusCode == 200) {
      tablesFromServer = tableModelFromJson(response.body);
      floorsFromServer = [];
      if (tablesFromServer.isNotEmpty) {
        for (var item in tablesFromServer) {
          if (floorsFromServer.any((e) => e.area == item.area)) {
            continue;
          } else {
            item.count = 0;
            item.uniqueTablesFromServer = [];
            floorsFromServer.add(item);
          }
        }
      }
      for (var j = 0; j < tablesFromServer.length; j++) {
        for (var k = 0; k < floorsFromServer.length; k++) {
          if (tablesFromServer[j].area == floorsFromServer[k].area) {
            floorsFromServer[k]
                .uniqueTablesFromServer!
                .add(tablesFromServer[j]);
            floorsFromServer[k].count = floorsFromServer[k].count + 1;
            break;
          }
        }
      }
    }
    notifyListeners();
  }

  Future<Response> savePOSTables(
      Map<String, dynamic> body, BuildContext context,) async {
    final Response res = await _provider.post('/POSOrder/saveSeatMaster', body) as Response;
    if (res.statusCode == 200) {
      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Try Again',
      duration: const Duration(seconds: 2),);
    return Response('', 400);
  }

  Future<Response> fetchSeatMaster(BuildContext context) async {
    final currentContext = context;
    final String companyId = Provider.of<UserProvider>(currentContext, listen: false)
        .userData
        .companyid
        .toString();
    final Response res =
        await _provider.get('/POSOrder/GetSeatMaster?CompanyID=$companyId') as Response;
    if (res.statusCode == 200) {
      seatedListFromServer = tableModelFromJson(res.body);
      return res;
    }
    SnackbarService.rawSnackbar(
      backgroundColor: Colors.red,
      message: 'Something Went Wrong, Try Again',
      duration: const Duration(seconds: 2),);
    notifyListeners();
    return Response('', 400);
  }

  bool setTableSelected(TableModel item) {
    var k = false;
    item.isSelectedTable = !item.isSelectedTable;
    for (var j = 0; j < floorsFromServer.length; j++) {
      for (var i = 0;
          i < floorsFromServer[j].uniqueTablesFromServer!.length;
          i++) {
        if (floorsFromServer[j].uniqueTablesFromServer![i].isSelectedTable ==
            true) {
          k = true;
          break;
        }
      }
    }
    notifyListeners();
    return k;
  }

  void enableOrDisableOrderButton() {
    isOrderButtonActive = false;
    for (final floorNo in floorsFromServer) {
      for (final table in floorNo.uniqueTablesFromServer!) {
        if (table.isSelectedTable == true) {
          isOrderButtonActive = true;
        }
      }
    }
    notifyListeners();
  }

  void notifyListener() {
    notifyListeners();
  }

  @override
  void disposeValues() {}
}
