import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqlite_api.dart';

import '../models/version_db_model.dart' show Version;

class VersionDao {
  static const table = 'versions';
  static const id = 'id';
  static const currentVersion = 'currentVersion';
  static const newVersion = 'newVersion';

  static const createTable = '''
          CREATE TABLE $table (
            $id INTEGER PRIMARY KEY AUTOINCREMENT,
            $currentVersion TEXT,
            $newVersion TEXT
            )
          ''';

  Future<Database?> get _db async => DatabaseHelper.instance.database;

  Future<int?> insert(Version version) async {
    try {
      final Database? db = await _db;

      await db?.rawQuery("delete from versions");
      return await db!.insert(table, version.toMapToDb());
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      return null;
    }
  }

  Future<int> update(Map<String, dynamic> row) async {
    final Database? db = await _db;
    final String currentVersions = row[currentVersion] as String;
    return db!.update(table, row,
        where: '$currentVersion = ?', whereArgs: [currentVersions],);
  }

  Future<List<Version>> queryAllRows() async {
    final Database? db = await _db;
    final exists = await tableExists(db!, 'versions');
    if (exists) {
      const sql = 'SELECT * FROM $table';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Version.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } else {
      return [];
    }
  }

  Future<bool> tableExists(Database db, String tableName) async {
    final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName';",);
    return result.isNotEmpty;
  }

  Future<bool> columnExists(Database db, String tableName, String columnName) async {
    final data = await db.rawQuery('PRAGMA table_info($tableName)');
    bool exists = false;
    for (int i = 0; i < data.length; i++) {

      if (data[i].containsValue(columnName)) {
        exists = true;
      }
    }
    return exists;
  }
}
