//ketana
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/service/task_service.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/ui/tasks/task_tile.dart';
import 'package:zinknote/ui/tasks/task_form.dart';

class TasksScreen extends StatefulWidget {
  final TaskService service;

  const TasksScreen({super.key, required this.service});
  @override
  State<TasksScreen> createState() {
    return _TasksScreenState();
  }
}

class _TasksScreenState extends State<TasksScreen> {
  bool showCompleted = false;
  bool searching = false;
  String query = '';

  void refreshTasks() {
    setState(() {});
  }

  void onSearchPressed() {
    setState(() {
      searching = !searching;
      showCompleted = searching;
      query = '';
    });
  }

  void onSearchChanged(String value) {
    setState(() {
      query = value.trim().toLowerCase();
    });
  }

  Future<void> onCreateTask() async {
    bool? saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) => TaskForm(service: widget.service),
      ),
    );
    if (!mounted || saved != true) {
      return;
    }
    setState(() {
      query = '';
      searching = false;
      showCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Task> allTasks = widget.service.tasks;
    List<Task> openTasks = [];
    List<Task> completedTasks = [];
    int completedCount = 0;
    for (Task task in allTasks) {
      if (task.isCompleted) {
        completedCount++;
      }
      if (task.title.toLowerCase().contains(query)) {
        if (task.isCompleted) {
          completedTasks.add(task);
        } else {
          openTasks.add(task);
        }
      }
    }
    double progress = allTasks.isEmpty ? 0 : completedCount / allTasks.length;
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
          'Tasks',
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w400),
        ),
        actions: [
          IconButton(
            onPressed: onSearchPressed,
            tooltip: searching ? 'Close search' : 'Search tasks',
            iconSize: 30,
            icon: Icon(searching ? Icons.close : Icons.search),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: FloatingActionButton(
          tooltip: 'New task',
          onPressed: onCreateTask,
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
          Text(
            DateFormat('EEEE, d MMMM').format(DateTime.now()),
            style: const TextStyle(color: Color(0xFF506D86), fontSize: 16),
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
          if (!searching)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
                color: const Color(0xFFE2F4FC),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$completedCount of ${allTasks.length} ${allTasks.length == 1 ? 'task' : 'tasks'} done',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF173B58),
                          ),
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: TextStyle(
                          color: const Color(0xFF11678F),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    color: const Color(0xFF11678F),
                    value: progress,
                    backgroundColor: Colors.white,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (openTasks.isEmpty && completedTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 58),
              child: Text(
                query.isEmpty
                    ? 'Tap + to add a task.'
                    : 'No tasks match your search.',
                textAlign: TextAlign.center,
                style: TextStyle(color: const Color(0xFF506D86), fontSize: 16),
              ),
            ),
          for (final task in openTasks)
            TaskTile(
              task: task,
              service: widget.service,
              onChanged: refreshTasks,
            ),
          if (completedTasks.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF506D86),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 16,
                  ),
                ),
                iconAlignment: IconAlignment.end,
                icon: Icon(
                  showCompleted ? Icons.expand_less : Icons.expand_more,
                ),
                label: Text(
                  'Completed  (${completedTasks.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    showCompleted = !showCompleted;
                  });
                },
              ),
            ),
          if (showCompleted)
            for (final task in completedTasks)
              TaskTile(
                task: task,
                service: widget.service,
                onChanged: refreshTasks,
              ),
        ],
      ),
    );
  }
}
