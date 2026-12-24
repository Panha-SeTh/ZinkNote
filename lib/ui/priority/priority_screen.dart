//ketana
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/task_priority.dart';
import 'package:zinknote/service/task_service.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/ui/widgets/priority_badge.dart';
import 'package:zinknote/ui/tasks/task_tile.dart';

class PriorityScreen extends StatefulWidget {
  final TaskService service;

  const PriorityScreen({super.key, required this.service});
  @override
  State<PriorityScreen> createState() {
    return _PriorityScreenState();
  }
}

class _PriorityScreenState extends State<PriorityScreen> {
  bool searching = false;
  String query = '';

  void refreshTasks() {
    setState(() {});
  }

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
            PriorityBadge(priority: priority, large: true),
            const Spacer(),
            Text(
              group.length == 1 ? '1 task' : '${group.length} tasks',
              style: const TextStyle(color: Color(0xFF506D86), fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (Task task in group)
          TaskTile(
            task: task,
            service: widget.service,
            onChanged: refreshTasks,
            showPriority: false,
          ),
        const SizedBox(height: 42),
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
      backgroundColor: const Color(0xFFF9FBFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FBFD),
        foregroundColor: const Color(0xFF173B58),
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleSpacing: 14,
        title: const Text(
          'Priority',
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

      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        children: [
          Text(
            count == 1 ? '1 open task' : '$count open tasks',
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
          if (count == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 58),
              child: Text(
                query.isEmpty
                    ? 'No open tasks. Create one in Tasks.'
                    : 'No open tasks match your search.',
                textAlign: TextAlign.center,
                style: TextStyle(color: const Color(0xFF506D86), fontSize: 16),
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
