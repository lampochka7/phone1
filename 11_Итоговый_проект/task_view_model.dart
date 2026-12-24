import 'package:flutter/foundation.dart';
import 'task_item.dart';
import 'task_repository.dart';

enum LoadState { loading, data, empty, error }
enum TaskFilter { all, active, done }

class TaskViewModel extends ChangeNotifier {
  final TaskRepository repo;
  TaskViewModel(this.repo);

  LoadState state = LoadState.loading;
  String? error;
  List<TaskItem> _tasks = [];
  String query = '';
  TaskFilter filter = TaskFilter.all;

  List<TaskItem> get tasks {
    var list = _tasks.where((t) {
      final q = query.trim().toLowerCase();
      final matchesQuery = q.isEmpty || t.title.toLowerCase().contains(q) || t.description.toLowerCase().contains(q);
      final matchesFilter = switch (filter) {
        TaskFilter.all => true,
        TaskFilter.active => !t.done,
        TaskFilter.done => t.done,
      };
      return matchesQuery && matchesFilter;
    }).toList();
    return list;
  }

  Future<void> load() async {
    state = LoadState.loading;
    error = null;
    notifyListeners();
    try {
      _tasks = await repo.loadTasks();
      state = _tasks.isEmpty ? LoadState.empty : LoadState.data;
    } catch (e) {
      error = e.toString();
      state = LoadState.error;
    }
    notifyListeners();
  }

  Future<void> add(String title, String description) async {
    await repo.addTask(title, description);
    await load();
  }

  Future<void> toggle(TaskItem task) async {
    await repo.updateTask(task.copyWith(done: !task.done));
    await load();
  }

  Future<void> remove(TaskItem task) async {
    if (task.id == null) return;
    await repo.deleteTask(task.id!);
    await load();
  }

  void setQuery(String v) { query = v; notifyListeners(); }
  void setFilter(TaskFilter f) { filter = f; notifyListeners(); }
}
