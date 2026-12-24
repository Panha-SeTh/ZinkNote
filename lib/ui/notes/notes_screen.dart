//seth
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/note.dart';
import 'package:zinknote/service/note_service.dart';
import 'package:zinknote/ui/notes/note_form.dart';
import 'package:zinknote/ui/notes/note_tile.dart';

class NotesScreen extends StatefulWidget {
  final NoteService service;

  const NotesScreen({super.key, required this.service});
  @override
  State<NotesScreen> createState() {
    return _NotesScreenState();
  }
}

class _NotesScreenState extends State<NotesScreen> {
  bool searching = false;
  String query = '';

  void onSearchPressed() {
    setState(() {
      searching = !searching;
      query = '';
    });
  }

  void onSearchChanged(String value) {
    setState(() {
      query = value.trim().toLowerCase();
    });
  }

  Future<void> onEditNote(Note? note) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) =>
            NoteForm(service: widget.service, note: note),
      ),
    );
    if (mounted) {
      setState(() {
        searching = false;
        query = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Note> notes = [];
    for (Note note in widget.service.notes) {
      if (note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query)) {
        notes.add(note);
      }
    }
    notes.sort((first, second) => second.updatedAt.compareTo(first.updatedAt));
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FBFD),
        foregroundColor: const Color(0xFF173B58),
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleSpacing: 14,
        title: const Text(
          'Notes',
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w400),
        ),
        actions: [
          IconButton(
            onPressed: onSearchPressed,
            tooltip: searching ? 'Close search' : 'Search notes',
            iconSize: 30,
            icon: Icon(searching ? Icons.close : Icons.search),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: FloatingActionButton(
          tooltip: 'New note',
          onPressed: () => onEditNote(null),
          backgroundColor: const Color(0xFF86CFEF),
          foregroundColor: const Color(0xFF173B58),
          elevation: 0,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 32),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text(
              notes.length == 1 ? '1 note' : '${notes.length} notes',
              style: const TextStyle(color: Color(0xFF506D86), fontSize: 16),
            ),
          ),
          const SizedBox(height: 24),
          if (searching)
            TextField(
              autofocus: true,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          if (searching) const SizedBox(height: 16),
          if (notes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 58),
              child: Text(
                query.isEmpty
                    ? 'Tap + to start writing.'
                    : 'No notes match your search.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF506D86), fontSize: 16),
              ),
            ),
          for (final note in notes)
            NoteTile(note: note, onTap: () => onEditNote(note)),
        ],
      ),
    );
  }
}
