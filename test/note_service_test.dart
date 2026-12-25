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

  test('saves a note with just a title', () {
    final note = service.createNote('Lecture 1');
    expect(note.body, isEmpty);
    expect(notes.single, same(note));
  });

  test('rejects a blank note title', () {
    expect(() => service.createNote('\t '), throwsArgumentError);
    expect(notes, isEmpty);
  });

  test('editing a note updates its text and timestamp', () {
    final note = service.createNote('First', body: 'Old');
    final oldUpdatedAt = note.updatedAt;
    final updated = service.updateNote(note.id, 'Second', body: 'New');
    expect(updated, same(note));
    expect(note.title, 'Second');
    expect(note.body, 'New');
    expect(note.updatedAt.isAfter(oldUpdatedAt), isTrue);
  });

  test('editing a missing note leaves other notes alone', () {
    final note = service.createNote('Original');
    expect(() => service.updateNote('absent', 'Replacement'), throwsStateError);
    expect(note.title, 'Original');
    expect(notes.length, 1);
  });

  test('deletes only the selected note', () {
    final n1 = service.createNote('A');
    final n2 = service.createNote('B');
    service.deleteNote(n1.id);
    expect(notes, [same(n2)]);
  });

  test('deleting a missing note leaves the list unchanged', () {
    final note = service.createNote('Keep');
    expect(() => service.deleteNote('absent'), throwsStateError);
    expect(notes, [same(note)]);
  });

  test('a blank title leaves the original note unchanged', () {
    final note = service.createNote('Original', body: 'Keep');
    expect(() => service.updateNote(note.id, ' '), throwsArgumentError);
    expect(note.title, 'Original');
    expect(note.body, 'Keep');
  });
}
