import 'dart:developer';

import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:f2cflutter/features/orders/data/models/order_line_model.dart';
import 'package:f2cflutter/features/orders/data/models/pos_addons_model.dart';

import 'package:sqflite/sqflite.dart';

import 'package:f2cflutter/features/version/data/datasources/version_datasource.dart' show VersionDao;

class OrderLineDao {
  static const table = 'orderline';
  static const tableName = 'tableName';
  static const id = 'id';
  static const ids = 'ids';
  static const companyId = 'companyId';
  static const orderNo = 'orderNo';
  static const orderLineId = 'orderLineId';
  static const orderId = 'orderId';
  static const productId = 'productId';
  static const code = 'code';
  static const productName = 'productName';
  static const quantity = 'quantity';
  static const amount = 'amount';
  static const taxamount = 'taxamount';
  static const tax = 'tax';
  static const totalAmount = "totalAmount";
  static const categoryId = "categoryId";
  static const subCategoryId = "subCategoryId";
  static const postedDate = "postedDate";
  static const postedUserId = "postedUserId";
  static const unPostedUserID = "unPostedUserID";
  static const postedUserName = "postedUserName";
  static const deleted = "deleted";
  static const addOn = 'addOn';
  static const conditions = 'conditions';
  static const remarks = 'remarks';
  static const customized = 'customized';
  static const vflag = 'vflag';
  static const individualRate = 'individualRate';
  static const deviceId = 'deviceId';
  static const taxperc = 'taxperc';
  static const note = 'note';
  static const kotNo = "kotNo";
  static const voidNo = "voidNo";
  static const cancelNo = "cancelNo";
  static const createTable = '''
          CREATE TABLE IF NOT EXISTS $table (
            $ids INTEGER PRIMARY KEY AUTOINCREMENT,
            $id TEXT,
            $orderLineId TEXT,
            $tableName TEXT,
            $companyId TEXT,
            $orderId TEXT,
            $orderNo TEXT,
            $code TEXT,
            $productId TEXT,
            $productName TEXT,
            $quantity TEXT,
            $amount TEXT,
            $tax TEXT,
            $taxamount TEXT,
            $totalAmount TEXT,
            $categoryId TEXT,
            $subCategoryId TEXT,
            $postedDate TEXT,
            $postedUserId TEXT,
            $postedUserName TEXT,
            $unPostedUserID TEXT,
            $deleted INTEGER,
            $addOn TEXT,
            $conditions TEXT,
            $remarks TEXT,
            $customized TEXT,
            $vflag TEXT,
            $individualRate TEXT,
            $deviceId TEXT,
            $taxperc TEXT,
            $note TEXT,
            $kotNo TEXT,
             $voidNo TEXT,
            $cancelNo TEXT
          )
          ''';
  static const dropTable = 'DROP TABLE IF EXISTS $table';
  Future<Database?> get _db async => DatabaseHelper.instance.database;

