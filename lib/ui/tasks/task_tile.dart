//ketana
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/service/task_service.dart';
import 'package:zinknote/ui/tasks/task_details.dart';
import 'package:zinknote/ui/widgets/priority_badge.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final TaskService service;
  final void Function() onChanged;
  final bool showPriority;
  const TaskTile({
    super.key,
    required this.task,
    required this.service,
    required this.onChanged,
    this.showPriority = true,
  });

  Future<void> onOpenTask(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) =>
            TaskDetails(task: task, service: service),
      ),
    );
    if (context.mounted) {
      onChanged();
    }
  }

  void onToggleTask(BuildContext context) {
    if (!task.isCompleted && task.hasIncompleteSubtasks()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Finish the subtasks first.')));
      return;
    }
    service.setTaskCompleted(task.id, !task.isCompleted);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    DateTime? date = task.dueDate;
    bool overdue = service.isOverdue(task, DateTime.now());
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconButton(
            onPressed: () => onToggleTask(context),
            icon: Icon(
              task.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: Colors.lightBlue[900]!,
            ),
          ),
          title: Text(
            task.title,
            maxLines: 2,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted
                  ? Colors.blueGrey[700]!
                  : Colors.blueGrey[900]!,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showPriority) PriorityBadge(priority: task.priority),
                Text(
                  date == null ? 'No due date' : taskDateLabel(context, date),
                  style: TextStyle(
                    fontSize: 14,
                    color: overdue ? Colors.red[700]! : Colors.blueGrey[700]!,
                  ),
                ),
                if (task.subtasks.isNotEmpty)
                  Text(
                    'Subtasks  ${countCompletedSubtasks(task)}/${task.subtasks.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blueGrey[700]!,
                    ),
                  ),
              ],
            ),
          ),
          trailing: Icon(Icons.chevron_right),
          onTap: () => onOpenTask(context),
        ),
        Divider(height: 1, color: Colors.blueGrey[100]!),
      ],
    );
  }
}
