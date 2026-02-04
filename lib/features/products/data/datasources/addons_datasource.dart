import 'package:sqflite/sqflite.dart';

import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:f2cflutter/features/products/data/models/pos_enabled_products_model.dart';

class MasterAddOnsDao {
  static const table = 'masterAddOns';
  static const id = 'id';
  static const productID = 'productID';
  static const masterProductID = "masterProductID";
  static const description = 'description';
  static const productName = 'productName';
  static const rate = 'rate';
  static const quantity = 'quantity';
  static const isAddOn = 'isAddOn';
  static const createTable = '''
          CREATE TABLE IF NOT EXISTS  $table (
            $id INTEGER PRIMARY KEY AUTOINCREMENT,
            $masterProductID TEXT,
            $productID TEXT,
            $rate TEXT,
            $description TEXT,
            $productName TEXT,
            $quantity TEXT,
            $isAddOn TEXT
          )
          ''';
  static const dropTable = 'DROP TABLE IF EXISTS $table';
  Future<Database?> get _db async => DatabaseHelper.instance.database;

  Future<int> insert(Map<String, dynamic> row) async {
    final Database? db = await _db;
    return db!.insert(table, row);
  }

  Future<int> update(Map<String, dynamic> row) async {
    final Database? db = await _db;
    final String pId = row[productID] as String;
    return db!
        .update(table, row, where: '$productID = ?', whereArgs: [pId]);
  }

  Future<int> insertOrUpdateOnlyAddOns(AddOn addOn,
      {required String isAddOn,}) async {
    final Database? db = await _db;
    final List<AddOn> productsList =
        await queryAllRowsById(addOn.productId.toString());
    if (productsList.isEmpty) {
      return db!.insert(
          table,
          addOn.toMapToDb(
              isItAddOn: true,
              pId: addOn.addonProductId.toString(),
              mId: addOn.productId.toString(),),);
    } else {
      return update(addOn.toMapToDb(
          isItAddOn: true,
          pId: addOn.productId.toString(),
          mId: addOn.productId.toString(),),);
    }
  }

  Future<int> insertOnlyNonAddOns(AddOn addOn) async {
    final Database? db = await _db;
    final List<AddOn> addons = await queryAllRowsById(addOn.id.toString());
    if (addons.isEmpty) {
      return db!.insert(
          table,
          addOn.toMapToDb(
              isItAddOn: false,
              pId: addOn.id.toString(),
              mId: addOn.productId.toString(),),);
    } else {
      return db!.update(
          table,
          addOn.toMapToDb(
              isItAddOn: false,
              pId: addOn.id.toString(),
              mId: addOn.productId.toString(),),);
    }
  }

  Future<List<AddOn>> queryAllRowsByIdAndAddOn(
      String? id, String? isAddOn,) async {
    final Database? db = await _db;
    final recordSnapshots = await db?.rawQuery(
        'SELECT * FROM masterAddOns where masterProductID=? and isAddOn=?',
        [id, isAddOn],);
    return recordSnapshots!.map((snapshot) {
      final result = AddOn.fromMapFromDB(snapshot);
      return result;
    }).toList();
  }

  Future<List<AddOn>> queryAllRowsById(String? id) async {
    final Database? db = await _db;
    final recordSnapshots = await db
        ?.rawQuery('SELECT * FROM masterAddOns where productID=?', [id]);
    return recordSnapshots!.map((snapshot) {
      final result = AddOn.fromMapFromDB(snapshot);
      return result;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> deleteAddOnRowsBasedOnCondition(String? id, String? isAddOn) async {
    final Database? db = await _db;

    return db!.rawQuery(
        'DELETE FROM $table where masterProductID=? and isAddOn=?',
        [id, isAddOn],);
  }

  Future<List<Map<String, dynamic>>> deleteConditionByProductId(String? id, String? isAddOn) async {
    final Database? db = await _db;

    return db!.rawQuery(
        'DELETE FROM $table where productID=? and isAddOn=?', [id, isAddOn],);
  }
}
