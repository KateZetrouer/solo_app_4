import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Run app
void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'To-Do List',
      home: const HomePage(),
    );
  }
}

// Keeps track of everything for To-Do List
class ToDoTasks {
  String task;
  bool complete;

  // Task constructor
  ToDoTasks({required this.task, this.complete = false});

  // Map used for json
  Map<String, dynamic> toJson() => {'task': task, 'complete': complete};

  // Creates To Do Tasks from json
  factory ToDoTasks.fromJson(Map<String, dynamic> json) {
    return ToDoTasks(
      task: json['task'] ?? '',
      complete: json['complete'] ?? false,
    );
  }
}

// Main page
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Text Input field
  final TextEditingController controller = TextEditingController();
  // List of tasks
  List<ToDoTasks> ToDo = [];
  // Loading spinner
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  // Load to do list from shared preferences
  Future<void> loadTasks() async {
    final preferences = await SharedPreferences.getInstance();

    try {
      final data = preferences.getString('ToDo_List');
      if (data != null) {
        final decoded = jsonDecode(data) as List;
        ToDo = decoded.map((item) => ToDoTasks.fromJson(item)).toList();
      }
      // Check for error
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data was corrupted. List will be reset.')),
      );
      ToDo = [];
    }

    // Stop loading spinner
    setState(() {
      loading = false;
    });
  }

  // Save current list to shared preferences
  Future<void> saveList() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(ToDo.map((e) => e.toJson()).toList());
    await preferences.setString('ToDo_List', encoded);
  }

  // Add task to list
  void addTask() {
    if (controller.text.trim().isEmpty) return;

    setState(() {
      ToDo.add(ToDoTasks(task: controller.text.trim()));
      controller.clear();
    });

    saveList();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task Added')),
    );
  }

  // Check off task
  void setCompleted(int index) {
    setState(() {
      ToDo[index].complete = !ToDo[index].complete;
    });

    saveList();
  }

  // Delete one task
  void deleteTask(int index) {
    setState(() {
      ToDo.removeAt(index);
    });

    saveList();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task Removed')),
    );
  }

  // Remove all tasks
  void clearTasks() {
    setState(() {
      ToDo.clear();
    });

    saveList();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cleared All Tasks')),
    );
  }

  // Apps UI builder
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top of screen
      appBar: AppBar(
        title: const Text('To-Do List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Clear All Tasks',
            onPressed: ToDo.isNotEmpty ? clearTasks : null,
          ),
        ],
      ),
      // Main screen displaying tasks
      body: loading ? const Center(
        child: CircularProgressIndicator()) : ToDo.isEmpty ? const Center(
          child: Text('No Tasks Yet'),
        ) : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: ToDo.length,
          itemBuilder: (context, index) {
            final ToDos = ToDo[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                leading: Checkbox(
                  value: ToDos.complete, 
                  onChanged: (_) => setCompleted(index),
                ),
                title: Text(
                  ToDos.task,
                  style: TextStyle(
                    decoration: ToDos.complete ? TextDecoration.lineThrough : TextDecoration.none,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => deleteTask(index),
                ),
              ),
            );
          },
        ),
      // Bottom bar with text input for adding tasks
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'New Task',
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: addTask, 
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }
}