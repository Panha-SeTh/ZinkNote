//ketana
import 'package:material_ui/material_ui.dart';

import '../../model/subtask.dart';

class SubtaskTile extends StatelessWidget {
  const SubtaskTile({super.key, required this.subtask, this.onChanged});

  final Subtask subtask;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      title: Text(subtask.title),
      value: subtask.isCompleted,
      onChanged: onChanged == null
          ? null
          : (value) => onChanged?.call(value ?? false),
    );
  }
}
