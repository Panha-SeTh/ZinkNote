//ketana
import 'package:material_ui/material_ui.dart';

import '../../service/task_service.dart';

class PriorityScreen extends StatelessWidget {
  const PriorityScreen({
    super.key,
    required this.service,
    required this.onChanged,
  });

  final TaskService service;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Priority placeholder'));
  }
}
