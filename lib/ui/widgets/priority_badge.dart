//ketana
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/task_priority.dart';

String priorityName(TaskPriority priority) {
  if (priority == TaskPriority.high) {
    return 'High';
  }
  if (priority == TaskPriority.medium) {
    return 'Medium';
  }
  return 'Low';
}

Color priorityColor(TaskPriority priority) {
  if (priority == TaskPriority.high) {
    return Colors.pink[700]!;
  }
  if (priority == TaskPriority.medium) {
    return Colors.orange[900]!;
  }
  return Colors.lightBlue[900]!;
}

class PriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  const PriorityBadge({super.key, required this.priority});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: priorityColor(priority),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        priorityName(priority),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
