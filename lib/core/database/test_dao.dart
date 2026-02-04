// Test DAO for database testing purposes
class TestDao {
  static const table = 'test';
  static const id = 'id';
  static const name = 'name';
  static const createTable = '''
          CREATE TABLE IF NOT EXISTS $table (
            $id TEXT ,
            $name TEXT
            )
          ''';
}
