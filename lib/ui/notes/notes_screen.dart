//seth
import 'package:material_ui/material_ui.dart';

import '../../service/note_service.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({
    super.key,
    required this.service,
    required this.onChanged,
  });

  final NoteService service;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Notes placeholder'));
  }
}
