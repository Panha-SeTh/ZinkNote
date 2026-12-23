//seth
import 'package:material_ui/material_ui.dart';

import '../../model/note.dart';

class NoteForm extends StatelessWidget {
  const NoteForm({super.key, this.note});

  final Note? note;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(note == null ? 'New note' : 'Edit note')),
      body: const Center(child: Text('Note form placeholder')),
    );
  }
}
