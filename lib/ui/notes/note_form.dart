//seth
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/ui/widgets/confirmation_dialog.dart';
import 'package:zinknote/model/note.dart';
import 'package:zinknote/service/note_service.dart';

class NoteForm extends StatefulWidget {
  final NoteService service;
  final Note? note;
  const NoteForm({super.key, required this.service, this.note});
  @override
  State<NoteForm> createState() {
    return _NoteFormState();
  }
}

class _NoteFormState extends State<NoteForm> {
  final TextEditingController title = TextEditingController();
  final TextEditingController body = TextEditingController();
  Note? currentNote;
  DateTime timestamp = DateTime.now();
  @override
  void initState() {
    super.initState();
    currentNote = widget.note;
    if (currentNote != null) {
      title.text = currentNote!.title;
      body.text = currentNote!.body;
      timestamp = currentNote!.updatedAt;
    }
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  void onSaveNote({bool compose = false}) {
    if (title.text.trim().isEmpty) {
      showPrompt(context, 'Title required', 'Enter a title to save this note.');
      return;
    }
    if (currentNote == null) {
      widget.service.createNote(title.text, body: body.text);
    } else {
      widget.service.updateNote(currentNote!.id, title.text, body: body.text);
    }
    if (compose) {
      title.clear();
      body.clear();
      setState(() {
        currentNote = null;
        timestamp = DateTime.now();
      });
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> onDeleteNote() async {
    bool delete = await confirmDelete(
      context,
      currentNote == null ? 'Discard draft?' : 'Delete note?',
      item: currentNote?.title,
    );
    if (!mounted || !delete) {
      return;
    }
    if (currentNote != null) {
      widget.service.deleteNote(currentNote!.id);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    String date = DateUtils.isSameDay(timestamp, DateTime.now())
        ? 'Today'
        : MaterialLocalizations.of(context).formatMediumDate(timestamp);
    String time = TimeOfDay.fromDateTime(timestamp).format(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FBFD),
        scrolledUnderElevation: 0,
        leadingWidth: 104,
        leading: TextButton.icon(
          onPressed: () => Navigator.maybePop(context),
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF11678F)),
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          label: const Text(
            'Notes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF11678F),
            ),
            onPressed: () => onSaveNote(),
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFDCE8F1))),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: currentNote == null
                      ? 'Discard draft'
                      : 'Delete note',
                  onPressed: onDeleteNote,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFF506D86),
                  ),
                ),
                IconButton(
                  tooltip: 'Save and write another note',
                  onPressed: () => onSaveNote(compose: true),
                  icon: const Icon(Icons.edit_square, color: Color(0xFF11678F)),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
        child: ListView(
          children: [
            Text(
              '$date at $time',
              style: TextStyle(fontSize: 16, color: const Color(0xFF506D86)),
            ),
            const SizedBox(height: 18),
            TextField(
              cursorColor: const Color(0xFF11678F),
              controller: title,
              style: TextStyle(
                fontSize: 31,
                color: const Color(0xFF173B58),
                fontWeight: FontWeight.w400,
              ),
              autofocus: currentNote == null,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: 'Title',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                isCollapsed: true,
                hintStyle: TextStyle(color: const Color(0xFF506D86)),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              cursorColor: const Color(0xFF11678F),
              controller: body,
              minLines: 16,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              style: TextStyle(
                fontSize: 18,
                height: 1.65,
                color: const Color(0xFF173B58),
              ),
              decoration: InputDecoration(
                hintText: 'Start typing…',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                isCollapsed: true,
                hintStyle: TextStyle(color: const Color(0xFF506D86)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
