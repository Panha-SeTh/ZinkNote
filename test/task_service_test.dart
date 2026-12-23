import 'package:flutter_test/flutter_test.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/model/task_priority.dart';
import 'package:zinknote/service/task_service.dart';

void main() {
  late List<Task> tasks;
  late TaskService service;

  setUp(() {
    tasks = [];
    service = TaskService(tasks);
  });

  test('TS-01 task accepts no due date and keeps priority', () {
    final task = service.createTask('Assignment', priority: TaskPriority.high);
    expect(task.dueDate, isNull);
    expect(task.priority, TaskPriority.high);
    expect(tasks, [same(task)]);
  });

  test('TS-02 blank task title is rejected', () {
    expect(() => service.createTask('  '), throwsArgumentError);
    expect(tasks, isEmpty);
  });

  test('TS-03 subtask IDs are unique across tasks', () {
    final a = service.createTask('A');
    final b = service.createTask('B');
    expect(a.id, isNot(b.id));
    final first = service.addSubtask(a.id, 'Step');
    final second = service.addSubtask(b.id, 'Step');
    expect(first.id, isNot(second.id));
  });

  test('TS-04 valid subtask starts incomplete', () {
    final task = service.createTask('Task');
    final subtask = service.addSubtask(task.id, 'Step 1');
    expect(subtask.isCompleted, isFalse);
    expect(task.subtasks, [same(subtask)]);
  });

  test('TS-05 blank subtask title is rejected', () {
    final task = service.createTask('Task');
    expect(() => service.addSubtask(task.id, ' '), throwsArgumentError);
    expect(task.subtasks, isEmpty);
  });

  test('TS-06 subtask can be completed and reopened', () {
    final task = service.createTask('Task');
    final subtask = service.addSubtask(task.id, 'Step 1');
    service.setSubtaskCompleted(task.id, subtask.id, true);
    expect(subtask.isCompleted, isTrue);
    service.setSubtaskCompleted(task.id, subtask.id, false);
    expect(subtask.isCompleted, isFalse);
  });

  test('TS-07 missing subtask ID preserves current statuses', () {
    final task = service.createTask('Task');
    final subtask = service.addSubtask(task.id, 'Step 1');
    expect(
      () => service.setSubtaskCompleted(task.id, 'missing', true),
      throwsStateError,
    );
    expect(subtask.isCompleted, isFalse);
  });

  test('TS-08 task with unfinished subtask cannot be completed', () {
    final task = service.createTask('Task');
    service.addSubtask(task.id, 'Step 1');
    expect(() => service.setTaskCompleted(task.id, true), throwsStateError);
    expect(task.isCompleted, isFalse);
  });

  test('TS-09 task without subtasks can be completed', () {
    final task = service.createTask('Task');
    service.setTaskCompleted(task.id, true);
    expect(task.isCompleted, isTrue);
  });

  test('TS-10 task with finished subtasks can complete and reopen', () {
    final task = service.createTask('Task');
    final first = service.addSubtask(task.id, 'A');
    final second = service.addSubtask(task.id, 'B');
    service.setSubtaskCompleted(task.id, first.id, true);
    service.setSubtaskCompleted(task.id, second.id, true);
    service.setTaskCompleted(task.id, true);
    expect(task.isCompleted, isTrue);
    service.setTaskCompleted(task.id, false);
    expect(task.isCompleted, isFalse);
  });

  test('TS-11 yesterday is overdue when task is incomplete', () {
    final task = service.createTask(
      'Task',
      dueDate: DateTime(2026, 11, 14, 23, 50),
    );
    expect(service.isOverdue(task, DateTime(2026, 11, 15, 0, 1)), isTrue);
  });

  test('TS-12 due today, no date, or completed is not overdue', () {
    final today = DateTime(2026, 11, 15, 10);
    final dueToday = service.createTask(
      'Due today',
      dueDate: DateTime(2026, 11, 15, 1),
    );
    final undated = service.createTask('Undated');
    final completed = service.createTask(
      'Completed',
      dueDate: DateTime(2026, 11, 12),
    );
    service.setTaskCompleted(completed.id, true);
    expect(service.isOverdue(dueToday, today), isFalse);
    expect(service.isOverdue(undated, today), isFalse);
    expect(service.isOverdue(completed, today), isFalse);
  });

  test('TS-13 a completed task can gain a new incomplete subtask', () {
    final task = service.createTask('Task');
    service.setTaskCompleted(task.id, true);
    final subtask = service.addSubtask(task.id, 'New');
    expect(task.subtasks, [same(subtask)]);
    expect(subtask.isCompleted, isFalse);
    expect(task.isCompleted, isTrue);
  });

  test('TS-14 reopening a subtask changes only the selected subtask', () {
    final task = service.createTask('Task');
    final subtask = service.addSubtask(task.id, 'Step');
    final other = service.addSubtask(task.id, 'Another step');
    service.setSubtaskCompleted(task.id, subtask.id, true);
    service.setSubtaskCompleted(task.id, other.id, true);
    service.setTaskCompleted(task.id, true);

    service.setSubtaskCompleted(task.id, subtask.id, false);
    expect(subtask.isCompleted, isFalse);
    expect(other.isCompleted, isTrue);
    expect(task.isCompleted, isTrue);
  });

  test('updating a task changes its title, due date, and priority', () {
    final task = service.createTask('Original');
    final subtask = service.addSubtask(task.id, 'Step');
    service.setSubtaskCompleted(task.id, subtask.id, true);
    service.setTaskCompleted(task.id, true);
    final dueDate = DateTime(2026, 11, 20);

    final updated = service.updateTask(
      task.id,
      '  Revised  ',
      dueDate: dueDate,
      priority: TaskPriority.high,
    );
    expect(tasks, [same(updated)]);
    expect(updated, same(task));
    expect(task.title, 'Revised');
    expect(task.dueDate, dueDate);
    expect(task.priority, TaskPriority.high);
    expect(task.isCompleted, isTrue);
    expect(task.subtasks, [same(subtask)]);

    service.updateTask(
      task.id,
      task.title,
      dueDate: null,
      priority: task.priority,
    );
    expect(task.dueDate, isNull);
  });

  test('invalid task edits leave the original details intact', () {
    final dueDate = DateTime(2026, 11, 20);
    final task = service.createTask('Original', dueDate: dueDate);

    expect(
      () => service.updateTask(
        task.id,
        '   ',
        dueDate: null,
        priority: TaskPriority.high,
      ),
      throwsArgumentError,
    );
    expect(
      () => service.updateTask(
        'missing',
        'Revised',
        dueDate: null,
        priority: TaskPriority.high,
      ),
      throwsStateError,
    );
    expect(task.title, 'Original');
    expect(task.dueDate, dueDate);
    expect(task.priority, TaskPriority.medium);
  });

  test('deleting a task removes it from the list', () {
    final task = service.createTask('Remove');
    final retained = service.createTask('Keep');
    service.setTaskCompleted(task.id, true);

    service.deleteTask(task.id);
    expect(tasks, [same(retained)]);
    final replacement = TaskService(tasks).createTask('New');
    expect(replacement.id, isNot(task.id));
    expect(() => service.deleteTask(task.id), throwsStateError);
    expect(tasks, [same(retained), same(replacement)]);
  });

  test('only unfinished tasks in priority and date order', () {
    final low = Task(
      id: 'low',
      title: 'Low',
      priority: TaskPriority.low,
      dueDate: DateTime(2026, 11, 30),
    );
    final medium = Task(id: 'medium', title: 'Medium');
    final laterHigh = Task(
      id: 'high-later',
      title: 'High later',
      priority: TaskPriority.high,
      dueDate: DateTime(2026, 12, 5),
    );
    final earlierHigh = Task(
      id: 'high-earlier',
      title: 'High earlier',
      priority: TaskPriority.high,
      dueDate: DateTime(2026, 12, 1),
    );
    final done = Task(
      id: 'done',
      title: 'Done',
      priority: TaskPriority.high,
      isCompleted: true,
    );
    tasks.addAll([medium, laterHigh, earlierHigh, done]);
    tasks.add(low);
    expect(service.getPriorityTasks(), [earlierHigh, laterHigh, medium, low]);
  });

  test('undated tasks are last and empty list is safe', () {
    expect(service.getPriorityTasks(), isEmpty);
    final noDate = Task(
      id: 'undated',
      title: 'No due',
      priority: TaskPriority.low,
    );
    final dated = Task(
      id: 'dated',
      title: 'Dated',
      priority: TaskPriority.low,
      dueDate: DateTime(2026, 11, 30),
    );
    tasks.addAll([noDate, dated]);
    expect(service.getPriorityTasks(), [dated, noDate]);
    dated.isCompleted = true;
    noDate.isCompleted = true;
    expect(service.getPriorityTasks(), isEmpty);
  });

  test('priorities reflect task service changes', () {
    final review = service.createTask('Review notes');
    final assignment = service.createTask(
      'Assignment',
      priority: TaskPriority.low,
    );
    expect(service.getPriorityTasks(), [review, assignment]);

    service.updateTask(
      assignment.id,
      'Submit assignment',
      dueDate: DateTime(2026, 12, 1),
      priority: TaskPriority.high,
    );
    expect(service.getPriorityTasks(), [assignment, review]);

    final draft = service.addSubtask(assignment.id, 'Finish draft');
    expect(
      () => service.setTaskCompleted(assignment.id, true),
      throwsStateError,
    );

    service.setSubtaskCompleted(assignment.id, draft.id, true);
    service.setTaskCompleted(assignment.id, true);
    expect(service.getPriorityTasks(), [review]);
  });
}
