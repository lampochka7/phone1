import 'app_db.dart';
import 'task_item.dart';

class TaskRepository {
  final AppDb db;
  TaskRepository(this.db);

  Future<List<TaskItem>> loadTasks() => db.getAll();
  Future<void> addTask(String title, String description) async {
    await db.insert(TaskItem(title: title, description: description, done: false, createdAt: DateTime.now()));
  }
  Future<void> updateTask(TaskItem task) => db.update(task);
  Future<void> deleteTask(int id) => db.delete(id);
}
