import 'dart:developer';

import 'package:f2cflutter/features/products/data/datasources/addons_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

import 'package:f2cflutter/features/products/data/models/pos_enabled_products_model.dart';

class ProductsDao {
  static const table = 'products';
  static const id = 'id';
  static const productId = 'productId';
  static const companyId = 'companyID';
  static const category = 'category';
  static const subCategory = 'subCategory';
  static const categoryId = 'categoryId';
  static const subCategoryId = 'subCategoryId';
  static const code = 'code';
  static const name = 'name';
  static const description = 'description';
  static const rate = 'rate';
  static const tax = 'tax';
  static const picture = 'picture';
  static const flag = "flag";
  static const vflag = "vflag";
  static const uom = "uom";
  static const cost = "cost";
  static const barcode = "barcode";
  static const productAddOn = "productAddOn";
  static const productCondition = "productCondition";
  static const ipAddress = "ipAddress";
  static const deviceId = "deviceId";
  static const port = "port";
  static const haveAddon = "haveAddOn";
  static const taxId = "taxId";
  static const createTable = '''
          CREATE TABLE IF NOT EXISTS $table (
            $id TEXT,
            $productId TEXT,
            $companyId TEXT,
            $category TEXT,
            $categoryId TEXT,
            $subCategory TEXT ,
            $subCategoryId TEXT,
            $code TEXT,
            $name TEXT,
            $description TEXT,
            $rate TEXT,
            $barcode TEXT,
            $productAddOn TEXT,
            $productCondition TEXT,
            $tax TEXT,
            $taxId INTEGER,
            $ipAddress TEXT,
            $port TEXT,
            $deviceId TEXT,
            $haveAddon BOOLEAN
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
      log('Error inserting product: $e');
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
      final String productId = row[id] as String;
      return await db.update(table, row, where: '$id = ?', whereArgs: [productId]);
    } catch (e) {
      log('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> insertOrUpdateForFetching(Products product) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in insertOrUpdateForFetching');
        return;
      }
      final List<Products> productsList =
          await queryAllRowsById(product.productId.toString());
      if (productsList.isEmpty) {
        await db.insert(table, product.toMapToDb());
        if (product.haveAddon == true) {
          for (AddOn addOn in product.addOn!) {
            await MasterAddOnsDao().insert(addOn.toMapToDb(
                isItAddOn: true,
                pId: addOn.addonProductId.toString(),
                mId: addOn.productId.toString(),),);
          }
        }
        if (product.productCondition == "1") {
          for (AddOn addOn in product.conditions!) {
            await MasterAddOnsDao().insert(addOn.toMapToDb(
                isItAddOn: false,
                pId: addOn.id,
                mId: addOn.productId?.toString(),),);
          }
        }
      } else {
        await update(product.toMapToDb());
        if (product.haveAddon == true) {
          for (AddOn addOn in product.addOn!) {
            await MasterAddOnsDao().insertOrUpdateOnlyAddOns(addOn, isAddOn: "1");
          }
        }
        if (product.productCondition == "1") {
          final List<AddOn> productsList = await MasterAddOnsDao()
              .queryAllRowsByIdAndAddOn(product.productId.toString(), "0");
          for (AddOn addOns in productsList) {
            await MasterAddOnsDao().deleteAddOnRowsBasedOnCondition(
                addOns.productId.toString(), "0",);
          }
          for (AddOn addOn in product.conditions!) {
            await MasterAddOnsDao().insertOnlyNonAddOns(addOn);
          }
        }
      }
    } catch (e) {
      log('Error in insertOrUpdateForFetching: $e');
      rethrow;
    }
  }

  Future<List<Products>> queryAllRowsById(String? productId) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRowsById');
        return [];
      }
      final recordSnapshots = await db.query(
        table,
        where: '$id = ?',
        whereArgs: [productId],
      );
      return recordSnapshots.map((snapshot) {
        final result = Products.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying products by ID: $e');
      return [];
    }
  }

  Future<List<Products>> queryAllCategories() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllCategories');
        return [];
      }
      const sql =
          'SELECT DISTINCT $categoryId,$category FROM $table order by category';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Products.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying all categories: $e');
      return [];
    }
  }

  Future<List<Products>> querySubCategories(String categoryIds) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in querySubCategories');
        return [];
      }
      final recordSnapshots = await db.rawQuery(
          'SELECT DISTINCT subCategory,subCategoryId FROM products WHERE categoryId=? order by subCategory',
          [categoryIds],);
      return recordSnapshots.map((snapshot) {
        final result = Products.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying sub categories: $e');
      return [];
    }
  }

  Future<List<Products>> queryCategoryWiseSubCategories(
      {String? categoryName, String? subCategoryName,}) async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryCategoryWiseSubCategories');
        return [];
      }
      final recordSnapshots = await db.query(
        table,
        where: subCategoryName == "All"
            ? '$category = ?'
            : '$category = ? AND $subCategory = ?',
        whereArgs: subCategoryName == "All"
            ? [categoryName]
            : [categoryName, subCategoryName],
      );
      return recordSnapshots.map((snapshot) {
        final result = Products.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying category wise sub categories: $e');
      return [];
    }
  }

  Future<List<Products>> queryAllRows() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in queryAllRows');
        return [];
      }
      const sql = 'SELECT * FROM $table';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Products.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } catch (e) {
      log('Error querying all rows: $e');
      return [];
    }
  }

  Future<String> deleteAllTables() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in deleteAllTables');
        return "Error";
      }
      final bool res = await tableExists(db, 'orders');
      if (res == true) {
        await db.rawQuery("delete from orders");
      }
      final bool res1 = await tableExists(db, 'orderline');
      if (res1 == true) {
        await db.rawQuery("delete from orderline");
      }

      final bool res3 = await tableExists(db, 'posAddOns');
      if (res3 == true) {
        await db.rawQuery("delete from posAddOns");
      }

      final bool res4 = await tableExists(db, 'notifications');
      if (res4 == true) {
        await db.rawQuery("delete from notifications");
      }
      return "Ok";
    } catch (e) {
      log('Error deleting all tables: $e');
      return "Error";
    }
  }

  Future<void> dropAndCreateTables() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in dropAndCreateTables');
        return;
      }
      await db.execute(OrdersDao.dropTable);
      await db.execute(OrderLineDao.dropTable);
      await db.execute(PosAddOnsDao.dropTable);

      await db.execute(OrdersDao.createTable);
      await db.execute(OrderLineDao.createTable);
      await db.execute(PosAddOnsDao.createTable);
    } catch (e) {
      log('Error dropping and creating tables: $e');
      rethrow;
    }
  }

  Future<void> deleteTable() async {
    try {
      final Database? db = await _db;
      if (db == null) {
        log('Database is null in deleteTable');
        return;
      }
      await db.rawQuery("delete from products");
      await db.rawQuery("delete from masterAddOns");
    } catch (e) {
      log('Error deleting table: $e');
      rethrow;
    }
  }

  Future<bool> tableExists(Database db, String tableName) async {
    try {
      final result = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name=?;", [tableName],);
      return result.isNotEmpty;
    } catch (e) {
      log('Error checking table existence: $e');
      return false;
    }
  }
}
