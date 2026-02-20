import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final List<Task> _tasks = [];

  TaskProvider();

  List<Task> get tasks => List.unmodifiable(_tasks);

  List<Task> get todayTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _tasks.where((t) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      return d == today;
    }).toList();
  }

  List<Task> tasksForDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    return _tasks.where((t) {
      final td = DateTime(t.date.year, t.date.month, t.date.day);
      return td == d;
    }).toList();
  }

  Set<DateTime> get daysWithTasks {
    return _tasks.map((t) => DateTime(t.date.year, t.date.month, t.date.day)).toSet();
  }

  int get totalTasks => _tasks.length;
  int get completedTasks => _tasks.where((t) => t.isDone).length;
  int get pendingTasks => totalTasks - completedTasks;

  double get completionPercentage {
    if (todayTasks.isEmpty) return 0;
    final done = todayTasks.where((t) => t.isDone).length;
    return done / todayTasks.length;
  }

  void addTask(Task task) {
    _tasks.insert(0, task);
    notifyListeners();
  }

  void toggleTask(String id) {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _tasks[idx].isDone = !_tasks[idx].isDone;
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
