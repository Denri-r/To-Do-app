import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/db_service.dart';

class ToDoProvider with ChangeNotifier {
  List<ToDo> _todos = [];
  int? _userId;

  List<ToDo> get todos => _todos;

  String _searchTerm = '';
  String get searchTerm => _searchTerm;
  set searchTerm(String value) {
    _searchTerm = value;
    notifyListeners();
  }

  FilterType _filter = FilterType.all;
  FilterType get filter => _filter;
  set filter(FilterType value) {
    _filter = value;
    notifyListeners();
  }

  List<ToDo> get visibleTodos {
    List<ToDo> filtered = _todos;
    if (_filter == FilterType.done) {
      filtered = filtered.where((t) => t.isDone).toList();
    } else if (_filter == FilterType.undone) {
      filtered = filtered.where((t) => !t.isDone).toList();
    }
    if (_searchTerm.isNotEmpty) {
      filtered = filtered.where((t) => t.title.toLowerCase().contains(_searchTerm.toLowerCase()) || (t.description??'').toLowerCase().contains(_searchTerm.toLowerCase())).toList();
    }
    return filtered;
  }

  void setUser(int userId) {
    _userId = userId;
    fetchTodos();
  }

  Future<void> fetchTodos() async {
    if (_userId == null) return;
    _todos = await DBService.instance.getTodos(_userId!);
    notifyListeners();
  }

  Future<void> addTodo(ToDo todo) async {
    await DBService.instance.insertToDo(todo);
    await fetchTodos();
  }

  Future<void> updateTodo(ToDo todo) async {
    await DBService.instance.updateToDo(todo);
    await fetchTodos();
  }

  Future<void> deleteTodo(int id) async {
    await DBService.instance.deleteToDo(id);
    await fetchTodos();
  }
}

enum FilterType { all, done, undone }

