//ketana
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/service/task_service.dart';
import 'package:zinknote/ui/widgets/confirmation_dialog.dart';
import 'package:zinknote/ui/widgets/priority_badge.dart';
import 'package:zinknote/ui/tasks/task_form.dart';
import 'package:zinknote/ui/tasks/subtask_tile.dart';

String taskDateLabel(BuildContext context, DateTime day) {
  DateTime today = DateTime.now();
  if (DateUtils.isSameDay(day, today)) {
    return 'Today';
  }
  if (DateUtils.isSameDay(
    day,
    DateTime(today.year, today.month, today.day + 1),
  )) {
    return 'Tomorrow';
  }
  String date = MaterialLocalizations.of(context).formatMediumDate(day);
  if (day.year != today.year) {
    return '$date ${day.year}';
  }
  return date;
}

int countCompletedSubtasks(Task task) {
  int count = 0;
  for (final subtask in task.subtasks) {
    if (subtask.isCompleted) {
      count++;
    }
  }
  return count;
}

class TaskDetails extends StatefulWidget {
  final Task task;
  final TaskService service;

  const TaskDetails({super.key, required this.task, required this.service});
  @override
  State<TaskDetails> createState() {
    return _TaskDetailsState();
  }
}

class _TaskDetailsState extends State<TaskDetails> {
  final TextEditingController subtaskTitle = TextEditingController();
  String? warning;
  Task get task => widget.task;
  @override
  void dispose() {
    subtaskTitle.dispose();
    super.dispose();
  }

  void refresh() {
    setState(() => warning = null);
  }

  Future<void> onEditTask() async {
    bool? saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) =>
            TaskForm(task: task, service: widget.service),
      ),
    );
    if (mounted && saved == true) {
      refresh();
    }
  }

  Future<void> onDeleteTask() async {
    bool confirmed = await confirmDelete(context, 'Delete "${task.title}"?');
    if (!mounted || !confirmed) {
      return;
    }
    widget.service.deleteTask(task.id);

    Navigator.pop(context);
  }

  void onAddSubtask() {
    if (subtaskTitle.text.trim().isEmpty) {
      setState(() {
        warning = 'Enter a subtask title.';
      });
      return;
    }
    widget.service.addSubtask(task.id, subtaskTitle.text);
    subtaskTitle.clear();
    refresh();
  }

  void onToggleTask() {
    bool completing = !task.isCompleted;
    if (completing && task.hasIncompleteSubtasks()) {
      int remaining = task.subtasks.length - countCompletedSubtasks(task);
      setState(() {
        warning = remaining == 1
            ? 'Finish the remaining subtask before completing this task.'
            : 'Finish the $remaining remaining subtasks before completing this task.';
      });
      return;
    }
    widget.service.setTaskCompleted(task.id, completing);
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    int count = countCompletedSubtasks(task);
    return Scaffold(
      backgroundColor: Colors.grey[50]!,
      appBar: AppBar(
        backgroundColor: Colors.grey[50]!,
        title: Text('Tasks'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.lightBlue[900]!,
            ),
            onPressed: onEditTask,
            child: Text('Edit'),
          ),
          IconButton(
            onPressed: onDeleteTask,
            icon: Icon(Icons.delete_outline, color: Colors.blueGrey[700]!),
          ),
        ],
      ),
      bottomNavigationBar: warning == null
          ? null
          : Container(
              margin: const EdgeInsets.all(22),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[700]!,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      warning!,
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Text(
            task.title,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w500,
              color: Colors.blueGrey[900]!,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              PriorityBadge(priority: task.priority),
              const SizedBox(width: 12),
              Text(
                task.dueDate == null
                    ? 'No due date'
                    : 'Due ${taskDateLabel(context, task.dueDate!)}',
                style: TextStyle(
                  fontSize: 14,
                  color: widget.service.isOverdue(task, DateTime.now())
                      ? Colors.red[700]!
                      : Colors.blueGrey[700]!,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListTile(
            onTap: onToggleTask,
            leading: Icon(
              task.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: Colors.lightBlue[900]!,
            ),
            tileColor: task.isCompleted ? Colors.lightBlue[50]! : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.blueGrey[100]!),
            ),

            title: Text(
              task.isCompleted ? 'Completed' : 'Mark task complete',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Colors.blueGrey[900]!,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Subtasks',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: Colors.blueGrey[900]!,
                  ),
                ),
              ),
              Text(
                '$count of ${task.subtasks.length}',
                style: TextStyle(fontSize: 14, color: Colors.blueGrey[700]!),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (task.subtasks.isNotEmpty)
            Row(
              children: [
                for (final subtask in task.subtasks)
                  Expanded(
                    child: Container(
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: subtask.isCompleted
                            ? Colors.lightBlue[900]!
                            : Colors.blueGrey[100]!,
                      ),
                    ),
                  ),
              ],
            ),
          for (final subtask in task.subtasks)
            SubtaskTile(
              subtask: subtask,
              onChanged: () {
                widget.service.setSubtaskCompleted(
                  task.id,
                  subtask.id,
                  !subtask.isCompleted,
                );
                refresh();
              },
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: subtaskTitle,
                  onSubmitted: (value) => onAddSubtask(),
                  decoration: InputDecoration(
                    hintText: 'Add a subtask',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.blueGrey[100]!),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue[200]!,
                  foregroundColor: Colors.blueGrey[900]!,
                  minimumSize: const Size(64, 50),
                ),
                onPressed: onAddSubtask,
                child: Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
