import 'package:flutter/material.dart';
import 'models/todo.dart';
import 'services/todo_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo App',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const TodoPage(),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final TodoService service = TodoService();

  List<Todo> todos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTodos();
  }

  Future<void> loadTodos() async {
    setState(() => isLoading = true);

    try {
      todos = await service.getTodos();
    } catch (e) {
      debugPrint('$e');
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> addTodo() async {
    final titleController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Todo'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(
            hintText: 'Masukkan aktivitas',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;

              await service.addTodo(
                Todo(
                  id: '',
                  title: titleController.text.trim(),
                  description: '',
                  isCompleted: false,
                ),
              );

              if (context.mounted) {
                Navigator.pop(context);
              }

              await loadTodos();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    titleController.dispose();
  }

  Future<void> toggleTodo(Todo todo) async {
    await service.updateTodo(
      Todo(
        id: todo.id,
        title: todo.title,
        description: todo.description,
        isCompleted: !todo.isCompleted,
      ),
    );

    await loadTodos();
  }

  Future<void> removeTodo(String id) async {
    await service.deleteTodo(id);
    await loadTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Todo List'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addTodo,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : todos.isEmpty
              ? const Center(child: Text('Belum ada todo'))
              : RefreshIndicator(
                  onRefresh: loadTodos,
                  child: ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: todo.isCompleted,
                            onChanged: (_) => toggleTodo(todo),
                          ),
                          title: Text(
                            todo.title,
                            style: TextStyle(
                              decoration: todo.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text(
                            todo.isCompleted
                                ? 'Selesai'
                                : 'Belum selesai',
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () => removeTodo(todo.id),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}