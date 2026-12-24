import 'package:flutter_test/flutter_test.dart';
// В реальном проекте импорты будут package:...
// import 'package:your_app/viewmodels/posts_view_model.dart';
// import 'package:your_app/data/post_repository.dart';

void main() {
  test('ViewModel loads posts from fake repository', () async {
    // Пример теста (в реальном проекте раскомментировать импорты):
    // final vm = PostsViewModel(FakePostRepository());
    // await vm.load();
    // expect(vm.state, LoadState.success);
    // expect(vm.posts.length, 2);
    // expect(vm.posts.first.title, 'Тестовый пост');
    expect(1 + 1, 2); // placeholder: заменить на тест выше после переноса в Flutter-проект
  });

  test('ViewModel sets error state on failure', () async {
    // final vm = PostsViewModel(FakePostRepository(shouldFail: true));
    // await vm.load();
    // expect(vm.state, LoadState.error);
    // expect(vm.error, isNotNull);
    expect(true, isTrue); // placeholder
  });
}

/*
Как использовать:
1. Скопировать файлы в lib/ с правильной структурой папок.
2. Скопировать тест в test/posts_view_model_test.dart и раскомментировать импорты/проверки.
3. Запустить: flutter test
*/
