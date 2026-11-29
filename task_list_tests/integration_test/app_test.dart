import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:task_list/main.dart' as app;

/// Пауза між кроками, щоб побачити тест на екрані:
/// --dart-define=STEP_DELAY_MS=1500 (за замовчуванням без паузи).
const _stepDelay = Duration(
  milliseconds: int.fromEnvironment('STEP_DELAY_MS'),
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('E2E: перевірка назви, додавання, відмітка', (tester) async {
    Future<void> settle() async {
      await tester.pumpAndSettle();
      if (_stepDelay > Duration.zero) {
        await Future<void>.delayed(_stepDelay);
        await tester.pump();
      }
    }

    Future<void> tap(String key) async {
      await tester.tap(find.byKey(Key(key)));
      await settle();
    }

    String counter() =>
        tester.widget<Text>(find.byKey(const Key('task_counter'))).data!;

    // Без цього на Windows enterText не змінює поле: тестовий ввід
    // в IntegrationTestWidgetsFlutterBinding типово не зареєстрований.
    tester.testTextInput.register();
    addTearDown(tester.testTextInput.unregister);

    app.main();
    await settle();
    expect(counter(), '1/3');

    // Негативний крок: порожнє поле.
    await tap('add_task_fab');
    await tap('add_task_button');
    expect(find.text('Введіть назву завдання'), findsOneWidget);

    // Граничний крок: лише пробіли.
    await tester.enterText(find.byKey(const Key('task_title_field')), '    ');
    await tap('add_task_button');
    expect(find.text('Введіть назву завдання'), findsOneWidget);

    // Позитивний крок.
    await tester.enterText(
      find.byKey(const Key('task_title_field')),
      'Купити молоко',
    );
    await tap('add_task_button');
    expect(find.text('Купити молоко'), findsOneWidget);
    expect(counter(), '1/4');

    // Відмітка виконаним.
    await tap('task_tile_2');
    expect(counter(), '2/4');
  });
}
