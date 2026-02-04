import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:f2cflutter/features/auth/data/models/avatar_model.dart';
import 'package:sqflite/sqlite_api.dart';

class AvatarDao {
  static const table = 'avatar';
  static const id = 'id';
  static const avatarUrl = 'avatarUrl';
  static const userId = 'userId';
  static const userName = 'userName';
  static const createTable = '''
          CREATE TABLE IF NOT EXISTS $table (
            $id INTEGER PRIMARY KEY AUTOINCREMENT,
            $avatarUrl TEXT,
            $userId TEXT,
            $userName TEXT
            )
          ''';

  Future<Database?> get _db async => DatabaseHelper.instance.database;

  Future<int> insert(Avatars avatar) async {
    final Database? db = await _db;

    return db!.insert(table, avatar.toMapToDb());
  }

  Future<int> update(Map<String, dynamic> row) async {
    final Database? db = await _db;
    final String userIds = row[userId] as String;
    return db!
        .update(table, row, where: '$userId = ?', whereArgs: [userIds]);
  }

  Future<int> insertOrUpdateForFetching(Avatars avatar) async {
    final Database? db = await _db;
    final List<Avatars> avatarList = await queryAllRowsById(avatar.userId);
    if (avatarList.isEmpty) {
      return db!.insert(table, avatar.toMapToDb());
    } else {
      return update(avatar.toMapToDb());
    }
  }

  Future<List<Avatars>> queryAllRowsById(String? userIds) async {
    final Database? db = await _db;
    final sql = 'SELECT * FROM $table where $userId="$userIds"';
    final recordSnapshots = await db?.rawQuery(sql);
    return recordSnapshots!.map((snapshot) {
      final result = Avatars.fromMapFromDB(snapshot);
      return result;
    }).toList();
  }

  Future<List<Avatars>> queryAllRows() async {
    final Database? db = await _db;
    final exists = await tableExists(db!, table);
    if (exists) {
      const sql = 'SELECT * FROM $table';
      final recordSnapshots = await db.rawQuery(sql);
      return recordSnapshots.map((snapshot) {
        final result = Avatars.fromMapFromDB(snapshot);
        return result;
      }).toList();
    } else {
      await db.execute(AvatarDao.createTable);
      return [];
    }
  }

  Future<bool> tableExists(Database db, String tableName) async {
    final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE   type='table' AND name='$tableName';",);
    return result.isNotEmpty;
  }
}
