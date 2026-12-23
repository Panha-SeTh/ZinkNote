//seth
import 'package:material_ui/material_ui.dart';

import '../../model/note.dart';

class NoteTile extends StatelessWidget {
  const NoteTile({super.key, required this.note, this.onTap});

  final Note note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(note.title), onTap: onTap);
  }
}
