import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/todo.dart';

enum Filter { all, active, done }

class TodoProvider extends ChangeNotifier {
  List<Todo> _todos = [];
  Filter _filter = Filter.all;
  Todo? _lastDeleted;

  List<Todo> get todos {
    switch (_filter) {
      case Filter.all:
        return _todos;
      case Filter.active:
        return _todos.where((todo) => !todo.isDone).toList();
      case Filter.done:
        return _todos.where((todo) => todo.isDone).toList();
    }
  }

  int get activeCount => _todos.where((todo) => !todo.isDone).length;

  Filter get filter => _filter;

  void addTodo(String title) {
    if (title.length < 3) return;
    final todo = Todo(id: const Uuid().v4(), title: title);
    _todos.add(todo);
    notifyListeners();
  }

  void toggleDone(String id) {
    final todo = _todos.firstWhere((t) => t.id == id);
    todo.isDone = !todo.isDone;
    notifyListeners();
  }

  void deleteTodo(String id) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      _lastDeleted = _todos.removeAt(index);
      notifyListeners();
    }
  }

  void undoDelete() {
    if (_lastDeleted != null) {
      _todos.add(_lastDeleted!);
      _lastDeleted = null;
      notifyListeners();
    }
  }

  void setFilter(Filter filter) {
    _filter = filter;
    notifyListeners();
  }
}