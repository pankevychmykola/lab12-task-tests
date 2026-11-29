import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/task.dart';
import 'task_storage.dart';

/// Бізнес-логіка списку завдань.
class TaskService extends ChangeNotifier {
  TaskService({
    List<Task>? initialTasks,
    this._storage = const InMemoryTaskStorage(),
  }) : _tasks = List<Task>.from(initialTasks ?? _defaultTasks);

  final TaskStorage _storage;
  int _lastId = 0;

  static final List<Task> _defaultTasks = [
    const Task(
      id: '1',
      title: 'Підготувати структуру Flutter-проєкту',
      isDone: true,
    ),
    const Task(id: '2', title: 'Реалізувати модель Task та TaskService'),
    const Task(id: '3', title: 'Додати свайп для видалення завдання'),
  ];

  final List<Task> _tasks;

  UnmodifiableListView<Task> get tasks => UnmodifiableListView(_tasks);

  /// Кількість виконаних завдань (для лічильника «виконані/усі»).
  int get doneCount => _tasks.where((task) => task.isDone).length;

  /// Змінює відмітку виконання; false, якщо завдання немає або збій запису.
  bool toggleTask(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return false;

    final current = _tasks[index];
    return _commit(
      List<Task>.of(_tasks)
        ..[index] = current.copyWith(isDone: !current.isDone),
    );
  }

  /// Видаляє завдання; false, якщо завдання немає або збій запису.
  bool removeTask(String id) {
    final updated = _tasks.where((task) => task.id != id).toList();
    if (updated.length == _tasks.length) return false;
    return _commit(updated);
  }

  /// Додає завдання; порожня назва (або лише пробіли) відхиляється.
  bool addTask(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return false;

    return _commit([..._tasks, Task(id: _nextId(), title: trimmed)]);
  }

  /// Унікальний id: годинник може повернути той самий час двічі поспіль,
  /// тому значення завжди більше за попередньо видане.
  String _nextId() {
    final now = DateTime.now().microsecondsSinceEpoch;
    _lastId = now > _lastId ? now : _lastId + 1;
    return _lastId.toString();
  }

  /// Спочатку зберігає новий список і лише після успіху змінює стан.
  bool _commit(List<Task> updated) {
    try {
      _storage.save(List<Task>.unmodifiable(updated));
    } on Exception catch (error) {
      debugPrint('Не вдалося зберегти завдання: $error');
      return false;
    }
    _tasks
      ..clear()
      ..addAll(updated);
    notifyListeners();
    return true;
  }
}