  Future<int> insert(Map<String, dynamic> row) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in insert');
        return 0;
      }
      return await db.insert(table, row);
    } catch (e) {
      log('Error inserting order line: $e');
      rethrow;
    }
  }

  Future<int> update(Map<String, dynamic> row) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in update');
        return 0;
      }
      final String orderLinesId = row[orderNo] as String;
      return await db.update(table, row, where: '$orderNo = ?', whereArgs: [orderLinesId]);
    } catch (e) {
      log('Error updating order line: $e');
      rethrow;
    }
  }

  Future<String> duplicateOrderLineWithDifferentAddOns(OrderLine orderline) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in duplicateOrderLineWithDifferentAddOns');
        return '0';
      }
      if (orderline.vflag == "20") {
        orderline.qty = orderline.qty ?? orderline.qty;
        orderline.amount = orderline.remainingAmount ?? orderline.amount;
        orderline.taxAmount = orderline.remainingTaxAmount ?? orderline.taxAmount;
        orderline.netAmount =
            double.tryParse(orderline.remainingNetAmount?.toString() ?? "0.0") ??
                orderline.netAmount;
      }
      await db.insert(table, orderline.toMapToDb());
      await updateidandids();
      return '1';
    } catch (e) {
      log('Error duplicating order line: $e');
      return '0';
    }
  }

  Future<String> insertOrUpdateForFetching(
    OrderLine orderline, {
    bool isEdit = false,
  }) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in insertOrUpdateForFetching');
        return '0';
      }

      final List<OrderLine> orderLineList = isEdit
          ? await queryAllRowsByParentId(orderline.invoiceNo.toString(),
              orderline.code.toString(), int.tryParse(orderline.id.toString()),)
          : await queryAllRowsByIdVflag(
              orderline.salesInvoiceId.toString(), orderline.code.toString(),);

      if (orderLineList.isEmpty) {
        await db.insert(table, orderline.toMapToDb());
        await updateidandids();
        return '1';
      } else {
        await queryUpdateRowsById(
          int.tryParse(orderLineList[0].id.toString()),
          orderline.salesInvoiceId.toString(),
          orderline.code,
          orderline.taxAmount,
          orderline.netAmount,
          double.tryParse(orderline.qty?.toString() ?? "0.0"),
          orderline.deleted,
          isEditMode: isEdit,
        );
        return '1';
      }
    } catch (e) {
      log('Error in insertOrUpdateForFetching: $e');
      return '0';
    }
  }

  Future<List<OrderLine>> insertOrUpdateForFetchingwithOrderlineId(
    OrderLine orderline, {
    String? note,
    bool isEdit = false,
    bool isEditNote = false,
  }) async {

    final List<OrderLine> orderLineList = await queryAllRowsByParentId(
        orderline.salesInvoiceId.toString(),
        orderline.code.toString(),
        int.tryParse(orderline.id.toString()),);

    return queryUpdateRowsById(

      int.tryParse(orderLineList[0].id.toString()),

      orderline.salesInvoiceId.toString(),
      orderline.code.toString(),
      orderline.taxAmount,
      orderline.netAmount,
      double.tryParse(orderline.qty ?? "0"),
      orderline.deleted,
      note: note,
      isEditMode: isEdit,
      isEditNote: isEditNote,
    );
  }

  Future<List<OrderLine>> queryAllRowsById(
      String? orderId, String? productId,) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsById');
        return [];
      }
      final recordSnapshots = await db.rawQuery(
          'SELECT * FROM orderline where orderId=? and productId=?',
          [orderId, productId],);
      return recordSnapshots.map((snapshot) {
        final result = OrderLine.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying order lines by ID: $e');
      return [];
    }
  }

  Future<List<OrderLine>> queryAllRowsByIdVflag(
      String? orderId, String? productId,) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsByIdVflag');
        return [];
      }
      final recordSnapshots = await db.rawQuery(
          'SELECT * FROM orderline where orderId=? and productId=? and vflag is null',
          [orderId, productId],);

      return recordSnapshots.map((snapshot) {
        final result = OrderLine.fromMapFromDB(snapshot);
        log(result.toString());
        return result;
      }).toList();
    } catch (e) {
      log('Error querying order lines by ID and vflag: $e');
      return [];
    }
  }

  Future<List<OrderLine>> queryAllRowsByParentId(
      String? orderId, String? productId, int? parentId,) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsByParentId');
        return [];
      }
      final recordSnapshots = await db.rawQuery(
          'SELECT * FROM orderline where orderId=? and productId=? and id=?',
          [orderId, productId, parentId],);
      return recordSnapshots.map((snapshot) {
        final result = OrderLine.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying order lines by parent ID: $e');
      return [];
    }
  }

  Future<List<OrderLine>> updateidandids() async {
    final Database? db = await _db;

    final recordSnapshots = await db?.rawQuery(
      'Update orderline set id=ids',
    );
    return recordSnapshots!.map((snapshot) {
      final result = OrderLine.fromMapFromDB(snapshot);
      return result;
    }).toList();
  }

  Future<void> updateStatus(
      String orderNo1, String vflag1, String orderLineId1,) async {
    final Database? db = await _db;

    await db?.rawQuery(
        'Update orderline set vflag=? where orderId=? and orderLineId=?',
        [vflag1, orderNo1, orderLineId1],);

  }

  Future<void> initialUpdateStatus(
      String orderNo1, String vflag1, String orderLineId1,) async {
    final Database? db = await _db;

    await db?.rawQuery('Update orderline set vflag=? where  orderLineId=?',
        [vflag1, orderLineId1],);

  }

  Future<List<OrderLine>> queryUpdateRowsById(
      int? id,
      String? orderId,
      String? productId,
      double? taxamount,
      double? netAmount,
      double? quantity,
      int? deleted,
      {bool isEditMode = false,
      bool isEditNote = false,
      String? note,}) async {
    final Database? db = await _db;

    final recordSnapshots = isEditMode
        ? await db?.rawQuery(
            'UPDATE orderline set quantity=?,taxamount=?, totalAmount=?, deleted=? where orderId=? and productId=? and id=?',
            [
                quantity,
                taxamount,
                netAmount,
                deleted,
                orderId,
                productId,
                id,
              ])
        : isEditNote
            ? await db?.rawQuery(
                'UPDATE orderline set note=? where orderId=? and productId=? and id=?',
                [
                    note,
                    orderId,
                    productId,
                    id,
                  ])
            : await db?.rawQuery(
                'UPDATE orderline set quantity=(CAST(quantity as float)+?),taxamount=(CAST(taxamount as float)+?), totalAmount=(CAST(totalAmount as float)+?), deleted=? where orderId=? and productId=? and id=? ',
                [
                    quantity,
                    taxamount,
                    netAmount,
                    deleted,
                    orderId,
                    productId,
                    id,
                  ]);

    return recordSnapshots!.map((snapshot) {
      final result = OrderLine.fromMapFromDB(snapshot);
      return result;
    }).toList();
  }

  Future<List<OrderLine>> queryUpdateRowsOnAddOn(
      {int? id,
      String? orderId,
      String? productId,
      double? taxamount,
      double? quantity,
      double? netAmount,
      String? amount,
      String? remarks,}) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryUpdateRowsOnAddOn');
        return [];
      }
      final recordSnapshots = await db.rawQuery(
          'UPDATE orderline set quantity=?, amount=?,taxamount=?, totalAmount=?,remarks=? where orderId=? and productId=? and id=?',
          [
            quantity,
            amount?.toString() ?? '',
            taxamount,
            netAmount,
            remarks,
            orderId ?? '',
            productId ?? '',
            id,
          ]);

      return recordSnapshots.map((snapshot) {
        final result = OrderLine.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error updating order line rows: $e');
      return [];
    }
  }

  Future<List<OrderLine>> queryAllRows() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRows');
        return [];
      }
      const sql = 'SELECT * FROM $table';
      final recordSnapshots = await db.rawQuery(sql);

      return recordSnapshots.map((snapshot) {
        return OrderLine.fromMapFromDB(snapshot);
      }).toList();
    } catch (e) {
      log('Error querying all order lines: $e');
      return [];
    }
  }

  Future<List<OrderLine>> queryOrderRows(String orderid) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryOrderRows');
        return [];
      }
      final recordSnapshots = await db.rawQuery(
          'SELECT * FROM orderline where orderId=? and deleted=0', [orderid],);
      return recordSnapshots.map((snapshot) {
        final result = OrderLine.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying order rows: $e');
      return [];
    }
  }

  Future<List<OrderLine>> queryAllOrderRows(String orderid) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllOrderRows');
        return [];
      }
      final recordSnapshots = await db
          .rawQuery('SELECT * FROM orderline where orderId=?', [orderid]);
      return recordSnapshots.map((snapshot) {
        final result = OrderLine.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying all order rows: $e');
      return [];
    }
  }

  Future<List<OrderLine>> queryAllOrderRowsServer(String orderid) async {
    final Database? db = await _db;

    final recordSnapshots = await db
        ?.rawQuery('SELECT * FROM orderline where orderId=?', [orderid]);
    final orderlinetable = await db?.rawQuery('SELECT * FROM orderline');
    log(orderlinetable.toString());
    return recordSnapshots!.map((snapshot) {
      final result = OrderLine.fromMapFromDBServer(snapshot);
      return result;
    }).toList();
  }

  Future<List<OrderLine>> queryNotNullOrderRowsServer(String orderid) async {
    final Database? db = await _db;

    final recordSnapshots = await db?.rawQuery(
        'SELECT * FROM orderline where orderId=? and orderLineId is not null',
        [orderid],);
    return recordSnapshots!.map((snapshot) {
      final result = OrderLine.fromMapFromDBServer(snapshot);
      return result;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> deleteRow(String oId, String id) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in deleteRow');
        return [];
      }
      final int lineParentId = int.parse(id);
      return await db.rawQuery(
          'DELETE FROM $table WHERE orderId=?  and id=?', [oId, lineParentId],);
    } catch (e) {
      log('Error deleting row: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> deleteCompleteRowsbyOrderId(String? orderId) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in deleteCompleteRowsbyOrderId');
        return [];
      }
      return await db.rawQuery('DELETE FROM $table  WHERE orderId=?', [orderId]);
    } catch (e) {
      log('Error deleting complete rows by order ID: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> deleteCompleteRows() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in deleteCompleteRows');
        return [];
      }
      return await db.rawQuery('DELETE FROM $table');
    } catch (e) {
      log('Error deleting complete rows: $e');
      return [];
    }
  }

  Future<int> delete() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in delete');
        return 0;
      }
      return await db.delete(table);
    } catch (e) {
      log('Error deleting: $e');
      return 0;
    }
  }

  Future<OrderLine> matchOrderlines(String orderNo, String productCode,
      String? remarkss, List<String> selectedAddOns, int qty,) async {
    final Database? db = await _db;
    List<Map<String, dynamic>> isavailable;
    if (selectedAddOns.isEmpty) {
      selectedAddOns.add("7890987698763566");
    }
    if (remarkss == null) {
      isavailable = await db!.rawQuery(
          'select * from orderline where orderId=? and productId=? and remarks is null',
          [orderNo, productCode],);
    } else {
      isavailable = await db!.rawQuery(
          'select * from orderline where orderId=? and productId=? and remarks=?',
          [orderNo, productCode, remarkss],);
    }
    if (isavailable.isNotEmpty) {
      List<Map<String, dynamic>> isavailable1;
      if (selectedAddOns.isEmpty) {
        isavailable1 = await db.rawQuery(
            'select * from  posAddOns where orderId=? and masterProductID=?',
            [orderNo, productCode],);
        if (isavailable1.isEmpty) {
          final List<OrderLine> mapAvailable = isavailable.map((snapshot) {
            final result = OrderLine.fromMapFromDB(snapshot);

            return result;
          }).toList();

          return mapAvailable[0];
        } else {
          isavailable1 = await db.rawQuery(
              'select * from  posAddOns where orderId=? and masterProductID=? ',
              [orderNo, productCode],);
          final List<OrderLine> kk = isavailable.map((snapshot) {
            final result = OrderLine.fromMapFromDB(snapshot);

            return result;
          }).toList();

          final List<PosAddOns> kk1 = isavailable1.map((snapshot) {
            final result = PosAddOns.fromMapFromDB(snapshot);

            return result;
          }).toList();
          OrderLine abc = kk[0];
          for (int k = 0; k < kk.length; k++) {
            var ss = 0;
            for (int z = 0; z < kk1.length; z++) {
              if (kk[k].id == kk1[z].localOrderLinesID) {
                ss = 1;
              }
            }
            if (ss == 0) {
              abc = kk[k];
              break;
            }
          }
          return abc;
        }
      } else {
        final isavailable3 = await db.rawQuery(
            'select count(id) as deleted,localOrderLinesID from  posAddOns where orderId=? and masterProductID=? group by localOrderLinesID',
            [orderNo, productCode],);

        final kk3 = isavailable3.map((snapshot) {
          final result = PosAddOns.fromMapFromDB(snapshot);

          return result;
        }).toList();
        for (var i = 0; i < kk3.length; i++) {
          if (kk3[i].deleted == selectedAddOns.length) {
            final List<String> matchedCodes = [];
            final codes = await db.rawQuery(
                'select * from  posAddOns where orderId=? and masterProductID=? and localOrderLinesID= ?',
                [orderNo, productCode, kk3[i].localOrderLinesID],);
            final List<PosAddOns> x = codes.map((element) {
              final res = PosAddOns.fromMapFromDB(element);
              return res;
            }).toList();
            x.map((PosAddOns e) {
              matchedCodes.add(e.masterProductID?.toString() ?? "0");
            }).toList();
            final condition1 =
                matchedCodes.toSet().difference(selectedAddOns.toSet()).isEmpty;
            final condition2 = matchedCodes.length == selectedAddOns.length;
            if (condition1 && condition2) {
              final List<OrderLine> kk = isavailable.map((snapshot) {
                final result = OrderLine.fromMapFromDB(snapshot);
                return result;
              }).toList();
              for (int k = 0; k < kk.length; k++) {
                if (kk[k].id == x[0].localOrderLinesID) {
                  return kk[k];
                }
              }
            }
          }
        }

      }
    }

    return OrderLine();
  }

  Future<OrderLine> matchOrderlinesForMerging(String productCode,
      String? remarkss, List<String> selectedAddOns, int qty,) async {
    final Database? db = await _db;
    List<Map<String, dynamic>> isavailable;
    if (selectedAddOns.isEmpty) {
      selectedAddOns.add("7890987698763566");
    }
    if (remarkss == null) {
      isavailable = await db!.rawQuery(
          'select * from orderline productId=? and remarks is null',
          [productCode],);
    } else {
      isavailable = await db!.rawQuery(
          'select * from orderline where  productId=? and remarks=?',
          [productCode, remarkss],);
    }
    if (isavailable.isNotEmpty) {
      List<Map<String, dynamic>> isavailable1;
      if (selectedAddOns.isEmpty) {
        isavailable1 = await db.rawQuery(
            'select * from  posAddOns where masterProductID=?', [productCode],);
        if (isavailable1.isEmpty) {
          final List<OrderLine> mapAvailable = isavailable.map((snapshot) {
            final result = OrderLine.fromMapFromDB(snapshot);

            return result;
          }).toList();

          return mapAvailable[0];
        } else {
          isavailable1 = await db.rawQuery(
              'select * from  posAddOns where  masterProductID=? ',
              [productCode],);
          final List<OrderLine> kk = isavailable.map((snapshot) {
            final result = OrderLine.fromMapFromDB(snapshot);

            return result;
          }).toList();

          final List<PosAddOns> kk1 = isavailable1.map((snapshot) {
            final result = PosAddOns.fromMapFromDB(snapshot);

            return result;
          }).toList();
          OrderLine abc = kk[0];
          for (int k = 0; k < kk.length; k++) {
            var ss = 0;
            for (int z = 0; z < kk1.length; z++) {
              if (kk[k].id == kk1[z].localOrderLinesID) {
                ss = 1;
              }
            }
            if (ss == 0) {
              abc = kk[k];
              break;
            }
          }
          return abc;
        }
      } else {
        final isavailable3 = await db.rawQuery(
            'select count(id) as deleted,localOrderLinesID from  posAddOns where  masterProductID=? group by localOrderLinesID',
            [productCode],);

        final kk3 = isavailable3.map((snapshot) {
          final result = PosAddOns.fromMapFromDB(snapshot);

          return result;
        }).toList();
        for (var i = 0; i < kk3.length; i++) {
          if (kk3[i].deleted == selectedAddOns.length) {
            final List<String> matchedCodes = [];
            final codes = await db.rawQuery(
                'select * from  posAddOns where masterProductID=? and localOrderLinesID= ?',
                [productCode, kk3[i].localOrderLinesID],);
            final List<PosAddOns> x = codes.map((element) {
              final res = PosAddOns.fromMapFromDB(element);
              return res;
            }).toList();
            x.map((PosAddOns e) {
              matchedCodes.add(e.productCode!);
            }).toList();
            final condition1 =
                matchedCodes.toSet().difference(selectedAddOns.toSet()).isEmpty;
            final condition2 = matchedCodes.length == selectedAddOns.length;
            if (condition1 && condition2) {
              final List<OrderLine> kk = isavailable.map((snapshot) {
                final result = OrderLine.fromMapFromDB(snapshot);
                return result;
              }).toList();
              for (int k = 0; k < kk.length; k++) {
                if (kk[k].id == x[0].localOrderLinesID) {
                  return kk[k];
                }
              }
            }
          }
        }
      }
    }

    return OrderLine();
  }

  Future<void> queryAllColumns() async {
    final Database? db = await _db;
    final exists = await VersionDao().columnExists(db!, 'orderline', 'kotNo');

    if (!exists) {
      db.execute("ALTER TABLE orderline ADD COLUMN kotNo TEXT;");
    }
  }
}
