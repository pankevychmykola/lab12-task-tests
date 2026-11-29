# Список завдань: автоматизоване тестування

Лабораторна робота №12. Застосунок Flutter із ЛР9 з unit-, widget- та E2E-тестами.

## Структура

| Шлях | Вміст |
|---|---|
| `features/` | тест-кейси Gherkin |
| `test/` | unit- та widget-тести (`flutter_test`, `mocktail`) |
| `integration_test/` | E2E-тест для Windows desktop |
| `.maestro/add_task.yaml` | E2E-сценарій Maestro для Android |
| `ci/run_maestro.sh` | три запуски Maestro в CI |

## Запуск

```bash
flutter pub get
flutter analyze
flutter test
flutter test integration_test/app_test.dart -d windows
```

## CI

- `push`: аналіз і `flutter test`.
- `pull_request`: Maestro на Android-емуляторі.
