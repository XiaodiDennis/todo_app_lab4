import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const TodoLabApp());
}

class TodoLabApp extends StatelessWidget {
  const TodoLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 4 Flutter To-Do App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const TodoHomeScreen(),
    );
  }
}

enum TaskFilter { all, active, completed }

class TodoTask {
  TodoTask({
    required this.title,
    required this.description,
    required this.createdAt,
    this.isCompleted = false,
  });

  final String title;
  final String description;
  final DateTime createdAt;
  bool isCompleted;
}

class TodoHomeScreen extends StatefulWidget {
  const TodoHomeScreen({super.key});

  @override
  State<TodoHomeScreen> createState() => _TodoHomeScreenState();
}

class _TodoHomeScreenState extends State<TodoHomeScreen> {
  final List<TodoTask> _tasks = [];
  TaskFilter _selectedFilter = TaskFilter.all;

  Future<void> _openAddTaskScreen() async {
    final TodoTask? newTask = await Navigator.push<TodoTask>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );

    if (newTask != null) {
      setState(() {
        _tasks.insert(0, newTask);
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Task "${newTask.title}" was added.')),
      );
    }
  }

  void _toggleTaskStatus(int index) {
    setState(() {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
    });
  }

  void _deleteTask(int index) {
    final String removedTitle = _tasks[index].title;

    setState(() {
      _tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Task "$removedTitle" was deleted.')),
    );
  }

  List<TodoTask> get _filteredTasks {
    switch (_selectedFilter) {
      case TaskFilter.active:
        return _tasks.where((task) => !task.isCompleted).toList();
      case TaskFilter.completed:
        return _tasks.where((task) => task.isCompleted).toList();
      case TaskFilter.all:
        return List<TodoTask>.from(_tasks);
    }
  }

  int get _completedCount =>
      _tasks.where((task) => task.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final List<TodoTask> visibleTasks = _filteredTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter To-Do App'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTaskScreen,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryPanel(
              totalTasks: _tasks.length,
              completedTasks: _completedCount,
              activeTasks: _tasks.length - _completedCount,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedFilter == TaskFilter.all,
                  onSelected: (_) {
                    setState(() {
                      _selectedFilter = TaskFilter.all;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Active'),
                  selected: _selectedFilter == TaskFilter.active,
                  onSelected: (_) {
                    setState(() {
                      _selectedFilter = TaskFilter.active;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Completed'),
                  selected: _selectedFilter == TaskFilter.completed,
                  onSelected: (_) {
                    setState(() {
                      _selectedFilter = TaskFilter.completed;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: visibleTasks.isEmpty
                  ? const _EmptyState()
                  : ListView.builder(
                      itemCount: visibleTasks.length,
                      itemBuilder: (context, filteredIndex) {
                        final TodoTask task = visibleTasks[filteredIndex];
                        final int originalIndex = _tasks.indexOf(task);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: Checkbox(
                              value: task.isCompleted,
                              onChanged: (_) => _toggleTaskStatus(originalIndex),
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (task.description.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(task.description),
                                ],
                                const SizedBox(height: 6),
                                Text(
                                  'Created: ${DateFormat('dd.MM.yyyy HH:mm').format(task.createdAt)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            isThreeLine: task.description.trim().isNotEmpty,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Delete task',
                              onPressed: () => _deleteTask(originalIndex),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({
    required this.totalTasks,
    required this.completedTasks,
    required this.activeTasks,
  });

  final int totalTasks;
  final int completedTasks;
  final int activeTasks;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(label: 'Total', value: totalTasks.toString()),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(label: 'Active', value: activeTasks.toString()),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: 'Done',
            value: completedTasks.toString(),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Press "Add Task" to create the first item.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final TodoTask task = TodoTask(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      createdAt: DateTime.now(),
    );

    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit_note),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a task title.';
                  }
                  if (value.trim().length < 3) {
                    return 'The title should contain at least 3 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description_outlined),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saveTask,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
