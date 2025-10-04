import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../models/todo.dart';

class HomeScreen extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();

  HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do Mini'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Add new task (min 3 chars)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    final title = _controller.text;
                    Provider.of<TodoProvider>(context, listen: false).addTodo(title);
                    _controller.clear();
                  },
                ),
              ),
              onSubmitted: (title) {
                Provider.of<TodoProvider>(context, listen: false).addTodo(title);
                _controller.clear();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: Filter.values.map((f) {
                return Consumer<TodoProvider>(
                  builder: (ctx, provider, _) => FilterChip(
                    label: Text(f.name.toUpperCase()),
                    selected: provider.filter == f,
                    onSelected: (_) => provider.setFilter(f),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: Consumer<TodoProvider>(
              builder: (ctx, provider, _) {
                return ListView.builder(
                  itemCount: provider.todos.length,
                  itemBuilder: (ctx, i) {
                    final todo = provider.todos[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                      child: ListTile(
                        leading: Checkbox(
                          value: todo.isDone,
                          onChanged: (_) => provider.toggleDone(todo.id),
                        ),
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            decoration: todo.isDone ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            provider.deleteTodo(todo.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Item dihapus'),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () => provider.undoDelete(),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Consumer<TodoProvider>(
              builder: (ctx, provider, _) => Text(
                '${provider.activeCount} active tasks',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}