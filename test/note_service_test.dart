import 'package:flutter_test/flutter_test.dart';
import 'package:zinknote/model/note.dart';
import 'package:zinknote/service/note_service.dart';

void main() {
  late List<Note> notes;
  late NoteService service;

  setUp(() {
    notes = [];
    service = NoteService(notes);
  });

  test('note can have empty body and is stored in the list', () {
    final note = service.createNote('Lecture 1');
    expect(note.body, isEmpty);
    expect(notes.single, same(note));
  });

  test('blank note title is rejected', () {
    expect(() => service.createNote('\t '), throwsArgumentError);
    expect(notes, isEmpty);
  });

  test('updating note changes content and update time', () {
    final note = service.createNote('First', body: 'Old');
    final oldUpdatedAt = note.updatedAt;
    final updated = service.updateNote(note.id, 'Second', body: 'New');
    expect(updated, same(note));
    expect(note.title, 'Second');
    expect(note.body, 'New');
    expect(note.updatedAt.isAfter(oldUpdatedAt), isTrue);
  });

  test('unknown note ID leaves existing note unchanged', () {
    final note = service.createNote('Original');
    expect(() => service.updateNote('absent', 'Replacement'), throwsStateError);
    expect(note.title, 'Original');
    expect(notes.length, 1);
  });

  test('deleting selected note leaves other notes', () {
    final n1 = service.createNote('A');
    final n2 = service.createNote('B');
    service.deleteNote(n1.id);
    expect(notes, [same(n2)]);
  });

  test('unknown note cannot delete another note', () {
    final note = service.createNote('Keep');
    expect(() => service.deleteNote('absent'), throwsStateError);
    expect(notes, [same(note)]);
  });

  test('blank edit preserves title and body', () {
    final note = service.createNote('Original', body: 'Keep');
    expect(() => service.updateNote(note.id, ' '), throwsArgumentError);
    expect(note.title, 'Original');
    expect(note.body, 'Keep');
  });
}
