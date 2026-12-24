# Работа с сетью — практика

## Задание
- **Базовый:** загрузить список постов с jsonplaceholder, показать заголовки в ListView.builder, индикатор загрузки.
- **Повышенный:** класс Post с fromJson, сообщение об ошибке и кнопка "Повторить", экран подробностей.
- **Творческий:** отправка нового поста POST, загрузка через Dio вместо http, сохранение списка в базу для показа без сети.

## Зависимости (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  dio: ^5.7.0
  sqflite: ^2.3.3+1
  path: ^1.9.0
```

## Что сделано
Экран постов: загрузка через Dio из `https://jsonplaceholder.typicode.com/posts`, состояния loading/error/data, экран деталей, отправка POST, кэш в SQLite (fallback при ошибке сети).
