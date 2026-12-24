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
  final bool large;
  const PriorityBadge({super.key, required this.priority, this.large = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 12,
        vertical: large ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color: priorityColor(priority),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priorityName(priority),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: large ? 16 : 13,
        ),
      ),
    );
  }
}
