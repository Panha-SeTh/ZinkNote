//ketana
import 'package:material_ui/material_ui.dart';

import '../../model/task.dart';
import '../../service/task_service.dart';

class TaskDetails extends StatelessWidget {
  const TaskDetails({
    super.key,
    required this.task,
    required this.service,
    required this.onChanged,
  });

  final Task task;
  final TaskService service;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(task.title)),
      body: const Center(child: Text('Task details placeholder')),
    );
  }
}
