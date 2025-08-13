
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Todo {
  int id;
  String title;

  Todo({required this.id, required this.title});

  Map<String, dynamic> toJson() => {'id': id, 'title': title};
  factory Todo.fromJson(Map<String, dynamic> json) =>
      Todo(id: json['id'], title: json['title']);
}

abstract class TodoEvent {}
class LoadTodos extends TodoEvent {}
class AddTodo extends TodoEvent {
  final String title;

  AddTodo(this.title);
}
class EditTodo extends TodoEvent {
  final int id;
  final String newTitle;

  EditTodo(this.id, this.newTitle);
}
class DeleteTodo extends TodoEvent {
  final int id;

  DeleteTodo(this.id);
}

abstract class TodoState {}
class TodoInitial extends TodoState {}
class TodoLoaded extends TodoState {
  final List<Todo> todos;

  TodoLoaded(this.todos);
}

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc() : super(TodoInitial()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<EditTodo>(_onEditTodo);
    on<DeleteTodo>(_onDeleteTodo);
  }

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    final todos = await _getTodosFromStorage();
    emit(TodoLoaded(todos));
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    final todos = await _getTodosFromStorage();
    final newTodo = Todo(id: DateTime.now().millisecondsSinceEpoch, title: event.title);
    todos.add(newTodo);
    await _saveTodos(todos);
    emit(TodoLoaded(todos));
  }

  Future<void> _onEditTodo(EditTodo event, Emitter<TodoState> emit) async {
    final todos = await _getTodosFromStorage();
    final index = todos.indexWhere((todo) => todo.id == event.id);
    if (index != -1) {
      todos[index].title = event.newTitle;
      await _saveTodos(todos);
      emit(TodoLoaded(todos));
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    final todos = await _getTodosFromStorage();
    todos.removeWhere((todo) => todo.id == event.id);
    await _saveTodos(todos);
    emit(TodoLoaded(todos));
  }

  Future<List<Todo>> _getTodosFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('todos') ?? '[]';
    final List decoded = json.decode(jsonString);
    return decoded.map((e) => Todo.fromJson(e)).toList();
  }

  Future<void> _saveTodos(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(todos.map((e) => e.toJson()).toList());
    await prefs.setString('todos', jsonString);
  }
}
