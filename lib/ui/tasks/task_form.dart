//ketana
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/model/task.dart';
import 'package:zinknote/model/task_priority.dart';
import 'package:zinknote/ui/widgets/priority_badge.dart';
import 'package:zinknote/service/task_service.dart';

class TaskForm extends StatefulWidget {
  final TaskService service;
  final Task? task;
  const TaskForm({super.key, required this.service, this.task});
  @override
  State<TaskForm> createState() {
    return _TaskFormState();
  }
}

class _TaskFormState extends State<TaskForm> {
  final TextEditingController title = TextEditingController();
  DateTime? date;
  TaskPriority priority = TaskPriority.high;
  String? error;

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      title.text = widget.task!.title;
      date = widget.task!.dueDate;
      priority = widget.task!.priority;
    }
  }

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Future<void> onPickDate() async {
    DateTime? result = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2200, 12, 31),
      confirmText: 'Set date',
    );
    if (mounted && result != null) {
      setState(() {
        date = result;
      });
    }
  }

  void onSaveTask() {
    if (title.text.trim().isEmpty) {
      setState(() {
        error = 'Enter a title to save this task.';
      });
      return;
    }
    if (widget.task == null) {
      widget.service.createTask(title.text, dueDate: date, priority: priority);
    } else {
      widget.service.updateTask(
        widget.task!.id,
        title.text,
        dueDate: date,
        priority: priority,
      );
    }
    Navigator.pop(context, true);
  }

  Widget priorityButton(TaskPriority option) {
    bool selected = option == priority;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? priorityColor(option) : Colors.white,
          foregroundColor: selected ? Colors.white : Colors.blueGrey[700]!,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.all(4),
          side: BorderSide(
            color: selected ? priorityColor(option) : Colors.blueGrey[100]!,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () {
          setState(() {
            priority = option;
          });
        },
        child: Text(priorityName(option)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50]!,
      appBar: AppBar(
        backgroundColor: Colors.grey[50]!,
        title: Text(widget.task == null ? 'Tasks' : 'Task'),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlue[200]!,
                foregroundColor: Colors.blueGrey[900]!,
                minimumSize: const Size(64, 50),
              ),
              onPressed: onSaveTask,
              child: Text(widget.task == null ? 'Create task' : 'Save changes'),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        children: [
          Text(
            widget.task == null ? 'New task' : 'Edit task',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w500,
              color: Colors.blueGrey[900]!,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'Title',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: Colors.blueGrey[900]!,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: title,
            onChanged: (value) {
              if (error != null) {
                setState(() {
                  error = null;
                });
              }
            },
            decoration: InputDecoration(
              hintText: 'Task title',
              errorText: error,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.blueGrey[100]!),
              ),
            ),
          ),
          const SizedBox(height: 36),
          Row(
            children: [
              Text(
                'Due date',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Colors.blueGrey[900]!,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Optional',
                style: TextStyle(fontSize: 14, color: Colors.blueGrey[700]!),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.blueGrey[100]!),
            ),
            child: ListTile(
              onTap: onPickDate,
              title: Text(
                date == null
                    ? 'No due date'
                    : '${MaterialLocalizations.of(context).formatMediumDate(date!)} ${date!.year}',
                style: TextStyle(
                  color: date == null
                      ? Colors.blueGrey[700]!
                      : Colors.blueGrey[900]!,
                  fontSize: 16,
                ),
              ),
              leading: Icon(
                Icons.calendar_today_outlined,
                color: Colors.lightBlue[900]!,
              ),
              trailing: date == null
                  ? null
                  : IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          date = null;
                        });
                      },
                    ),
            ),
          ),
          const SizedBox(height: 36),
          Text(
            'Priority',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: Colors.blueGrey[900]!,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              priorityButton(TaskPriority.high),
              const SizedBox(width: 6),
              priorityButton(TaskPriority.medium),
              const SizedBox(width: 6),
              priorityButton(TaskPriority.low),
            ],
          ),
        ],
      ),
    );
  }
}
