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
    final date = task.dueDate;
    final overdue = service.isOverdue(task, DateTime.now());
    final count = task.subtasks.length;
    return Column(
      children: [
        InkWell(
          onTap: () => onOpenTask(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  tooltip: task.isCompleted ? 'Reopen task' : 'Mark complete',
                  onPressed: () => onToggleTask(context),
                  alignment: Alignment.topLeft,
                  padding: const EdgeInsets.only(left: 4, top: 2),
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 48,
                  ),
                  icon: Icon(
                    task.isCompleted
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: task.isCompleted
                        ? const Color(0xFF11678F)
                        : const Color(0xFF7995AD),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 19,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: task.isCompleted
                              ? const Color(0xFF506D86)
                              : const Color(0xFF173B58),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (showPriority)
                            PriorityBadge(priority: task.priority),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: date == null
                                      ? 'No due date'
                                      : taskDateLabel(date),
                                  style: overdue
                                      ? const TextStyle(
                                          color: Color(0xFFC82F55),
                                        )
                                      : null,
                                ),
                                if (count > 0)
                                  TextSpan(
                                    text:
                                        '  ·  ${task.completedSubtasks} of $count ${count == 1 ? 'subtask' : 'subtasks'}',
                                  ),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF506D86),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Icon(Icons.chevron_right, color: Color(0xFF506D86)),
                ),
              ],
            ),
          ),
        ),
        Divider(
          height: 1,
          indent: showPriority ? 40 : 0,
          color: const Color(0xFFDCE8F1),
        ),
      ],
    );
  }
}
