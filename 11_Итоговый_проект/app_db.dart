import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'task_item.dart';

class AppDb {
  final Database db;
  AppDb(this.db);

  static Future<AppDb> open() async {
    final db = await openDatabase(
      p.join(await getDatabasesPath(), 'habit_tracker.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            done INTEGER NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return AppDb(db);
  }

  Future<List<TaskItem>> getAll() async {
    final rows = await db.query('tasks', orderBy: 'id DESC');
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<int> insert(TaskItem task) => db.insert('tasks', task.toMap());
  Future<int> update(TaskItem task) => db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  Future<int> delete(int id) => db.delete('tasks', where: 'id = ?', whereArgs: [id]);
}
