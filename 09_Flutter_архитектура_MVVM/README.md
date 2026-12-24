# Архитектура MVVM — практика

## Задание
- **Базовый:** взять экран со списком постов, вынести запрос в `PostRepository`, оставить в виджете только отрисовку.
- **Повышенный:** `PostsViewModel` с `ChangeNotifier`, экран через `ListenableBuilder`, состояния загрузка/ошибка/список.
- **Творческий:** `provider`, состояние через `enum LoadState`, подменный репозиторий и тест ViewModel.

## Структура
```
lib/
  models/post.dart
  data/post_repository.dart
  viewmodels/posts_view_model.dart
  ui/posts_screen.dart
  main.dart
test/
  posts_view_model_test.dart
```

## Зависимости (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  dio: ^5.7.0
  provider: ^6.1.2

dev_dependencies:
  flutter_test:
    sdk: flutter
```
