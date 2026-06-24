import 'package:flutter/material.dart';
import 'notification_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student To-Do',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TodoHomePage(),
    );
  }
}

// ─── Category Model ───────────────────────────────────────────
class TaskCategory {
  final String name;
  final Color color;
  final IconData icon;

  const TaskCategory({
    required this.name,
    required this.color,
    required this.icon,
  });
}

const List<TaskCategory> categories = [
  TaskCategory(name: 'All',     color: Colors.deepPurple, icon: Icons.list),
  TaskCategory(name: 'Math',    color: Colors.orange,     icon: Icons.calculate),
  TaskCategory(name: 'Science', color: Colors.green,      icon: Icons.science),
  TaskCategory(name: 'IT',      color: Colors.blue,       icon: Icons.computer),
  TaskCategory(name: 'Other',   color: Colors.grey,       icon: Icons.folder),
];

// ─── Task Model ───────────────────────────────────────────────
class Task {
  String title;
  bool done;
  String category;
  DateTime? reminder;
  final int id;

  Task({
    required this.title,
    required this.category,
    this.done = false,
    this.reminder,
    required this.id,
  });
}

// ─── Home Page ────────────────────────────────────────────────
class TodoHomePage extends StatefulWidget {
  const TodoHomePage({super.key});

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  final List<Task> _tasks = [];
  String _selectedFilter = 'All';
  int _idCounter = 0;

  List<Task> get _filteredTasks => _selectedFilter == 'All'
      ? _tasks
      : _tasks.where((t) => t.category == _selectedFilter).toList();

  void _deleteTask(Task task) {
    NotificationHelper.cancelNotification(task.id);
    setState(() => _tasks.remove(task));
  }

  void _toggleTask(Task task) {
    setState(() => task.done = !task.done);
  }

  void _openAddTaskSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddTaskSheet(
        onAdd: (title, category, reminder) {
          final task = Task(
            title: title,
            category: category,
            reminder: reminder,
            id: _idCounter++,
          );
          if (reminder != null) {
            NotificationHelper.scheduleNotification(
              id: task.id,
              title: '📚 Reminder: ${task.category}',
              body: task.title,
              scheduledTime: reminder,
            );
          }
          setState(() => _tasks.add(task));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text(
          '📚 Student To-Do',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // ── Category Filter Chips ──
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              itemCount: categories.length,
              itemBuilder: (_, i) {
                final cat = categories[i];
                final selected = _selectedFilter == cat.name;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: selected,
                    label: Row(
                      children: [
                        Icon(cat.icon, size: 16,
                            color: selected ? Colors.white : cat.color),
                        const SizedBox(width: 4),
                        Text(cat.name,
                            style: TextStyle(
                                color: selected ? Colors.white : cat.color,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    backgroundColor: Colors.white,
                    selectedColor: cat.color,
                    onSelected: (_) =>
                        setState(() => _selectedFilter = cat.name),
                  ),
                );
              },
            ),
          ),

          // ── Task List ──
          Expanded(
            child: _filteredTasks.isEmpty
                ? const Center(
                    child: Text('No tasks here! Tap + to add one 🎯',
                        style: TextStyle(color: Colors.grey, fontSize: 16)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredTasks.length,
                    itemBuilder: (_, i) {
                      final task = _filteredTasks[i];
                      final cat = categories
                          .firstWhere((c) => c.name == task.category);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: Checkbox(
                            value: task.done,
                            activeColor: cat.color,
                            onChanged: (_) => _toggleTask(task),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              decoration: task.done
                                  ? TextDecoration.lineThrough
                                  : null,
                              color:
                                  task.done ? Colors.grey : Colors.black87,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(cat.icon, size: 13, color: cat.color),
                                const SizedBox(width: 4),
                                Text(task.category,
                                    style: TextStyle(
                                        color: cat.color,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12)),
                              ]),
                              if (task.reminder != null)
                                Row(children: [
                                  const Icon(Icons.alarm, size: 13,
                                      color: Colors.deepPurple),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${task.reminder!.day}/${task.reminder!.month}/${task.reminder!.year}  '
                                    '${task.reminder!.hour.toString().padLeft(2, '0')}:${task.reminder!.minute.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.deepPurple),
                                  ),
                                ]),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.redAccent),
                            onPressed: () => _deleteTask(task),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTaskSheet,
        backgroundColor: Colors.deepPurple,
        icon: const Icon(Icons.add, color: Colors.white),
        label:
            const Text('Add Task', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

// ─── Add Task Bottom Sheet ────────────────────────────────────
class AddTaskSheet extends StatefulWidget {
  final void Function(String title, String category, DateTime? reminder) onAdd;

  const AddTaskSheet({super.key, required this.onAdd});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _controller = TextEditingController();
  String _category = 'Math';
  DateTime? _reminder;

  Future<void> _pickReminder() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _reminder = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('New Task',
              style:
                  TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Task title input
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'e.g. Complete algebra homework',
              filled: true,
              fillColor: const Color(0xFFF4F6FB),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),

          // Category selector
          const Text('Category',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: categories
                .where((c) => c.name != 'All')
                .map((cat) => ChoiceChip(
                      label: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(cat.icon, size: 16,
                            color: _category == cat.name
                                ? Colors.white
                                : cat.color),
                        const SizedBox(width: 4),
                        Text(cat.name),
                      ]),
                      selected: _category == cat.name,
                      selectedColor: cat.color,
                      labelStyle: TextStyle(
                          color: _category == cat.name
                              ? Colors.white
                              : Colors.black87),
                      onSelected: (_) =>
                          setState(() => _category = cat.name),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),

          // Reminder picker
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.alarm, color: Colors.deepPurple),
            title: Text(
              _reminder == null
                  ? 'Set Reminder (optional)'
                  : '${_reminder!.day}/${_reminder!.month}/${_reminder!.year}  '
                      '${_reminder!.hour.toString().padLeft(2, '0')}:${_reminder!.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(color: Colors.deepPurple),
            ),
            onTap: _pickReminder,
          ),
          const SizedBox(height: 16),

          // Add button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_controller.text.trim().isEmpty) return;
                widget.onAdd(
                    _controller.text.trim(), _category, _reminder);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Add Task',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}