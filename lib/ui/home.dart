import 'package:flutter/material.dart';

import '../service/note_service.dart';
import '../service/task_service.dart';
import 'notes/notes_screen.dart';
import 'priority/priority_screen.dart';
import 'tasks/tasks_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NoteService notes = NoteService([]);
  final TaskService tasks = TaskService([]);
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
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.note_outlined),
            selectedIcon: Icon(Icons.note),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_box_outlined),
            selectedIcon: Icon(Icons.check_box),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: 'Priority',
          ),
        ],
      ),
    );
  }
}
