import 'package:flutter/material.dart';

import '../../model/note.dart';
import '../../service/note_service.dart';
import '../widgets/confirmation_dialog.dart';
import 'note_form.dart';
import 'note_tile.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({
    super.key,
    required this.service,
    required this.onChanged,
  });

  final NoteService service;
  final VoidCallback onChanged;

  static const Color navy = Color(0xFF102F47);
  static const Color skyBlue = Color(0xFF87CEEC);

  Future<void> _openForm(BuildContext context, {Note? existing}) async {
    final result = await Navigator.of(context).push<NoteFormResult>(
      MaterialPageRoute(builder: (_) => NoteForm(initialNote: existing)),
    );
    if (!context.mounted || result == null) return;

    if (existing == null) {
      service.createNote(result.title, body: result.body);
    } else {
      service.updateNote(existing.id, result.title, body: result.body);
    }
    onChanged();
  }

  Future<void> _deleteNote(BuildContext context, Note note) async {
    final label = note.title.isEmpty ? 'Untitled' : note.title;
    final confirmed = await confirmDelete(context, label);
    if (!context.mounted || !confirmed) return;

    service.deleteNote(note.id);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final notes = service.notes;

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: skyBlue,
        foregroundColor: navy,
        elevation: 0,
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: notes.isEmpty
          ? const Center(
              child: Text(
                'No notes yet. Tap + to create one.',
                style: TextStyle(color: Color(0xFF476377)),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: notes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final note = notes[index];
                return NoteTile(
                  note: note,
                  onTap: () => _openForm(context, existing: note),
                  onDelete: () => _deleteNote(context, note),
                );
              },
            ),
    );
  }
}
