//ketana
import 'package:material_ui/material_ui.dart';

import '../../model/task_priority.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(priority.name));
  }
}
