import '../model/note.dart';

class NoteService {
  final List<Note> notes;

  NoteService(this.notes);

  Note createNote(String title, {String body = ''}) {
    final validTitle = _requireNonBlank(title, 'Note title');

    final note = Note(id: _unusedNoteId(), title: validTitle, body: body);

    notes.add(note);
    return note;
  }

  Note updateNote(String noteId, String title, {String body = ''}) {
    final note = _noteOrThrow(noteId);
    note.editContent(_requireNonBlank(title, 'Note title'), body);
    return note;
  }

  void deleteNote(String noteId) {
    notes.remove(_noteOrThrow(noteId));
  }

  Note _noteOrThrow(String id) {
    for (final note in notes) {
      if (note.id == id) return note;
    }
    throw StateError('Note not found: $id');
  }

  String _unusedNoteId() {
    var number = 1;
    while (notes.any((note) => note.id == 'note-$number')) {
      number++;
    }
    return 'note-$number';
  }

  String _requireNonBlank(String text, String fieldName) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) throw ArgumentError('$fieldName cannot be blank');
    return trimmed;
  }
}
