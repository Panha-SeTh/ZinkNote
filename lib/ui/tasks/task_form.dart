//ketana
import 'package:material_ui/material_ui.dart';

import '../../model/task.dart';

class TaskForm extends StatelessWidget {
  const TaskForm({super.key, this.task});

  final Task? task;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(task == null ? 'New task' : 'Edit task')),
      body: const Center(child: Text('Task form placeholder')),
    );
  }
}
