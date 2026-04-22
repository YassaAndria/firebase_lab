import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/services/task_service.dart';
import '../data/services/notficaiton_serive.dart';
import '../data/models/task_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskService _taskService = TaskService();
  final TextEditingController _taskController = TextEditingController();
  List<TaskModel> _tasks = [];
  bool _isLoading = true;

  void _triggerRefreshNotification() {
    NotificationServices.showMyNameNotification();
  }

  void _addTask() {
    if (_taskController.text.trim().isNotEmpty) {
      _taskService.addTodos(title: _taskController.text.trim());
      _taskController.clear();
      FocusScope.of(context).unfocus();
      _loadTasks();
    }
  }

  void _showTaskDialog(
    BuildContext context, {
    bool isEditing = false,
    String? id,
    String? title,
    String? description,
  }) {
    final TextEditingController titleController = TextEditingController(text: title ?? '');
    final TextEditingController descController = TextEditingController(text: description ?? '');
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEditing ? 'Edit Task' : 'New Task',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                hintText: 'Task title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                hintText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isNotEmpty) {
                  if (isEditing && id != null) {
                    _taskService.updateTodo(
                      id,
                      title: titleController.text.trim(),
                      dos: descController.text.trim().isEmpty ? null : descController.text.trim(),
                    );
                  } else {
                    _taskService.addTodos(
                      title: titleController.text.trim(),
                      dos: descController.text.trim().isEmpty ? null : descController.text.trim(),
                    );
                  }
                  Navigator.pop(context);
                  _loadTasks();
                }
              },
              child: Text(isEditing ? 'Update' : 'Add'),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final tasks = await _taskService.getTodolist();
    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.deepPurple),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.deepPurple),
            onPressed: () {
              _triggerRefreshNotification();
              _loadTasks();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5)],
              ),
              child: TextField(
                controller: _taskController,
                decoration: InputDecoration(
                  hintText: 'Enter new todo...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.description, color: Colors.blue),
                        onPressed: () => _showTaskDialog(context),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, color: Colors.teal), 
                        onPressed: _addTask
                      ),
                    ],
                  ),
                ),
                onSubmitted: (_) => _addTask(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                    ? const Center(child: Text('No tasks yet!'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Checkbox(
                                value: task.isCompleted,
                                activeColor: Colors.deepPurple,
                                onChanged: (val) {
                                  if (val != null) {
                                    _taskService.stutsTodos(task.id, isCompleted: val);
                                    _loadTasks();
                                  }
                                },
                              ),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                  color: task.isCompleted ? Colors.grey : Colors.black,
                                ),
                              ),
                              subtitle: task.description != null && task.description!.isNotEmpty
                                  ? Text(
                                      task.description!,
                                      style: TextStyle(
                                        color: task.isCompleted ? Colors.grey.shade500 : Colors.grey.shade700,
                                        fontSize: 12,
                                      ),
                                    )
                                  : null,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _showTaskDialog(
                                      context,
                                      isEditing: true,
                                      id: task.id,
                                      title: task.title,
                                      description: task.description,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      _taskService.deleteTodos(task.id);
                                      _loadTasks();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}