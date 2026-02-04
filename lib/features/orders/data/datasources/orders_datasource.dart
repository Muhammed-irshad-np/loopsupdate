import 'dart:developer';

import 'package:f2cflutter/features/version/data/datasources/version_datasource.dart' show VersionDao;
import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:f2cflutter/features/orders/data/models/order_model.dart';
import 'package:sqflite/sqflite.dart';

class OrdersDao {
  static const table = 'orders';
  static const id = 'id';
  static const orderId = 'orderId';
  static const localId = 'localId';
  static const companyId = 'companyId';
  static const invoiceNo = 'salesInvoiceNo';
  static const customerName = 'customerName';
  static const customerId = 'customerId';
  static const email = "email";
  static const mobileNo = "mobileNo";
  static const orderType = 'orderType';
  static const tableNo = 'tableNo';
  static const floorNo = 'floorNo';
  static const orderNo = 'orderNo';
  static const amount = 'amount';
  static const taxAmount = 'taxAmount';
  static const netAmount = 'netAmount';
  static const orderDate = "orderDate";
  static const postedDate = "postedDate";
  static const orderTime = "orderTime";
  static const guestCount = "noOfGuest";
  static const vflag = "vflag";
  static const flag = "flag";
  static const seatId = "seatId";
  static const unPostedDate = "unPostedDate";
  static const unPostedUserID = "unPostedUserID";
  static const unPostedUserName = "unPostedUserName";
  static const postedUserID = "postedUserID";
  static const postedUserName = "postedUserName";
  static const mode = "mode";
  static const notes = "notes";
  static const staffId = "staffId";
  static const staffName = "staffName";
  static const kotNo = "kotNo";
  static const voidNo = "voidNo";
  static const cancelNo = "cancelNo";
  static const orderCompletedUserName = "orderCompletedUserName";
  static const orderCompletedDate = "orderCompletedDate";
  static const createTable = '''
          CREATE TABLE IF NOT EXISTS $table (
            $id INTEGER PRIMARY KEY AUTOINCREMENT,
            $orderId TEXT,
            $localId TEXT,
            $customerId TEXT,
            $customerName TEXT,
            $guestCount TEXT,
            $email TEXT,
            $mobileNo TEXT,
            $tableNo TEXT,
            $orderType TEXT,
            $orderNo TEXT,
            $floorNo TEXT,
            $orderDate TEXT,
            $postedDate TEXT,
            $orderTime TEXT,
            $companyId TEXT,
            $invoiceNo TEXT,
            $amount TEXT,
            $taxAmount TEXT,
            $netAmount TEXT,
            $vflag TEXT,
            $flag TEXT,
            $seatId TEXT,
            $unPostedDate TEXT,
            $unPostedUserID TEXT,
            $unPostedUserName TEXT,
            $postedUserID TEXT,
            $postedUserName TEXT,
            $mode TEXT,
            $notes TEXT,
            $staffId TEXT,
            $staffName TEXT,
            $kotNo TEXT,
            $voidNo TEXT,
            $cancelNo TEXT,
            $orderCompletedUserName TEXT,
            $orderCompletedDate TEXT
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
      log('Error inserting order: $e');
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
      final String orderedId = row[orderId] as String;
      return await db.update(table, row, where: '$orderId = ?', whereArgs: [orderedId]);
    } catch (e) {
      log('Error updating order: $e');
      rethrow;
    }
  }

  Future<int> insertOrders(Orders order, dynamic context) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in insertOrders');
        return 0;
      }
      return await db.insert(table, order.toMapToDb(context));
    } catch (e) {
      log('Error inserting order: $e');
      rethrow;
    }
  }

  void setAmounts(Orders order) {
    if (order.vflag == "3") {
      order.amount = order.amount;
      order.taxAmount = order.taxAmount;
      order.netAmount = order.taxAmount;
    }
  }

  Future<int> insertOrUpdateForFetching(Orders order, dynamic context) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in insertOrUpdateForFetching');
        return 0;
      }
      if (order.salesInvoiceId == null ||
          order.salesInvoiceId.toString() == "null") {
        return await db.insert(table, order.toMapToDb(context));
      }
      final List<Orders> ordersList =
          await queryAllRowsById(int.tryParse(order.salesInvoiceId.toString()));
      if (ordersList.isEmpty) {
        setAmounts(order);
        return await db.insert(table, order.toMapToDb(context));
      } else {
        setAmounts(order);
        return await update(order.toMapToDb(context));
      }
    } catch (e) {
      log('Error in insertOrUpdateForFetching: $e');
      rethrow;
    }
  }

  Future<List<Orders>> insertOrUpdateForFetching1(Orders order,
      {bool isFromPopup = false,}) async {
    return queryUpdateRowsById(
      order.invoiceNo as String?,
      double.tryParse(order.amount ?? "0.0"),
      double.tryParse(order.taxAmount),
      double.tryParse(order.netAmount),
      isFromPopup: isFromPopup,
    );
  }

  Future<List<Orders>> queryUpdateRowsById(
      String? orderId, double? amount1, double? taxAmount, double? netAmount,
      {bool isFromPopup = false,}) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryUpdateRowsById');
        return [];
      }
      final recordSnapshots = isFromPopup
          ? await db.rawQuery(
              'UPDATE orders set amount=(select sum(cast(amount as float)) * cast(quantity as float) from orderline where orderno=?),taxamount=(select sum(cast(taxamount as float)) from orderline where orderno=?), netAmount=(select sum(cast(totalAmount as float)) from orderline where orderno=?) where orderNo=?',
              [
                  orderId,
                  orderId,
                  orderId,
                  orderId,
                ])
          : await db.rawQuery(
              'UPDATE orders set amount=(CAST(amount as float)+?),taxamount=(CAST(taxamount as float)+?), netAmount=(CAST(netAmount as float)+?) where orderNo=?',
              [amount1, taxAmount, netAmount, orderId],);

      log(recordSnapshots.toString());
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error in queryUpdateRowsById: $e');
      return [];
    }
  }

  Future<List<Orders>> queryAllRowsById(int? orderID) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsById');
        return [];
      }
      final recordSnapshots = await db.query(
        table,
        where: '$orderId = ?',
        whereArgs: [orderID],
        orderBy: 'id desc',
      );
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying orders by ID: $e');
      return [];
    }
  }

  Future<Orders?> queryAllRowsByIds(String? orderID) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsByIds');
        return null;
      }
      final recordSnapshots =
          await db.rawQuery('SELECT * FROM orders where orderNo=? ', [orderID]);
      if (recordSnapshots.isEmpty) {
        return null;
      }
      final List<Orders> ss = recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
      return ss[0];
    } catch (e) {
      log('Error in queryAllRowsByIds: $e');
      return null;
    }
  }

  Future<List<Orders>> queryAllRowsOrdered() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsOrdered');
        return [];
      }
      const sql = 'SELECT * FROM $table order by $orderDate desc ,id desc';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying all rows ordered: $e');
      return [];
    }
  }

  Future<List<Orders>> setGorder() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in setGorder');
        return [];
      }
      const sql = 'SELECT * FROM $table order by $orderDate desc ,id desc limit 1';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error in setGorder: $e');
      return [];
    }
  }

  Future<List<Orders>> queryAllRowsIncludingTypeHundred() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsIncludingTypeHundred');
        return [];
      }
      const sql = 'SELECT * FROM $table order by id desc';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying all rows including type hundred: $e');
      return [];
    }
  }

  Future<List<Orders>> queryAllRows() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRows');
        return [];
      }
      const sql =
          'SELECT * FROM $table where orderType!=100 and ((vflag<>"4" and vflag<>"5") or vflag is null) order by id DESC';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying all rows: $e');
      return [];
    }
  }

  Future<void> updateStatuswithOrderlineId(String orderLineID, String vflag) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in updateStatuswithOrderlineId');
        return;
      }
      await db.rawQuery(
          'Update orders set vflag=? where orderNo=(SELECT orderId from orderline where orderLineId=?)',
          [vflag, orderLineID],);
    } catch (e) {
      log('Error in updateStatuswithOrderlineId: $e');
      rethrow;
    }
  }

  Future<void> updateStatus(String orderNo, String vflag) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in updateStatus');
        return;
      }
      await db.rawQuery(
          'Update orders set vflag=? where orderNo=?', [vflag, orderNo],);
      if (vflag == "0") {
        await db.rawQuery(
            'Update orderline set vflag=20 where orderId=? and vflag is null',
            [orderNo],);
      }
    } catch (e) {
      log('Error in updateStatus: $e');
      rethrow;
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

  Future<List<Map<String, dynamic>>> deleteSingleOrder(String? orderNo) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in deleteSingleOrder');
        return [];
      }
      await db.rawQuery('DELETE FROM $table where orderId=?', [orderNo]);
      await db.rawQuery('delete from orderline where orderId=?', [orderNo]);
      return await db.rawQuery('delete from posAddOns where orderId=?', [orderNo]);
    } catch (e) {
      log('Error in deleteSingleOrder: $e');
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

  Future<List<Orders>> queryCompletedOrders(String? vflag1) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryCompletedOrders');
        return [];
      }
      final recordSnapshots = await db.query(
        table,
        where: '$vflag = ?',
        whereArgs: [vflag1],
        orderBy: 'id desc',
      );
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying completed orders: $e');
      return [];
    }
  }

  Future<List<Orders>> queryRowsBasedOnFlag() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryRowsBasedOnFlag');
        return [];
      }
      const sql = 'SELECT * FROM $table where flag is not null';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying rows based on flag: $e');
      return [];
    }
  }

  Future<List<Orders>> queryAllRowsForChef() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsForChef');
        return [];
      }
      const sql = 'SELECT * FROM $table where $orderType=100 order by id desc';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Orders.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying rows for chef: $e');
      return [];
    }
  }

  Future<void> queryAllColumns() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllColumns');
        return;
      }
      final exists =
          await VersionDao().columnExists(db, 'orders', 'salesInvoiceNo');
      final kotExistsOrderTable =
          await VersionDao().columnExists(db, 'orders', 'kotNo');

      if (!exists) {
        await db.execute("ALTER TABLE orders ADD COLUMN salesInvoiceNo TEXT;");
      }
      if (!kotExistsOrderTable) {
        await db.execute("ALTER TABLE orders ADD COLUMN kotNo TEXT;");
      }
    } catch (e) {
      log('Error in queryAllColumns: $e');
      rethrow;
    }
  }

  Future<void> updateSalesInvoiceNoAndCompletedUserDetails(
      String invoiceNo,
      String orderCompletedDate,
      String orderCompletedUserName,
      String orderNo,) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in updateSalesInvoiceNoAndCompletedUserDetails');
        return;
      }
      await db.rawQuery(
          'Update orders set salesInvoiceNo=?,orderCompletedUserName=?,orderCompletedDate=? where orderNo=?',
          [invoiceNo, orderCompletedUserName, orderCompletedDate, orderNo],);
    } catch (e) {
      log('Error in updateSalesInvoiceNoAndCompletedUserDetails: $e');
      rethrow;
    }
  }
}
