//ketana
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/task_priority.dart';
import 'package:zinknote/service/task_service.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/ui/widgets/priority_badge.dart';
import 'package:zinknote/ui/tasks/task_tile.dart';

class PriorityScreen extends StatefulWidget {
  final TaskService service;
  final void Function() onChanged;

  const PriorityScreen({
    super.key,
    required this.service,
    required this.onChanged,
  });
  @override
  State<PriorityScreen> createState() {
    return _PriorityScreenState();
  }
}

class _PriorityScreenState extends State<PriorityScreen> {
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

  Widget priorityGroup(TaskPriority priority, List<Task> group) {
    return Column(
      children: [
        Row(
          children: [
            PriorityBadge(priority: priority),
            const Spacer(),
            Text(group.length == 1 ? '1 task' : '${group.length} tasks'),
          ],
        ),
        for (Task task in group)
          TaskTile(
            task: task,
            service: widget.service,
            onChanged: widget.onChanged,
            showPriority: false,
          ),
        const SizedBox(height: 32),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Task> high = [];
    List<Task> medium = [];
    List<Task> low = [];
    for (Task task in widget.service.getPriorityTasks()) {
      if (task.title.toLowerCase().contains(query)) {
        if (task.priority == TaskPriority.high) {
          high.add(task);
        } else if (task.priority == TaskPriority.medium) {
          medium.add(task);
        } else {
          low.add(task);
        }
      }
    }
    int count = high.length + medium.length + low.length;
    return Scaffold(
      backgroundColor: Colors.grey[50]!,
      appBar: AppBar(
        backgroundColor: Colors.grey[50]!,
        title: Text(
          'Priority',
          style: TextStyle(color: Colors.blueGrey[900]!, fontSize: 28),
        ),
        actions: [
          IconButton(
            onPressed: onSearchPressed,
            icon: Icon(searching ? Icons.close : Icons.search),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            count == 1 ? '1 open task' : '$count open tasks',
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
          if (count == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 58),
              child: Text(
                query.isEmpty
                    ? 'No open tasks. Create one in Tasks.'
                    : 'No open tasks match your search.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey[700]!, fontSize: 16),
              ),
            ),
          if (high.isNotEmpty) priorityGroup(TaskPriority.high, high),
          if (medium.isNotEmpty) priorityGroup(TaskPriority.medium, medium),
          if (low.isNotEmpty) priorityGroup(TaskPriority.low, low),
        ],
      ),
    );
  }
}
