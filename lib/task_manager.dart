import 'task.dart';

// Simple in-memory Task manager with CRUD operations
class TaskManager {
  final List<Task> _tasks = [];
  final Map<String, Task> _taskMap = {};

  // Read: all tasks (unmodifiable)
  List<Task> get allTasks => List.unmodifiable(_tasks);

  // Read: get by id
  Task? getTaskById(String id) => _taskMap[id];

  // Create: add a new task; returns false if id already exists
  bool addTask(Task task) {
    if (_taskMap.containsKey(task.id)) return false;
    _tasks.add(task);
    _taskMap[task.id] = task;
    return true;
  }

  // Update: replace whole Task instance (must keep same id)
  bool updateTask(Task updated) {
    final existing = _taskMap[updated.id];
    if (existing == null) return false;
    final idx = _tasks.indexOf(existing);
    if (idx == -1) return false;
    _tasks[idx] = updated;
    _taskMap[updated.id] = updated;
    return true;
  }

  // Patch: mutate allowed fields of an existing task
  bool patchTask(
    String id, {
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    final task = _taskMap[id];
    if (task == null) return false;
    if (title != null) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;
    return true;
  }

  // Delete
  bool removeTask(String id) {
    final task = _taskMap[id];
    if (task == null) return false;
    _tasks.remove(task);
    _taskMap.remove(id);
    return true;
  }

  // Convenience queries
  List<Task> get pendingTasks => _tasks.where((t) => !t.isCompleted).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();
}
