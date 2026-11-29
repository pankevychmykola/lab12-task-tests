import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_list/main.dart';
import 'package:task_list/screens/add_task_screen.dart';
import 'package:task_list/services/task_service.dart';
import 'package:task_list/services/task_storage.dart';

class MockTaskStorage extends Mock implements TaskStorage {}

void main() {
  Future<void> openForm(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byKey(const Key('add_task_fab')));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String title) async {
    await tester.enterText(find.byKey(const Key('task_title_field')), title);
    await tester.tap(find.byKey(const Key('add_task_button')));
    await tester.pumpAndSettle();
  }

  String counter(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('task_counter'))).data!;

  testWidgets('коректна назва додається, лічильник 1/4', (tester) async {
    await openForm(tester);
    await submit(tester, 'Купити молоко');

    expect(find.text('Купити молоко'), findsOneWidget);
    expect(find.text('Завдання додано'), findsOneWidget);
    expect(counter(tester), '1/4');
  });

  testWidgets('порожня назва показує помилку валідації', (tester) async {
    await openForm(tester);
    await submit(tester, '');

    expect(find.text('Введіть назву завдання'), findsOneWidget);
    expect(find.byKey(const Key('task_title_field')), findsOneWidget);
  });

  testWidgets('назва з пробілів не приймається', (tester) async {
    await openForm(tester);
    await submit(tester, '     ');

    expect(find.text('Введіть назву завдання'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(counter(tester), '1/3');
  });

  testWidgets('дуже довга назва не спричиняє переповнення', (tester) async {
    final title = 'Дуже довга назва ' * 30;
    await openForm(tester);
    await submit(tester, title);

    expect(find.text(title.trim()), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('відмітка виконаним змінює лічильник', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(counter(tester), '1/3');

    await tester.tap(find.byKey(const Key('task_tile_2')));
    await tester.pump();
    expect(counter(tester), '2/3');

    await tester.tap(find.byKey(const Key('task_tile_1')));
    await tester.pump();
    expect(counter(tester), '1/3');
  });

  testWidgets('зняття відмітки з першого завдання дає 0/3', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byKey(const Key('task_tile_1')));
    await tester.pump();

    final tile = tester.widget<CheckboxListTile>(
      find.byKey(const Key('task_tile_1')),
    );
    expect(tile.value, isFalse);
    expect(counter(tester), '0/3');
  });

  testWidgets('дублікати незалежні: відмічається лише один', (tester) async {
    const title = 'Реалізувати модель Task та TaskService';
    await openForm(tester);
    await submit(tester, title);
    expect(find.text(title), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('task_tile_2')));
    await tester.pump();

    expect(counter(tester), '2/4');
  });

  testWidgets('повернення з форми не додає завдання', (tester) async {
    await openForm(tester);
    await tester.enterText(
      find.byKey(const Key('task_title_field')),
      'Чернетка',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Чернетка'), findsNothing);
    expect(counter(tester), '1/3');
  });

  testWidgets('помилка сховища: повідомлення, форма відкрита', (tester) async {
    final storage = MockTaskStorage();
    when(() => storage.save(any())).thenThrow(Exception('збій'));
    final service = TaskService(storage: storage);
    addTearDown(service.dispose);

    await tester.pumpWidget(
      MaterialApp(home: AddTaskScreen(taskService: service)),
    );
    await submit(tester, 'Купити молоко');

    expect(find.text('Не вдалося зберегти завдання'), findsOneWidget);
    expect(find.byKey(const Key('task_title_field')), findsOneWidget);
    expect(service.tasks.length, 3);
  });
}
