import 'package:f2cflutter/features/auth/data/datasources/avatar_datasource.dart';
import 'package:f2cflutter/features/version/data/datasources/version_datasource.dart';
import 'package:f2cflutter/features/products/data/datasources/addons_datasource.dart';
import 'package:f2cflutter/features/notifications/data/datasources/notification_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/order_line_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/orders_datasource.dart';
import 'package:f2cflutter/features/orders/data/datasources/pos_addons_datasource.dart';
import 'package:f2cflutter/features/products/data/datasources/products_datasource.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'test_dao.dart';

class DatabaseHelper {

  // make this a singleton class
  DatabaseHelper._privateConstructor();
  static Database? _database;
  var databaseFactory = databaseFactoryFfi;
  static const databaseName = 'loopsPOS.db';
  static const _databaseVersion = 1;
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<bool> databaseExists(String path) =>
      databaseFactory.databaseExists(path);

  // Initialize the Database
  Future<Database?> get database async {
    if (_database != null) {
      return _database;
    } else {
      // lazily instantiate the db the first time it is accessed
      _database = await _initDatabase();
      return _database;
    }
  }

  int get databaseVersion {
    return _databaseVersion;
  }

  Future<Database?> _initDatabase() async {
    // Get the Device's Documents directory to store the Offline Database
    if (Platform.isWindows || Platform.isLinux) {
      // Initialize FFI
      sqfliteFfiInit();

      return databaseFactory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: _databaseVersion,
          onCreate: _onCreate,
        ),
      );
    } else {
      final String path = await getPath();
      return openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    }
  }

  //get path
  Future<String> getPath() async {
    final Directory? documentsDirectory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();
    final String path = join(documentsDirectory!.path, databaseName);
    return path;
  }

  //create table
  void _onCreate(Database db, int version) async {
    _onUpdateCreate(db, _databaseVersion);
  }

  //create table on update
  void _onUpdateCreate(Database db, int version) async {
    await db.execute(VersionDao.createTable);
    await db.execute(ProductsDao.createTable);
    await db.execute(TestDao.createTable);
    await db.execute(MasterAddOnsDao.createTable);
    await db.execute(OrdersDao.createTable);
    await db.execute(OrderLineDao.createTable);
    await db.execute(PosAddOnsDao.createTable);
    await db.execute(NotificationDao.createTable);
    await db.execute(AvatarDao.createTable);
  }

  // Method to Truncate the Table
  Future<int> truncateTable(String table) async {
    final dbClient = await database;
    await dbClient?.delete("orders");
    await dbClient?.delete("orderline");
    await dbClient?.delete("products");
    await dbClient?.delete("posAddOns");
    return 1;
  }

  // Method to Close the Database
  Future<void> close() async {
    final dbClient = await database;
    dbClient!.close();
  }
}
