//ketana
import 'package:material_ui/material_ui.dart';

import '../../model/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, this.onTap, this.onChanged});

  final Task task;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(task.title),
      onTap: onTap,
      leading: Checkbox(
        value: task.isCompleted,
        onChanged: onChanged == null
            ? null
            : (value) => onChanged?.call(value ?? false),
      ),
    );
  }
}
