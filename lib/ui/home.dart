//seth
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/service/note_service.dart';
import 'package:zinknote/service/task_service.dart';

import 'package:zinknote/ui/notes/notes_screen.dart';
import 'package:zinknote/ui/tasks/tasks_screen.dart';
import 'package:zinknote/ui/priority/priority_screen.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() {
    return _HomeState();
  }
}

class _HomeState extends State<Home> {
  final NoteService notes = NoteService([]);
  final TaskService tasks = TaskService([]);
  int selectedIndex = 0;

  void onTabSelected(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  Widget navigationItem(int index, String title, IconData icon) {
    final selected = index == selectedIndex;
    final color = selected ? Colors.white : const Color(0xFF506D86);
    return Flexible(
      child: Semantics(
        selected: selected,
        child: TextButton(
          onPressed: () => onTabSelected(index),
          style: TextButton.styleFrom(
            backgroundColor: selected
                ? const Color(0xFF11678F)
                : Colors.transparent,
            foregroundColor: color,
            minimumSize: const Size(100, 56),
            padding: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      NotesScreen(service: notes),
      TasksScreen(service: tasks),
      PriorityScreen(service: tasks),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFD),
      body: pages[selectedIndex],
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFFF9FBFD),
          border: Border(top: BorderSide(color: Color(0xFFDCE8F1))),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                navigationItem(0, 'Notes', Icons.article_outlined),
                navigationItem(1, 'Tasks', Icons.check_circle_outline),
                navigationItem(2, 'Priority', Icons.outlined_flag),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
