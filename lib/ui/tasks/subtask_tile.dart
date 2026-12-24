//ketana
import 'package:material_ui/material_ui.dart';

import 'package:zinknote/model/subtask.dart';

class SubtaskTile extends StatelessWidget {
  const SubtaskTile({
    super.key,
    required this.subtask,
    required this.onChanged,
  });

  final Subtask subtask;
  final void Function() onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onChanged,
      leading: Icon(
        subtask.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
        color: Colors.lightBlue[900]!,
      ),
      title: Text(
        subtask.title,
        style: TextStyle(
          fontSize: 17,
          color: subtask.isCompleted
              ? Colors.blueGrey[700]!
              : Colors.blueGrey[900]!,
          decoration: subtask.isCompleted ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}
