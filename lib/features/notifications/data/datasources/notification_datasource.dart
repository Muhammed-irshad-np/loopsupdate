import 'dart:developer';

import 'package:f2cflutter/core/database/database_helper.dart';
import 'package:f2cflutter/features/notifications/data/models/notification_model.dart';
import 'package:sqflite/sqflite.dart';

class NotificationDao {
  static const table = 'notifications';
  static const id = 'id';
  static const createTable = '''
          CREATE TABLE $table (
            $id TEXT 
            )
          ''';

  Future<Database?> get _db async => DatabaseHelper.instance.database;

  Future<int> insert(Notifications notification) async {
    final Database? db = await _db;
    await db!.rawQuery('DELETE FROM $table');
    return db.insert(table, notification.toMapToDb());
  }

  Future<List<Notifications>> querySelect() async {
    final Database? db = await _db;
    List<Notifications> notifications = [];
    final recordSnapshots = await db!.rawQuery('select * FROM $table');
    log('Notification table rows:');
    for (var row in recordSnapshots) {
      log(row.toString());
    }
    notifications = recordSnapshots.map((snapshot) {
      final result = Notifications.fromMapFromDB(snapshot);
      return result;
    }).toList();

    return notifications;
  }
}
