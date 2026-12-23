import '../model/subtask.dart';
import '../model/task.dart';
import '../model/task_priority.dart';

class TaskService {
  static int _nextTaskNumber = 1;
  final List<Task> tasks;

  TaskService(this.tasks);

  Task createTask(
    String title, {
    DateTime? dueDate,
    TaskPriority priority = TaskPriority.medium,
  }) {
    final validTitle = _requireNonBlank(title, 'Task title');
    final task = Task(
      id: _unusedTaskId(),
      title: validTitle,
      dueDate: dueDate,
      priority: priority,
    );
    tasks.add(task);
    return task;
  }

  Task updateTask(
    String taskId,
    String title, {
    required DateTime? dueDate,
    required TaskPriority priority,
  }) {
    final task = _taskOrThrow(taskId);
    task.title = _requireNonBlank(title, 'Task title');
    task.dueDate = dueDate;
    task.priority = priority;
    return task;
  }

  void deleteTask(String taskId) {
    final task = _taskOrThrow(taskId);
    tasks.remove(task);
  }

  Subtask addSubtask(String taskId, String title) {
    final task = _taskOrThrow(taskId);
    final validTitle = _requireNonBlank(title, 'Subtask title');
    final subtask = Subtask(id: _unusedSubtaskId(), title: validTitle);
    task.addSubtask(subtask);
    return subtask;
  }

  void setSubtaskCompleted(String taskId, String subtaskId, bool value) {
    final task = _taskOrThrow(taskId);
    Subtask? selected;
    for (final subtask in task.subtasks) {
      if (subtask.id == subtaskId) {
        selected = subtask;
        break;
      }
    }
    if (selected == null) {
      throw StateError('Subtask not found: $subtaskId');
    }
    selected.setCompleted(value);
  }

  void setTaskCompleted(String taskId, bool value) {
    final task = _taskOrThrow(taskId);
    if (value && task.hasIncompleteSubtasks()) {
      throw StateError('Finish all subtasks before completing this task');
    }
    task.isCompleted = value;
  }

  bool isOverdue(Task task, DateTime referenceDate) {
    if (task.isCompleted || task.dueDate == null) return false;
    final due = task.dueDate!;
    final dueDay = DateTime(due.year, due.month, due.day);
    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    return dueDay.isBefore(today);
  }

  List<Task> getPriorityTasks() {
    final result = tasks.where((task) => !task.isCompleted).toList();
    result.sort((a, b) {
      final byPriority = b.priority.index.compareTo(a.priority.index);
      if (byPriority != 0) return byPriority;
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
    return result;
  }

  Task _taskOrThrow(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    throw StateError('Task not found: $id');
  }

  String _unusedTaskId() {
    var id = 'task-${_nextTaskNumber++}';
    while (tasks.any((task) => task.id == id)) {
      id = 'task-${_nextTaskNumber++}';
    }
    return id;
  }

  String _unusedSubtaskId() {
    var number = 1;
    while (tasks.any(
      (task) => task.subtasks.any((subtask) => subtask.id == 'subtask-$number'),
    )) {
      number++;
    }
    return 'subtask-$number';
  }

  String _requireNonBlank(String text, String fieldName) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) throw ArgumentError('$fieldName cannot be blank');
    return trimmed;
  }
}
