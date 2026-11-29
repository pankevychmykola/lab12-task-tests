import '../models/task.dart';

/// Сховище завдань. Інтерфейс дає змогу підмінити його моком у тестах.
abstract interface class TaskStorage {
  /// Зберігає весь список; кидає виняток, якщо зберегти не вдалося.
  void save(List<Task> tasks);
}

/// Реалізація за замовчуванням: список живе лише в пам'яті застосунку.
class InMemoryTaskStorage implements TaskStorage {
  const InMemoryTaskStorage();

  @override
  void save(List<Task> tasks) {}
}
