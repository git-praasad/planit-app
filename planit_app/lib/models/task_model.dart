import 'package:uuid/uuid.dart';

enum TaskPriority { low, medium, high }

class Task {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String? time;
  final TaskPriority priority;
  bool isDone;
  final DateTime createdAt;

  Task({
    String? id,
    required this.title,
    this.description = '',
    required this.date,
    this.time,
    this.priority = TaskPriority.medium,
    this.isDone = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  String get priorityLabel {
    switch (priority) {
      case TaskPriority.high:
        return 'High Priority';
      case TaskPriority.medium:
        return 'Medium Priority';
      case TaskPriority.low:
        return 'Low Priority';
    }
  }

  String get subtitle {
    if (isDone) {
      final h = createdAt.hour > 12 ? createdAt.hour - 12 : createdAt.hour;
      final amPm = createdAt.hour >= 12 ? 'PM' : 'AM';
      final m = createdAt.minute.toString().padLeft(2, '0');
      return 'Completed at $h:$m $amPm';
    }
    final parts = <String>[];
    if (time != null) parts.add('Due $time');
    parts.add(priorityLabel);
    return parts.join(' • ');
  }
}
