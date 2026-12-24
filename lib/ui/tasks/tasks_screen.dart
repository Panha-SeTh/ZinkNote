//ketana
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/service/task_service.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/ui/tasks/task_tile.dart';
import 'package:zinknote/ui/tasks/task_form.dart';

class TasksScreen extends StatefulWidget {
  final TaskService service;
  final void Function() onChanged;

  const TasksScreen({
    super.key,
    required this.service,
    required this.onChanged,
  });
  @override
  State<TasksScreen> createState() {
    return _TasksScreenState();
  }
}

class _TasksScreenState extends State<TasksScreen> {
  bool showCompleted = false;
  bool searching = false;
  String query = '';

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
    widget.onChanged();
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
      backgroundColor: Colors.grey[50]!,
      appBar: AppBar(
        backgroundColor: Colors.grey[50]!,
        title: Text(
          'Tasks',
          style: TextStyle(color: Colors.blueGrey[900]!, fontSize: 28),
        ),
        actions: [
          IconButton(
            onPressed: onSearchPressed,
            icon: Icon(searching ? Icons.close : Icons.search),
          ),
          ElevatedButton(
            onPressed: onCreateTask,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue[200]!,
              foregroundColor: Colors.blueGrey[900]!,
            ),
            child: Text('New task'),
          ),
          SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            MaterialLocalizations.of(context).formatFullDate(DateTime.now()),
            style: TextStyle(color: Colors.blueGrey[700]!),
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
                color: Colors.lightBlue[50]!,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$completedCount of ${allTasks.length} complete',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: Colors.blueGrey[900]!,
                          ),
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: TextStyle(
                          color: Colors.lightBlue[900]!,
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    color: Colors.lightBlue[900]!,
                    value: progress,
                    backgroundColor: Colors.white,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(6),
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
                    ? 'Tap New task to get started.'
                    : 'No tasks match your search.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey[700]!, fontSize: 16),
              ),
            ),
          for (final task in openTasks)
            TaskTile(
              task: task,
              service: widget.service,
              onChanged: widget.onChanged,
            ),
          if (completedTasks.isNotEmpty)
            ListTile(
              title: Text('Completed (${completedTasks.length})'),
              trailing: Icon(
                showCompleted ? Icons.expand_less : Icons.expand_more,
              ),
              onTap: () {
                setState(() {
                  showCompleted = !showCompleted;
                });
              },
            ),
          if (showCompleted)
            for (final task in completedTasks)
              TaskTile(
                task: task,
                service: widget.service,
                onChanged: widget.onChanged,
              ),
        ],
      ),
    );
  }
}
