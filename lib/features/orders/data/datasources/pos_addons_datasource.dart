import 'dart:developer';

import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:f2cflutter/features/orders/data/models/pos_addons_model.dart';

import 'package:sqflite/sqflite.dart';

class PosAddOnsDao {
  static const table = 'posAddOns';
  static const id = 'id';
  static const ids = 'ids';
  static const companyId = 'companyId';
  static const orderLinesID = 'orderLinesID';
  static const localOrderLinesID = 'localOrderLinesID';
  static const masterProductID = "masterProductID";
  static const productCode = 'productCode';
  static const productName = 'productName';
  static const qty = 'qty';
  static const amount = 'amount';
  static const type = 'type';
  static const orderId = 'orderId';
  static const orderNo = 'orderNo';
  static const postedDate = "postedDate";
  static const postedUserId = "postedUserId";
  static const postedUserName = "postedUserName";
  static const deleted = "deleted";

  static const createTable = '''
          CREATE TABLE IF NOT EXISTS $table (
            $id INTEGER PRIMARY KEY AUTOINCREMENT,
            $ids TEXT,
            $orderLinesID TEXT,
            $localOrderLinesID TEXT,
            $masterProductID TEXT,
            $companyId TEXT,
            $orderId TEXT,
            $orderNo TEXT,
            $productCode TEXT,
            $productName TEXT,
            $qty TEXT,
            $amount TEXT,
            $type TEXT,
            $postedDate TEXT,
            $postedUserId TEXT,
            $postedUserName TEXT,
            $deleted INTEGER

          )
          ''';
  static const dropTable = 'DROP TABLE IF EXISTS $table';
  Future<Database?> get _db async => DatabaseHelper.instance.database;

  Future<int> insert(Map<String, dynamic> row) async {
    final Database? db = await _db;
    return db!.insert(table, row);
  }

  Future<List<Map<String, dynamic>>> updateLocalIds() async {
    final Database? db = await _db;

    return db!.rawQuery(
        'update posAddOns set localOrderLinesID=(select id from orderline where orderLineId=orderLinesID)',);
  }

  Future<int> update(Map<String, dynamic> row) async {
    final Database? db = await _db;
    final String orderNumber = row[orderNo] as String;
    final String localOrderId = row[localOrderLinesID] as String;
    final String code = row[productCode] as String;
    return db!.update(table, row,
        where: '$orderNo = ? and $localOrderLinesID=? and $productCode=?',
        whereArgs: [orderNumber, localOrderId, code],);
  }

  Future<void> insertOrUpdateForFetching(PosAddOns posAddOn,
      {bool isEdit = false, dynamic context, List<PosAddOns>? deleteOrderList,}) async {
    final Database? db = await _db;
    final List<PosAddOns> posAddOnsList = await queryAllRowsById(
        posAddOn.salesInvoiceId.toString(),
        posAddOn.localOrderLinesID,
        posAddOn.productCode,);
    if (posAddOnsList.isEmpty) {
      await db!.insert(table, posAddOn.toMapToDb());
      final totalPosAddOns =
          await db.rawQuery('SELECT COUNT(*) as count FROM $table');
      log("Total PosAddOns from DB: $totalPosAddOns");
      final allPosAddOns = await db.rawQuery('SELECT * FROM $table');
      log("All PosAddOns from DB: $allPosAddOns");
      return;
    } else if (posAddOn.toDeleteFromDb == true) {

      await deleteRow(posAddOn.toMapToDb());
    } else {
      await update(posAddOn.toMapToDb());
    }
  }

  Future<List<Map<String, dynamic>>> deleteRow(Map<String, dynamic> row) async {
    final Database? db = await _db;
    final String oNumber = row[orderNo] as String;
    final String localOrderId = row[localOrderLinesID] as String;
    final String code = row[productCode] as String;

    return db!.rawQuery(
        'DELETE FROM $table WHERE orderNo=? and localOrderLinesID=? and productCode=?',
        [oNumber, localOrderId, code],);

  }

  Future<List<PosAddOns>> queryAllRowsById(
      String? orderId, String? localId, String? productCode,) async {
    final Database? db = await _db;

    final recordSnapshots = await db?.rawQuery(
        'SELECT * FROM posAddOns where orderId=? and localOrderLinesID=? and productCode=?',
        [orderId, localId, productCode],);
    return recordSnapshots!.map((snapshot) {
      final result = PosAddOns.fromMapFromDB(snapshot);
      return result;
    }).toList();
  }

  Future<List<PosAddOns>> queryAllRowsByOrderLine(
      String? orderId, String? localId,) async {
    final Database? db = await _db;

    final recordSnapshots = await db?.rawQuery(
        'SELECT * FROM posAddOns where orderId=? and localOrderLinesID=?',
        [orderId, localId],);
    return recordSnapshots!.map((snapshot) {
      final result = PosAddOns.fromMapFromDB(snapshot);
      return result;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> deleteCompleteRows() async {
    final Database? db = await _db;

    return db!.rawQuery('DELETE FROM $table');
  }

  Future<List<Map<String, dynamic>>> deleteCompletePosRowsbyOrderId(String? orderId) async {
    final Database? db = await _db;

    return db!.rawQuery('DELETE FROM $table  WHERE orderNo=?', [orderId]);
  }

  Future<int> delete() async {
    final Database? db = await _db;
    return db!.delete(table);
  }
}
