//seth
import 'package:material_ui/material_ui.dart';

import '../service/note_service.dart';
import '../service/task_service.dart';
import 'notes/notes_screen.dart';
import 'tasks/tasks_screen.dart';
import 'priority/priority_screen.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final notes = NoteService([]);
  final tasks = TaskService([]);
  int selectedIndex = 0;

  void refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final pages = [
      NotesScreen(service: notes, onChanged: refresh),
      TasksScreen(service: tasks, onChanged: refresh),
      PriorityScreen(service: tasks, onChanged: refresh),
    ];

    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.notes), label: 'Notes'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tasks'),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            label: 'Priority',
          ),
        ],
      ),
    );
  }
}
