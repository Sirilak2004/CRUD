import 'dart:io';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';

// Main entry point for Task Manager application
void main(List<String> arguments) {
  // Display welcome message
  print('Welcome to Task Manager CLI!');
  print('Dart version: ${getDartVersion()}');

  // Initialize application
  runApp();
}

// Returns Dart runtime version information
String getDartVersion() {
  return 'Dart ${Platform.version.split(' ')[0]}';
}

void runApp() {
  final manager = TaskManager();

  // Seed with a couple of tasks
  manager.addTask(Task(id: '1', title: 'Learn Dart Basics'));
  manager.addTask(
    Task(
      id: '2',
      title: 'Build Flutter App',
      description: 'Create a todo app',
      dueDate: DateTime.now().add(Duration(days: 7)),
    ),
  );

  String? readLine(String prompt) {
    stdout.write(prompt);
    return stdin.readLineSync();
  }

  DateTime? parseDateOrNull(String? input) {
    if (input == null) return null;
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed);
  }

  void printMenu() {
    print('\n=== Task Manager Menu ===');
    print('1) List tasks');
    print('2) View task by id');
    print('3) Add task');
    print('4) Patch task (partial update)');
    print('5) Replace task (full update)');
    print('6) Delete task');
    print('7) Exit');
  }

  bool running = true;
  while (running) {
    printMenu();
    final choice = readLine('Choose an option: ');
    switch (choice?.trim()) {
      case '1':
        print('\n--- Tasks ---');
        if (manager.allTasks.isEmpty) {
          print('(no tasks)');
        } else {
          for (var t in manager.allTasks) {
            print('${t.id}: $t');
          }
        }
        break;

      case '2':
        final id = readLine('Enter id: ')?.trim();
        if (id == null || id.isEmpty) {
          print('Invalid id');
          break;
        }
        final task = manager.getTaskById(id);
        print(task ?? 'Task not found');
        break;

      case '3':
        final id = readLine('New id: ')?.trim();
        final title = readLine('Title: ')?.trim();
        final desc = readLine('Description (optional): ');
        final dueInput = readLine('Due date (YYYY-MM-DD) or blank: ');
        if (id == null || id.isEmpty || title == null || title.isEmpty) {
          print('id and title are required');
          break;
        }
        final due = parseDateOrNull(dueInput);
        final added = manager.addTask(
          Task(id: id, title: title, description: desc ?? '', dueDate: due),
        );
        print(added ? 'Task added' : 'Task id already exists');
        break;

      case '4':
        final id = readLine('id to patch: ')?.trim();
        if (id == null || id.isEmpty) {
          print('Invalid id');
          break;
        }
        final title = readLine('New title (leave blank to keep): ');
        final desc = readLine('New description (leave blank to keep): ');
        final dueInput = readLine('New due date (YYYY-MM-DD) or blank: ');
        final isCompInput = readLine('Is completed? (y/n/blank to keep): ');
        bool? isComp;
        if (isCompInput != null) {
          final v = isCompInput.trim().toLowerCase();
          if (v == 'y')
            isComp = true;
          else if (v == 'n')
            isComp = false;
        }
        final due = parseDateOrNull(dueInput);
        final patched = manager.patchTask(
          id,
          title: (title != null && title.trim().isEmpty) ? null : title,
          description: (desc != null && desc.trim().isEmpty) ? null : desc,
          dueDate: due,
          isCompleted: isComp,
        );
        print(patched ? 'Patched' : 'Task not found');
        break;

      case '5':
        final id = readLine('id to replace: ')?.trim();
        if (id == null || id.isEmpty) {
          print('Invalid id');
          break;
        }
        final title = readLine('Title: ')?.trim();
        final desc = readLine('Description (optional): ');
        final dueInput = readLine('Due date (YYYY-MM-DD) or blank: ');
        if (title == null || title.isEmpty) {
          print('Title required');
          break;
        }
        final due = parseDateOrNull(dueInput);
        final replaced = manager.updateTask(
          Task(id: id, title: title, description: desc ?? '', dueDate: due),
        );
        print(replaced ? 'Replaced' : 'Task not found');
        break;

      case '6':
        final id = readLine('id to delete: ')?.trim();
        if (id == null || id.isEmpty) {
          print('Invalid id');
          break;
        }
        final removed = manager.removeTask(id);
        print(removed ? 'Removed' : 'Task not found');
        break;

      case '7':
      case 'q':
      case 'exit':
        running = false;
        print('Goodbye');
        break;

      default:
        print('Unknown option');
    }
  }
}
