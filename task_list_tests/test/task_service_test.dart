import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_list/models/task.dart';
import 'package:task_list/services/task_service.dart';
import 'package:task_list/services/task_storage.dart';

class MockTaskStorage extends Mock implements TaskStorage {}

void main() {
  late MockTaskStorage storage;
  late TaskService service;
  late int notifications;

  setUp(() {
    storage = MockTaskStorage();
    service = TaskService(storage: storage);
    notifications = 0;
    service.addListener(() => notifications++);
  });

  tearDown(() => service.dispose());

  group('Початковий стан', () {
    test('три завдання, виконано одне', () {
      expect(service.tasks.length, 3);
      expect(service.doneCount, 1);
    });

    test('список не можна змінити ззовні', () {
      expect(
        () => service.tasks.add(const Task(id: '9', title: 'x')),
        throwsUnsupportedError,
      );
    });
  });

  group('addTask', () {
    test('успіх: додає в кінець, зберігає і сповіщає', () {
      final result = service.addTask('Купити молоко');

      expect(result, isTrue);
      expect(service.tasks.last.title, 'Купити молоко');
      expect(service.tasks.last.isDone, isFalse);
      expect(notifications, 1);
      verify(() => storage.save(any())).called(1);
    });

    test('обрізає пробіли навколо назви', () {
      service.addTask('  Купити хліб  ');

      expect(service.tasks.last.title, 'Купити хліб');
    });

    for (final title in ['', '   ', '\t\n ']) {
      test('відхиляє порожню назву ${title.codeUnits}', () {
        expect(service.addTask(title), isFalse);
        expect(service.tasks.length, 3);
        expect(notifications, 0);
        verifyNever(() => storage.save(any()));
      });
    }

    test('зберігає дуже довгу назву повністю', () {
      final title = 'а' * 10000;

      expect(service.addTask(title), isTrue);
      expect(service.tasks.last.title, title);
    });

    test('дублікати отримують різні id', () {
      for (var i = 0; i < 100; i++) {
        service.addTask('Дублікат');
      }

      final ids = service.tasks.map((task) => task.id).toSet();
      expect(ids.length, 103);
    });

    test('помилка сховища: стан не змінюється, сповіщень немає', () {
      when(() => storage.save(any())).thenThrow(Exception('диск заповнений'));

      expect(service.addTask('Купити молоко'), isFalse);
      expect(service.tasks.length, 3);
      expect(notifications, 0);
    });
  });

  group('toggleTask і лічильник', () {
    test('відмітка другого завдання дає 2/3', () {
      expect(service.toggleTask('2'), isTrue);
      expect(service.doneCount, 2);
      expect(service.tasks.length, 3);
      expect(notifications, 1);
    });

    test('повторна відмітка повертає попередній стан', () {
      service.toggleTask('2');
      service.toggleTask('2');

      expect(service.doneCount, 1);
      expect(notifications, 2);
    });

    test('неіснуючий id нічого не змінює', () {
      expect(service.toggleTask('404'), isFalse);
      expect(service.doneCount, 1);
      expect(notifications, 0);
    });

    test('помилка сховища залишає відмітку без змін', () {
      when(() => storage.save(any())).thenThrow(Exception('збій'));

      expect(service.toggleTask('2'), isFalse);
      expect(service.doneCount, 1);
      expect(notifications, 0);
    });
  });

  group('removeTask', () {
    test('видаляє завдання і передає новий список у сховище', () {
      expect(service.removeTask('1'), isTrue);
      expect(service.doneCount, 0);
      expect(notifications, 1);

      final saved =
          verify(() => storage.save(captureAny())).captured.single
              as List<Task>;
      expect(saved.map((task) => task.id), ['2', '3']);
    });

    test('видалення неіснуючого не сповіщає і не зберігає', () {
      expect(service.removeTask('404'), isFalse);
      expect(service.tasks.length, 3);
      expect(notifications, 0);
      verifyNever(() => storage.save(any()));
    });

    test('помилка сховища: завдання залишається', () {
      when(() => storage.save(any())).thenThrow(Exception('збій'));

      expect(service.removeTask('1'), isFalse);
      expect(service.tasks.length, 3);
    });
  });
}
